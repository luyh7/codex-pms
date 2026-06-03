#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

echo "[verify-all] Hotel PMS Harness verification"

if ! command -v pnpm >/dev/null 2>&1; then
  echo "[verify-all] pnpm not found. Install pnpm before running full verification."
  exit 1
fi

bash scripts/verify/verify-docs.sh
bash scripts/verify/verify-api.sh
bash scripts/verify/verify-db.sh
bash scripts/verify/verify-security.sh

has_workspace_script() {
  local script_name="$1"
  find apps packages tests -mindepth 2 -maxdepth 2 -name package.json -print0 2>/dev/null \
    | xargs -0 grep -lE "\"${script_name}\"[[:space:]]*:" 2>/dev/null \
    | grep -q .
}

package_has_script() {
  local package_json="$1"
  local script_name="$2"

  [[ -f "$package_json" ]] && grep -Eq "\"${script_name}\"[[:space:]]*:" "$package_json"
}

run_or_skip() {
  local script_name="$1"
  shift

  if has_workspace_script "$script_name"; then
    echo "[verify-all] Running: $*"
    "$@"
  else
    echo "[verify-all] Skip $*: no workspace package defines script '${script_name}' yet."
  fi
}

run_or_skip "lint" pnpm lint
run_or_skip "typecheck" pnpm typecheck
run_or_skip "test" pnpm test
run_or_skip "build" pnpm build

if package_has_script "tests/e2e/package.json" "test"; then
  echo "[verify-all] Running: pnpm test:e2e"
  pnpm test:e2e
else
  echo "[verify-all] Skip pnpm test:e2e: tests/e2e package is not initialized yet."
fi

echo "[verify-all] Done"
