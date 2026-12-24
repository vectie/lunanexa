#!/bin/sh
set -eu
# Re-exec in a new, unconnected network namespace. Never test on host routes.
if [ "${1:-}" != nested ]; then
  exec unshare --user --map-root-user --net sh "$0" nested "$(readlink /proc/self/ns/net)"
fi
[ "$2" != "$(readlink /proc/self/ns/net)" ]
[ "$(ip -o link | wc -l)" -eq 1 ]
script=$(dirname "$0")/model-source-route.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export RUNTIME_DIRECTORY="$tmp/state" MODEL_DOWNLOAD_DEVICE=ingest MODEL_DOWNLOAD_IP=198.51.100.14 MODEL_DOWNLOAD_TABLE=174
export PATH="$tmp:$PATH" FAKE_POD=10.42.0.85
cat >"$tmp/kubectl" <<'EOF'
#!/bin/sh
printf 'abc-123 %s\n' "$FAKE_POD"
EOF
chmod 700 "$tmp/kubectl"
for nic in cni0 control ingest distribute; do
  ip link add "$nic" type dummy
  ip link set "$nic" up
done
ip addr add 10.42.0.1/24 dev cni0
ip addr add 198.51.100.13/24 dev control
ip addr add "$MODEL_DOWNLOAD_IP/32" dev ingest
ip addr add 198.51.100.15/32 dev distribute
ip route add default via 198.51.100.1 dev control
ip route add table 174 default via 198.51.100.1 dev ingest onlink
ip rule add pref 10174 from "$MODEL_DOWNLOAD_IP" lookup 174
ip route add table 175 198.51.100.0/24 dev distribute
ip rule add pref 10175 from 198.51.100.15 lookup 175
ip route add 10.43.0.0/16 dev cni0
ip rule add pref 10043 to 10.43.0.0/16 lookup main
initial=$(ip -4 rule)
via_pod() {
  ip route get "${3:-192.0.2.10}" from "$1" iif cni0 ipproto tcp dport "$2"
}
expect_failure() {
  if "$@" >/dev/null 2>&1; then echo "unexpected success: $*" >&2; exit 1; fi
}
expect_failure sh "$script" check
expect_failure env FAKE_POD=198.51.100.13 sh "$script" sync
expect_failure env FAKE_POD="10.42.0.2
10.42.0.3" sh "$script" sync
ip rule add pref 10170 from 10.42.0.9 lookup main
expect_failure sh "$script" sync
ip rule del pref 10170 from 10.42.0.9 lookup main
sh "$script" sync
sh "$script" sync
sh "$script" check
MODEL_ROUTE_RECEIPT_DIR="$tmp" sh "$script" check
grep -Eq '^abc-123 [0-9]+$' "$tmp/ready"
via_pod "$FAKE_POD" 443 | grep -q 'dev ingest'
via_pod 10.42.0.86 443 | grep -q 'dev control'
via_pod "$FAKE_POD" 80 | grep -q 'dev control'
via_pod "$FAKE_POD" 443 10.43.0.9 | grep -q 'dev cni0'
ip route get 192.0.2.10 | grep -q 'dev control'
ip route get 198.51.100.18 from 198.51.100.15 | grep -q 'dev distribute'
ip route del table 174 default
mkdir "$tmp/offline"
expect_failure env MODEL_ROUTE_RECEIPT_DIR="$tmp/offline" sh "$script" check
test ! -e "$tmp/offline/ready"
expect_failure via_pod "$FAKE_POD" 443
expect_failure sh "$script" sync
expect_failure via_pod "$FAKE_POD" 443
ip route add table 174 default via 198.51.100.1 dev ingest onlink
FAKE_POD=10.42.0.86
sh "$script" sync
via_pod "$FAKE_POD" 443 | grep -q 'dev ingest'
via_pod 10.42.0.85 443 | grep -q 'dev control'
sh "$script" remove
sh "$script" remove
[ "$initial" = "$(ip -4 rule)" ]
echo 'PASS: scoped download, isolation, unavailable link, reschedule, rollback'
