#!/usr/bin/env bash
set -euo pipefail

echo "[psql-sync] waiting for SRC postgres..."
until pg_isready -h "$SRC_HOST" -U "$SRC_USER" >/dev/null 2>&1; do
  sleep 1
done

echo "[psql-sync] waiting for DST postgres..."
until pg_isready -h "$DST_HOST" -U "$DST_USER" >/dev/null 2>&1; do
  sleep 1
done

echo "[psql-sync] running pg_dump from ${SRC_HOST}/${SRC_DB}..."
export PGPASSWORD="$SRC_PASS"
pg_dump -Fc -h "$SRC_HOST" -U "$SRC_USER" "$SRC_DB" > /tmp/dump.dump

echo "[psql-sync] restoring dump into ${DST_HOST}/${DST_DB}..."
export PGPASSWORD="$DST_PASS"
pg_restore -c -h "$DST_HOST" -U "$DST_USER" -d "$DST_DB" /tmp/dump.dump

echo "[psql-sync] done."
