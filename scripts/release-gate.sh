#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_root"

sh scripts/phase-gate.sh
sh scripts/process-recovery-test.sh
sh scripts/lease-cleanup-simulation.sh
sh scripts/four-node-simulation.sh
sh scripts/evidence-export-test.sh
if [ "${LUNANEXA_RUN_POSTGRES_TEST:-0}" = "1" ]; then
  sh scripts/postgres-integration-test.sh
fi
moon check --target js --warn-list +73 --deny-warn
moon test ui/browser_transport --target js --warn-list +73 --deny-warn
moon test ui --target js --warn-list +73 --deny-warn
moon test ui/workbench --target js --warn-list +73 --deny-warn
moon test ui/enterprise --target js --warn-list +73 --deny-warn
moon test ui/machine_access --target js --warn-list +73 --deny-warn
moon test ui/offline_commerce --target js --warn-list +73 --deny-warn
moon test installer --target js --warn-list +73 --deny-warn
moon test ui/installer --target js --warn-list +73 --deny-warn
moon test cmd/console --target js --warn-list +73 --deny-warn
moon test cmd/enterprise --target js --warn-list +73 --deny-warn
moon test cmd/workbench --target js --warn-list +73 --deny-warn
moon test workspace --target js --warn-list +73 --deny-warn
node --check extensions/vscode/extension.mjs
node --check extensions/vscode/client-core.mjs
node --test extensions/vscode/client-core.test.mjs
node -e 'const fs=require("fs"); JSON.parse(fs.readFileSync("extensions/vscode/package.json", "utf8"));'
node --test docs-site/coursebook.test.mjs docs-site/guide-diagnostics.test.mjs docs-site/admin-report.test.mjs docs-site/lecture.test.mjs
sh scripts/contract-preview-scene-test.sh
sh scripts/contract-font-bundle-test.sh
for script in \
  scripts/start-deployment-ui.sh scripts/start-deployment-ui-test.sh \
  scripts/start-local-kubernetes-simulation.sh scripts/stop-local-kubernetes-simulation.sh \
  scripts/deploy/preflight-host.sh scripts/deploy/preflight-host-test.sh \
  scripts/deploy/install-node-material.sh scripts/deploy/install-node-material-test.sh \
  scripts/deploy/remove-bootstrap-material.sh \
  scripts/deploy/run-cluster-install.sh scripts/deploy/run-cluster-install-test.sh \
  scripts/deploy/render-management-foundation.sh scripts/deploy/render-management-foundation-test.sh \
  scripts/deploy/generate-management-secrets.sh scripts/deploy/generate-management-secrets-test.sh \
  scripts/deploy/render-platform-identity.sh scripts/deploy/platform-identity-manifest-test.sh \
  scripts/deploy/generate-platform-identity-secrets.sh scripts/deploy/generate-platform-identity-secrets-test.sh \
  scripts/deploy/stage-moonbit-linux-amd64.sh scripts/deploy/stage-zig-linux-amd64.sh scripts/deploy/build-node-linux-amd64.sh
do
  sh -n "$script"
done
sh scripts/start-deployment-ui-test.sh
sh scripts/deploy/run-cluster-install-test.sh
sh scripts/deploy/preflight-host-test.sh
sh scripts/deploy/install-node-material-test.sh
sh scripts/deploy/stage-minicpm5-1b-test.sh
sh scripts/deploy/render-management-foundation-test.sh
sh scripts/deploy/generate-management-secrets-test.sh
sh scripts/build-browser-bundles.sh

printf '%s\n' 'repository release gate passed; real-cluster and human acceptance remain required'
