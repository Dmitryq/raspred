#!/usr/bin/env bash
set -euo pipefail
log(){ echo "[rs-init] $*"; }

USER="${MONGO_INITDB_ROOT_USERNAME:-root}"
PASS="${MONGO_INITDB_ROOT_PASSWORD:-rootpass}"
URI="mongodb://${USER}:${PASS}@127.0.0.1:27017/admin?directConnection=true"

# В rs лучше писать pod DNS, а не сервис без podname
PRIMARY_HOST="mongo-1-0.mongo-1-svc:27017"

log "waiting for mongod/auth..."
until mongosh "$URI" --quiet --eval 'db.runCommand({ping:1}).ok' | grep -qE '^(1|true)$'; do
  sleep 2
done

# если реплика уже есть — выходим
if mongosh "$URI" --quiet --eval 'db.hello().setName' | grep -q '^rs0$'; then
  log "replica set already configured — skip"
  exit 0
fi

log "rs.initiate()..."
mongosh "$URI" --quiet --eval "
  rs.initiate({_id:'rs0', members:[{_id:0, host:'${PRIMARY_HOST}'}]})
"

log "waiting PRIMARY..."
until mongosh "$URI" --quiet --eval 'db.hello().isWritablePrimary' | grep -q true; do
  sleep 2
done

log "done"
