#!/usr/bin/env bash
set -euo pipefail

INTERVAL="${INTERVAL_SECONDS:-30}"

log() { echo "[generator] $*"; }

insert_random() {
  local host="$1" db="$2" user="$3" pass="$4" label="$5"

  PGPASSWORD="$pass" psql -h "$host" -U "$user" -d "$db" <<SQL
INSERT INTO randon (val_int, val_float, tag)
VALUES (
  (random()*10000)::int,
  round((random()*100)::numeric, 4),
  '${label}-'||substr(md5(random()::text), 1, 8)
);
SQL
}

log "start, interval=${INTERVAL}s"

while true; do
  if [[ -n "${PSQL1_HOST:-}" ]]; then
    log "insert into psql1 (${PSQL1_HOST}/${PSQL1_DB})"
    insert_random "$PSQL1_HOST" "$PSQL1_DB" "$PSQL1_USER" "$PSQL1_PASS" "psql1" || log "error insert psql1"
  fi

  if [[ -n "${PSQL2_HOST:-}" ]]; then
    log "insert into psql2 (${PSQL2_HOST}/${PSQL2_DB})"
    insert_random "$PSQL2_HOST" "$PSQL2_DB" "$PSQL2_USER" "$PSQL2_PASS" "psql2" || log "error insert psql2"
  fi

  sleep "$INTERVAL"
done
