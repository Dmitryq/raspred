#!/usr/bin/env bash
set -euo pipefail

echo "[psql-sync] wait SRC..."
until pg_isready -h "$SRC_HOST" -U "$SRC_USER" >/dev/null 2>&1; do sleep 1; done

echo "[psql-sync] dump from ${SRC_HOST}/${SRC_DB}"
export PGPASSWORD="$SRC_PASS"
pg_dump -Fc -h "$SRC_HOST" -U "$SRC_USER" "$SRC_DB" > /tmp/dump.dump

for i in $(seq 0 $((DST_COUNT-1))); do
  host="${DST_STS}-${i}.${DST_HEADLESS}"
  echo "[psql-sync] wait DST $host..."
  until pg_isready -h "$host" -U "$DST_USER" >/dev/null 2>&1; do sleep 1; done

  echo "[psql-sync] restore to $host/${DST_DB}"
  export PGPASSWORD="$DST_PASS"
  psql -h "$host" -U "$DST_USER" -d postgres -v ON_ERROR_STOP=1 -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname='${DST_DB}' AND pid<>pg_backend_pid();"

  pg_restore -c --if-exists -h "$host" -U "$DST_USER" -d "$DST_DB" /tmp/dump.dump
done

echo "[psql-sync] done"
