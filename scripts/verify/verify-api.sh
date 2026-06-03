#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

echo "[verify-api] Checking API contract sensor"

if [[ ! -s "docs/07-api-design.md" ]]; then
  echo "[verify-api] Missing docs/07-api-design.md"
  exit 1
fi

required_api_markers=(
  "/api/v1"
  "默认需要认证"
  "OpenAPI"
)

for marker in "${required_api_markers[@]}"; do
  if ! grep -Fq "$marker" docs/07-api-design.md; then
    echo "[verify-api] docs/07-api-design.md missing required marker: $marker"
    exit 1
  fi
done

if [[ ! -f "apps/api/package.json" ]]; then
  echo "[verify-api] Skip OpenAPI contract check: apps/api is not initialized yet."
  echo "[verify-api] apps/api initialization must add OpenAPI contract and openapi:check script."
  exit 0
fi

package_has_script() {
  local package_json="$1"
  local script_name="$2"

  grep -Eq "\"${script_name}\"[[:space:]]*:" "$package_json"
}

has_openapi_contract=false
for contract in \
  docs/openapi.json \
  docs/openapi.yaml \
  docs/openapi.yml \
  apps/api/openapi.json \
  apps/api/openapi.yaml \
  apps/api/openapi.yml
do
  if [[ -s "$contract" ]]; then
    has_openapi_contract=true
    break
  fi
done

if [[ "$has_openapi_contract" != "true" ]]; then
  echo "[verify-api] Missing committed OpenAPI contract. Expected docs/openapi.json, docs/openapi.yaml, or apps/api/openapi.*."
  exit 1
fi

if ! package_has_script "apps/api/package.json" "openapi:check"; then
  echo "[verify-api] apps/api/package.json must define script 'openapi:check'."
  exit 1
fi

echo "[verify-api] Running: pnpm --dir apps/api run openapi:check"
pnpm --dir apps/api run openapi:check

echo "[verify-api] OK"
