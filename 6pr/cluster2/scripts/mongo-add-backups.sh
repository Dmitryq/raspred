#!/usr/bin/env bash
set -euo pipefail

echo "[job] Waiting for PRIMARY..."
until mongosh "mongodb://${MONGO_ROOT_USER}:${MONGO_ROOT_PASS}@${MONGO_PRIMARY_HOST}/admin" \
  --quiet --eval 'db.hello().isWritablePrimary' | grep -q true; do
  sleep 3
done
echo "[job] PRIMARY is up."

echo "[job] Waiting for backup members DNS..."
for H in "${MEMBER0}" "${MEMBER1}" "${MEMBER2}"; do
  until getent hosts "${H%%:*}" >/dev/null 2>&1; do
    echo "  - waiting DNS for ${H}..."
    sleep 2
  done
done

ADD_JS='
  var m0 = "'"${MEMBER0}"'";
  var m1 = "'"${MEMBER1}"'";
  var m2 = "'"${MEMBER2}"'";

  function ensureMember(host, cfg) {
    var exists = cfg.members.some(function(m){ return m.host === host; });
    if (exists) { print("[job] Member already present: " + host); return cfg; }
    print("[job] Adding member: " + host);
    var id = cfg.members.length;
    cfg.members.push({_id: id, host: host});
    return cfg;
  }
  function ensureMemberNonVoting(host, cfg) {
    var exists = cfg.members.some(function(m){ return m.host === host; });
    if (exists) { print("[job] Member already present (nv): " + host); return cfg; }
    print("[job] Adding non-voting member: " + host);
    var id = cfg.members.length;
    cfg.members.push({_id: id, host: host, votes: 0, priority: 0});
    return cfg;
  }

  var cfg = rs.conf();
  cfg = ensureMember(m0, cfg);
  cfg = ensureMember(m1, cfg);
  cfg = ensureMemberNonVoting(m2, cfg);
  rs.reconfig(cfg, {force:false});
  printjson(rs.status().members.map(function(m){ return {host:m.name, stateStr:m.stateStr}; }));
'

echo "[job] Reconfiguring RS to add backups..."
mongosh "mongodb://${MONGO_ROOT_USER}:${MONGO_ROOT_PASS}@${MONGO_PRIMARY_HOST}/admin" \
  --quiet --eval "${ADD_JS}"
echo "[job] Done."
