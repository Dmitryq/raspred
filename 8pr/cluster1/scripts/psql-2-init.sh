#!/usr/bin/env bash
set -euo pipefail

echo "[psql-2-init] waiting for postgres..."
until pg_isready -h 127.0.0.1 -p 5432 -U "$POSTGRES_USER" >/dev/null 2>&1; do
  sleep 1
done

export PGPASSWORD="$POSTGRES_PASSWORD"

echo "[psql-2-init] create hosts table and insert hostname..."
psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" <<'SQL'
CREATE TABLE IF NOT EXISTS hosts(
  hostname TEXT PRIMARY KEY,
  created_at TIMESTAMP DEFAULT now()
);
INSERT INTO hosts(hostname, created_at) 
  VALUES (pg_read_file('/etc/hostname')::text, now())
ON CONFLICT DO NOTHING;
SQL

echo "[psql-2-init] create randon table and insert initial row..."
psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" <<'SQL'
CREATE TABLE IF NOT EXISTS randon (
  id         BIGSERIAL PRIMARY KEY,
  val_int    INT                 NOT NULL,
  val_float  NUMERIC(10,4)       NOT NULL,
  tag        TEXT                NOT NULL,
  created_at TIMESTAMPTZ         NOT NULL DEFAULT now()
);

INSERT INTO randon (val_int, val_float, tag)
VALUES (
  (random()*10000)::int,
  round((random()*100)::numeric, 4),
  substr(md5(random()::text), 1, 12)
);
SQL

echo "[psql-2-init] done."
