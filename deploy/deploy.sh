#!/usr/bin/env bash
# Deploy schema + RLS + procedures to an Azure SQL DB via sqlcmd.
# Usage:
#   SQL_SERVER=myserver.database.windows.net \
#   SQL_DB=multitenant SQL_USER=admin SQL_PASSWORD=... \
#   bash deploy/deploy.sh
set -euo pipefail

: "${SQL_SERVER:?SQL_SERVER not set}"
: "${SQL_DB:?SQL_DB not set}"
: "${SQL_USER:?SQL_USER not set}"
: "${SQL_PASSWORD:?SQL_PASSWORD not set}"

CMD=(sqlcmd -S "$SQL_SERVER" -d "$SQL_DB" -U "$SQL_USER" -P "$SQL_PASSWORD" -b)

echo "Applying schema..."
for f in sql/001_schema.sql sql/002_security_function.sql sql/003_security_policy.sql \
         sql/004_indexes.sql sql/006_audit.sql; do
    echo "  -> $f"
    "${CMD[@]}" -i "$f"
done

echo "Applying procedures..."
for f in sql/procedures/*.sql; do
    echo "  -> $f"
    "${CMD[@]}" -i "$f"
done

echo "Applying views..."
for f in sql/views/*.sql; do
    echo "  -> $f"
    "${CMD[@]}" -i "$f"
done

echo "Seeding sample tenants (once)..."
"${CMD[@]}" -i sql/005_seed_tenants.sql

echo "Running tests..."
for f in sql/tests/*.sql; do
    echo "  -> $f"
    "${CMD[@]}" -i "$f"
done

echo "Deployment complete."
