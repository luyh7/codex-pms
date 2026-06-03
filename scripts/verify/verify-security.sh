#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

echo "[verify-security] Checking security and rule sensor"

secret_scan_file="${TMPDIR:-/tmp}/hotel-pms-secret-scan.txt"

if grep -R \
  --exclude-dir=.git \
  --exclude-dir=node_modules \
  --exclude-dir=dist \
  --exclude-dir=build \
  --exclude-dir=coverage \
  --exclude-dir=playwright-report \
  --exclude=".env.example" \
  --exclude="verify-security.sh" \
  -nE "(sk_live_|pk_live_|BEGIN (RSA|OPENSSH|EC) PRIVATE KEY|DATABASE_URL=postgresql://.+@)" . >"$secret_scan_file" 2>/dev/null; then
  echo "[verify-security] Potential secret-like value found:"
  cat "$secret_scan_file"
  exit 1
fi

if [[ ! -f "apps/api/package.json" ]]; then
  echo "[verify-security] Skip code-level permission/audit/billing checks: apps/api is not initialized yet."
  echo "[verify-security] apps/api initialization must add backend permission, audit, and billing safety checks."
  exit 0
fi

if [[ ! -d "apps/api/src" ]]; then
  echo "[verify-security] apps/api is initialized but apps/api/src is missing."
  exit 1
fi

controller_check_failed=false
while IFS= read -r controller; do
  controller_name="$(basename "$controller")"

  case "$controller_name" in
    auth.controller.ts|health.controller.ts)
      continue
      ;;
  esac

  if grep -Eq "@(Get|Post|Patch|Put|Delete)\\(" "$controller"; then
    if ! grep -Eq "@(Public|Permissions|RequirePermission|RequirePermissions|Permission)\\b|@UseGuards" "$controller"; then
      echo "[verify-security] Controller endpoint lacks explicit permission/public marker: $controller"
      controller_check_failed=true
    fi
  fi
done < <(find apps/api/src -name "*controller.ts" -print)

if [[ "$controller_check_failed" == "true" ]]; then
  exit 1
fi

if grep -R -iqE "(folio|folioItem|payment|refund|taxRule|tax-rule|role|permission|reservation|stay|setting)" apps/api/src; then
  if ! grep -R -iqE "(AuditLog|auditLog|audit-log|audit)" apps/api/src; then
    echo "[verify-security] Sensitive domain code exists but no AuditLog implementation marker was found."
    exit 1
  fi
fi

if grep -R -nEi "(folio|folioItem|payment|refund)\\.(delete|deleteMany)\\b" apps/api/src; then
  echo "[verify-security] Financial records must not be physically deleted."
  exit 1
fi

if grep -R -nEi "auditLog\\.(update|updateMany|delete|deleteMany)\\b" apps/api/src; then
  echo "[verify-security] AuditLog must be append-only and must not be updated or deleted."
  exit 1
fi

if grep -R -nE "@Delete\\(" apps/api/src | grep -Ei "(folio|payment|refund|audit)" >/dev/null; then
  echo "[verify-security] Delete endpoints are not allowed for financial records or AuditLog."
  exit 1
fi

schema_path="packages/database/prisma/schema.prisma"
if [[ -f "$schema_path" ]]; then
  if grep -nEi "^[[:space:]]*[A-Za-z0-9_]*(amount|price|rate|fee|tax|revenue|refund|payment|commission)[A-Za-z0-9_]*[[:space:]]+(Float|Double)\\b" "$schema_path"; then
    echo "[verify-security] Money-like fields must use Decimal, not Float or Double."
    exit 1
  fi

  if grep -nEi "model[[:space:]]+AuditLog" "$schema_path" >/dev/null; then
    if grep -R -nEi "auditLog\\.(update|updateMany|delete|deleteMany)\\b" apps/api/src; then
      echo "[verify-security] AuditLog mutation code is forbidden."
      exit 1
    fi
  fi
fi

echo "[verify-security] OK"
