import os, time, random, string
from datetime import datetime, timezone

import requests
from pymongo import MongoClient

INTERVAL = int(os.getenv("INTERVAL_SECONDS", "10"))
LOGSTASH_URL = os.getenv("LOGSTASH_URL", "").strip()

MONGO1_URI = os.getenv("MONGO1_URI")
MONGO1_DB = os.getenv("MONGO1_DB", "db1")
MONGO1_COL = os.getenv("MONGO1_COLLECTION", "data")

MONGO2_URI = os.getenv("MONGO2_URI")
MONGO2_DB = os.getenv("MONGO2_DB", "db2")
MONGO2_COL = os.getenv("MONGO2_COLLECTION", "data")


def rnd_tag(n=10):
    return "".join(random.choice(string.ascii_lowercase + string.digits) for _ in range(n))


def json_safe(x):
    try:
        from bson import ObjectId
        if isinstance(x, ObjectId):
            return str(x)
    except Exception:
        pass

    if isinstance(x, datetime):
        return x.isoformat()

    if isinstance(x, dict):
        return {k: json_safe(v) for k, v in x.items()}
    if isinstance(x, (list, tuple)):
        return [json_safe(v) for v in x]
    return x


def post_logstash(payload: dict):
    if not LOGSTASH_URL:
        print("[producer] LOGSTASH_URL empty", flush=True)
        return

    payload = json_safe(payload)
    try:
        r = requests.post(LOGSTASH_URL, json=payload, timeout=2)
        print(f"[producer] logstash {r.status_code} event_type={payload.get('event_type')}", flush=True)
        if r.status_code >= 300:
            print(f"[producer] logstash body: {r.text[:200]}", flush=True)
    except Exception as e:
        print(f"[producer] logstash error: {e}", flush=True)


def connect(uri: str):
    return MongoClient(uri, serverSelectionTimeoutMS=2000)


clients = {}
if MONGO1_URI:
    clients["mongo1"] = connect(MONGO1_URI)
if MONGO2_URI:
    clients["mongo2"] = connect(MONGO2_URI)

print(f"[producer] start interval={INTERVAL}s logstash={'on' if LOGSTASH_URL else 'off'}", flush=True)

while True:
    ts = datetime.now(timezone.utc).isoformat()
    base = {
        "ts": ts,
        "val_int": random.randint(0, 10000),
        "val_float": round(random.random() * 100, 4),
        "tag": rnd_tag(12),
    }

    # mongo-1
    if "mongo1" in clients:
        try:
            doc = dict(base)  # важно: копия!
            r = clients["mongo1"][MONGO1_DB][MONGO1_COL].insert_one(doc)
            inserted_id = str(r.inserted_id)

            post_logstash({
                "event_type": "mongo_insert",
                "source": "mongo-1",
                "db": MONGO1_DB,
                "collection": MONGO1_COL,
                "inserted_id": inserted_id,
                **base,  
            })
            print(f"[producer] mongo-1 inserted {inserted_id}", flush=True)
        except Exception as e:
            post_logstash({"event_type": "mongo_error", "source": "mongo-1", "error": str(e), "ts": ts})

    # mongo-2
    if "mongo2" in clients:
        try:
            doc = dict(base)  # важно: копия!
            r = clients["mongo2"][MONGO2_DB][MONGO2_COL].insert_one(doc)
            inserted_id = str(r.inserted_id)

            post_logstash({
                "event_type": "mongo_insert",
                "source": "mongo-2",
                "db": MONGO2_DB,
                "collection": MONGO2_COL,
                "inserted_id": inserted_id,
                **base, 
            })
            print(f"[producer] mongo-2 inserted {inserted_id}", flush=True)
        except Exception as e:
            post_logstash({"event_type": "mongo_error", "source": "mongo-2", "error": str(e), "ts": ts})

    time.sleep(INTERVAL)
