#!/usr/bin/env bash
# summary: "Builds a disposable synthetic monorepo host from a pi-extensions owner checkout for simple-package template validation."
# read_when:
#   - "Updating which pi-extensions root scripts or canary policy fixtures simple-package smoke and release checks copy."

prepare_monorepo_host() {
  local host_root="$1"
  local owner_root="$2"
  local template_root="${3:-${ROOT_DIR:?ROOT_DIR or template_root is required}}"
  local support_script
  local optional_script

  mkdir -p "$host_root/scripts"
  for support_script in \
    package-quality-gate.sh \
    file-budget-audit.mjs \
    validate-local-package-links.mjs \
    npm-pack-json.mjs; do
    cp "$owner_root/scripts/$support_script" "$host_root/scripts/$support_script"
  done
  for optional_script in \
    file-budget-exceptions.mjs \
    tracked-files.mjs \
    validate-test-source-dependencies.mjs \
    validate-package-installs.mjs \
    run-package-tests.mjs \
    git-local-env.mjs \
    test-lifetime-hook.mjs; do
    if [[ -f "$owner_root/scripts/$optional_script" ]]; then
      cp "$owner_root/scripts/$optional_script" "$host_root/scripts/$optional_script"
    fi
  done
  if [[ -d "$owner_root/scripts/pi-host-compatibility-canary" ]]; then
    cp -R \
      "$owner_root/scripts/pi-host-compatibility-canary" \
      "$host_root/scripts/pi-host-compatibility-canary"
  fi
  if [[ -f "$owner_root/policy/pi-host-compatibility-canary.json" ]]; then
    mkdir -p "$host_root/policy"
    # Align only the disposable synthetic host's canary current host version to
    # the template's own Pi host contract (contract/pi-host-contract.json).
    node - \
      "$template_root/contract/pi-host-contract.json" \
      "$owner_root/policy/pi-host-compatibility-canary.json" \
      "$host_root/policy/pi-host-compatibility-canary.json" <<'NODE'
const fs = require("node:fs");
const [contractPath, sourcePolicyPath, targetPolicyPath] = process.argv.slice(2);
const contract = JSON.parse(fs.readFileSync(contractPath, "utf8"));
const policy = JSON.parse(fs.readFileSync(sourcePolicyPath, "utf8"));
if (policy?.profiles?.current?.host && typeof contract?.devTestFloor === "string" && contract.devTestFloor) {
  policy.profiles.current.host.version = contract.devTestFloor;
  if (typeof policy.hostPackage === "string" && policy.hostPackage) {
    policy.profiles.current.host.reviewAnchor = `npm:${policy.hostPackage}@${contract.devTestFloor}`;
  }
}
fs.writeFileSync(targetPolicyPath, `${JSON.stringify(policy, null, 2)}\n`);
NODE
  fi
  chmod +x "$host_root/scripts/package-quality-gate.sh"
  git -C "$host_root" init -q
}
