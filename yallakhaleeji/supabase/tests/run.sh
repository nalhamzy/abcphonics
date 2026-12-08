#!/usr/bin/env bash
# Applies the migrations to a throwaway database on a plain Postgres 15+ and
# runs the RLS assertions. Connection comes from the usual libpq variables:
#   PGHOST=127.0.0.1 PGPORT=5432 PGUSER=postgres [PGPASSWORD=...] tests/run.sh
# The connecting role must be a superuser (it creates roles and a database).
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
db="yk_rls_test_$$"
psql_q=(psql -X -q -v ON_ERROR_STOP=1)

"${psql_q[@]}" -d postgres -c "create database ${db}"
trap '"${psql_q[@]}" -d postgres -c "drop database if exists ${db} with (force)"' EXIT

"${psql_q[@]}" -d "$db" -f "$here/supabase_stubs.sql"
for migration in "$here"/../migrations/*.sql; do
  echo "applying $(basename "$migration")"
  "${psql_q[@]}" -d "$db" -f "$migration"
done
"${psql_q[@]}" -d "$db" -f "$here/rls_test.sql"
