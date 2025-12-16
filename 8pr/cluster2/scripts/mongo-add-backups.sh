#!/usr/bin/env bash
set -euo pipefail

PRIMARY_URI="mongodb://${MONGO_ROOT_USER}:${MONGO_ROOT_PASS}@${MONGO_PRIMARY_HOST}/admin"

echo "[job] Waiting for PRIMARY DNS..."
until getent hosts "${MONGO_PRIMARY_HOST%%:*}" >/dev/null 2>&1; do
  echo "  - waiting DNS for ${MONGO_PRIMARY_HOST}..."
  sleep 2
done

echo "[job] Waiting for PRIMARY..."
until mongosh "$PRIMARY_URI" --quiet --eval 'db.hello().isWritablePrimary' | grep -q true; do
  sleep 3
done
echo "[job] PRIMARY is up."

echo "[job] Waiting for backup members DNS..."
for i in $(seq 0 $((BACKUP_COUNT-1))); do
  H="${BACKUP_STS}-${i}.${BACKUP_SVC}:27017"
  until getent hosts "${H%%:*}" >/dev/null 2>&1; do
    echo "  - waiting DNS for ${H}..."
    sleep 2
  done
done

ADD_JS='
  var sts = "'"${BACKUP_STS}"'";
  var svc = "'"${BACKUP_SVC}"'";
  var count = '"${BACKUP_COUNT}"';

  function ensure(host, cfg, nonVoting) {
    var exists = cfg.members.some(function(m){ return m.host === host; });
    if (exists) { print("[job] Member already present: " + host); return cfg; }

    var maxId = -1;
    cfg.members.forEach(function(m){ if (m._id > maxId) maxId = m._id; });
    var id = maxId + 1;

    if (nonVoting) {
      print("[job] Adding non-voting member: " + host);
      cfg.members.push({_id: id, host: host, votes: 0, priority: 0});
    } else {
      print("[job] Adding member: " + host);
      cfg.members.push({_id: id, host: host});
    }
    return cfg;
  }

  var cfg = rs.conf();

  for (var i = 0; i < count; i++) {
    var host = sts + "-" + i + "." + svc + ":27017";
    var nonVoting = (i === (count - 1));
    cfg = ensure(host, cfg, nonVoting);
  }

  rs.reconfig(cfg, {force:false});
  printjson(rs.status().members.map(function(m){ return {host:m.name, stateStr:m.stateStr}; }));
'

echo "[job] Reconfiguring RS to add backups..."
mongosh "$PRIMARY_URI" --quiet --eval "${ADD_JS}"
echo "[job] Done."
