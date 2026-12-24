#!/bin/sh
# Management host only. Existing policy tables and Flannel masquerade are
# prerequisites. Do not change the default route, NAT or pod capabilities.
set -eu
export LC_ALL=C

die() { printf '%s\n' "$*" >&2; exit 1; }
action=${1:-check}
case "$action" in check|sync|remove) ;; *) die 'usage: model-source-route.sh check|sync|remove' ;; esac
bridge=${MODEL_POD_BRIDGE:-cni0}
namespace=${MODEL_NAMESPACE:-lunanexa}
table=${MODEL_DOWNLOAD_TABLE:?set MODEL_DOWNLOAD_TABLE}
pref=${MODEL_DOWNLOAD_PRIORITY:-10170}
port=${MODEL_DOWNLOAD_DEVICE:?set MODEL_DOWNLOAD_DEVICE}
source_ip=${MODEL_DOWNLOAD_IP:?set MODEL_DOWNLOAD_IP}
case "$table:$pref" in *[!0-9:]*) die 'numeric table and priority required' ;; esac
[ "$table" -gt 0 ] && [ "$table" -lt 253 ] && [ "$pref" -gt 0 ] && [ "$pref" -lt 32765 ] ||
  die 'refusing reserved policy table or priority'
fallback=$((pref + 1))
state=${RUNTIME_DIRECTORY:-/run/lunanexa-model-source-route}

if [ "$action" != check ]; then
  umask 077
  mkdir -p "$state"
  exec 9>"$state/lock"
  flock -n 9 || die 'another route update is running'
fi

valid_ip() {
  printf '%s\n' "$1" | awk -F. 'NF != 4 || NR != 1 {exit 1} {for (i=1;i<=4;i++) if ($i !~ /^[0-9]+$/ || $i>255) exit 1}'
}
selector() {
  # The kernel matches a forwarded pod packet before Flannel source NAT.
  cmd=$1 number=$2 address=$3
  shift 3
  ip -4 rule "$cmd" pref "$number" from "$address/32" iif "$bridge" ipproto tcp dport 443 "$@"
}
has_route() {
  [ -n "$(selector list "$pref" "$1" lookup "$table")" ]
}
has_guard() {
  selector list "$fallback" "$1" | grep -qw unreachable
}
withdraw() {
  valid_ip "$1" || die 'bad saved pod IP'
  if has_route "$1"; then selector del "$pref" "$1" lookup "$table"; fi
  if has_guard "$1"; then selector del "$fallback" "$1" unreachable; fi
}
previous=
if [ -s "$state/pod" ]; then previous=$(cat "$state/pod"); fi
if [ "$action" = remove ]; then
  if [ -n "$previous" ]; then withdraw "$previous"; rm -f "$state/pod"; fi
  exit 0
fi

node=${MODEL_MANAGEMENT_NODE:-$(hostname)}
identity=$(kubectl --request-timeout=8s -n "$namespace" get pods -l app=lunanexa-model-source \
  --field-selector "spec.nodeName=$node,status.phase=Running" \
  -o 'jsonpath={range .items[*]}{.metadata.uid}{" "}{.status.podIP}{"\n"}{end}')
uid=${identity%% *}
pod=${identity#* }
case "$uid" in ''|*[!a-f0-9-]*) die 'expected a pod UID' ;; esac
valid_ip "$pod" || die 'expected one running model-source pod on the management node'
ip -4 route get "$pod" | grep -Fq " dev $bridge " || die 'unexpected pod network'
valid_ip "$source_ip" || die 'invalid download source'

if [ "$action" = sync ]; then
  if [ -n "$previous" ] && [ "$pod" != "$previous" ]; then withdraw "$previous"; fi
  for number in "$pref" "$fallback"; do
    current=$(ip -4 rule list pref "$number")
    [ -n "$current" ] || continue
    [ "$previous" = "$pod" ] && [ "$(printf '%s\n' "$current" | wc -l)" -eq 1 ] ||
      die "priority $number is already in use"
    if [ "$number" = "$pref" ]; then has_route "$pod"; else has_guard "$pod"; fi ||
      die "unrelated policy at $number"
  done
  if [ "$previous" != "$pod" ]; then
    printf '%s\n' "$pod" >"$state/pod.new"
    mv "$state/pod.new" "$state/pod"
  fi
  # Install the terminal rule FIRST. An empty table must never fall through
  # to main. Keep the guard if the download link subsequently disappears.
  if ! has_guard "$pod"; then selector add "$fallback" "$pod" unreachable; fi
fi

if ! ip -o -4 addr show dev "$port" | grep -Fq " inet $source_ip/" ||
   ! ip -4 route show table "$table" default | grep -Fq " dev $port " ||
   ! ip -4 route get 192.0.2.1 from "$source_ip" | grep -Fq " dev $port " ||
   ! ip -o link show dev "$port" | grep -qw LOWER_UP; then
  if [ "$action" = sync ] && has_route "$pod"; then selector del "$pref" "$pod" lookup "$table"; fi
  die 'download link, source or routing table unavailable'
fi
if [ "$action" = sync ] && ! has_route "$pod"; then
  selector add "$pref" "$pod" lookup "$table"
fi
route=$(ip -4 route get 192.0.2.1 from "$pod" iif "$bridge" ipproto tcp dport 443)
if [ -z "${MODEL_ROUTE_RECEIPT_DIR:-}" ] && { [ "$action" = check ] || [ "$pod" != "$previous" ]; }; then
  printf 'model-source HTTPS: %s\n' "$route"
fi
printf '%s\n' "$route" | grep -Fq " dev $port " && has_route "$pod" && has_guard "$pod" ||
  die 'download route or fallback guard is missing'
if [ -n "${MODEL_ROUTE_RECEIPT_DIR:-}" ]; then
  # Only the host writes this directory. Mount it read-only into the pod.
  umask 022
  printf '%s %s\n' "$uid" "$(date +%s)" > "$MODEL_ROUTE_RECEIPT_DIR/ready.new"
  mv "$MODEL_ROUTE_RECEIPT_DIR/ready.new" "$MODEL_ROUTE_RECEIPT_DIR/ready"
fi
