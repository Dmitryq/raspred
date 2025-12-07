#!/usr/bin/env bash
set -euo pipefail

echo "[psql-replica-init] waiting for postgres..."

until pg_isready -h 127.0.0.1 -p 5432 -U "$POSTGRES_USER" >/dev/null 2>&1; do
  sleep 1
done

export PGPASSWORD="$POSTGRES_PASSWORD"

echo "[psql-replica-init] ensure role psql2 (without login)..."
psql -U "$POSTGRES_USER" -d postgres <<'SQL'
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='psql2') THEN
    CREATE ROLE psql2;
  END IF;
END$$;
SQL

echo "[psql-replica-init] done."
