#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

echo "[verify-db] Checking database sensor"

if [[ ! -f "packages/database/package.json" ]]; then
  echo "[verify-db] Skip Prisma migration check: packages/database is not initialized yet."
  echo "[verify-db] packages/database initialization must add Prisma schema and database verify scripts."
  exit 0
fi

package_has_script() {
  local package_json="$1"
  local script_name="$2"

  grep -Eq "\"${script_name}\"[[:space:]]*:" "$package_json"
}

schema_path="packages/database/prisma/schema.prisma"

if [[ ! -s "$schema_path" ]]; then
  echo "[verify-db] Missing Prisma schema: $schema_path"
  exit 1
fi

if ! package_has_script "packages/database/package.json" "db:validate"; then
  echo "[verify-db] packages/database/package.json must define script 'db:validate'."
  exit 1
fi

echo "[verify-db] Running: pnpm --dir packages/database run db:validate"
pnpm --dir packages/database run db:validate

if grep -Eq "^[[:space:]]*model[[:space:]]+[A-Za-z0-9_]+" "$schema_path"; then
  if [[ ! -d "packages/database/prisma/migrations" ]]; then
    echo "[verify-db] Prisma models exist but migrations directory is missing."
    exit 1
  fi

  if ! package_has_script "packages/database/package.json" "db:migrate:check"; then
    echo "[verify-db] packages/database/package.json must define script 'db:migrate:check' once models exist."
    exit 1
  fi

  echo "[verify-db] Running: pnpm --dir packages/database run db:migrate:check"
  pnpm --dir packages/database run db:migrate:check
fi

if grep -nEi "^[[:space:]]*[A-Za-z0-9_]*(amount|price|rate|fee|tax|revenue|refund|payment|commission)[A-Za-z0-9_]*[[:space:]]+(Float|Double)\\b" "$schema_path"; then
  echo "[verify-db] Money-like fields must use Decimal, not Float or Double."
  exit 1
fi

if package_has_script "packages/database/package.json" "db:seed:check"; then
  echo "[verify-db] Running: pnpm --dir packages/database run db:seed:check"
  pnpm --dir packages/database run db:seed:check
else
  echo "[verify-db] Skip db:seed:check: package script is not defined yet."
fi

echo "[verify-db] OK"
