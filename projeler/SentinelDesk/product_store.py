"""P3 yerel kimlik ve olay deposu. Yalnız sabit sentetik fixture'lar alınır."""
from contextlib import closing
import hashlib
import json
from pathlib import Path
import re
import secrets
import sqlite3
import sys

FIXTURES = {
    "ops": "fe6197f959243b6d5f65eccb3f8392f14623845a200e9787c0b567336fa996a0",
    "other": "8b2e5a6209f2a14ae0577ad85613743bc04cc05042e3e30d8056e56f7de8e8c4",
}
ROLES = {"admin", "analyst", "viewer"}
MAX_INPUT = 4096


class Denied(ValueError):
    """Aynı hata bilinmeyen, iptal edilmiş ve yetkisiz kimliği kapsar."""


def connect(database):
    db = sqlite3.connect(database, timeout=2)
    db.execute("PRAGMA foreign_keys=ON")
    # SQLite dosyasının sürümünü tanı; yeni olmayan şemayı sessizce ezme.
    version = db.execute("PRAGMA user_version").fetchone()[0]
    if version not in (0, 1):
        db.close()
        raise ValueError("SCHEMA")
    with db:
        db.execute("CREATE TABLE IF NOT EXISTS identities (digest TEXT PRIMARY KEY, role TEXT NOT NULL, team TEXT NOT NULL, active INTEGER NOT NULL CHECK(active IN (0,1)))")
        db.execute("CREATE TABLE IF NOT EXISTS events (id TEXT PRIMARY KEY, source TEXT NOT NULL, line INTEGER NOT NULL CHECK(line>0), team TEXT NOT NULL, service TEXT NOT NULL, level TEXT NOT NULL, message TEXT NOT NULL)")
        db.execute("CREATE TABLE IF NOT EXISTS audit (id INTEGER PRIMARY KEY, action TEXT NOT NULL, role TEXT NOT NULL, count INTEGER NOT NULL, created TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)")
        db.execute("PRAGMA user_version=1")
    return db


def digest(token):
    if not isinstance(token, str) or not re.fullmatch(r"[0-9a-f]{64}", token):
        raise Denied("FORBIDDEN")
    return hashlib.sha256(token.encode("ascii")).hexdigest()


def provision(database, role, team):
    if role not in ROLES or team not in FIXTURES:
        raise ValueError("IDENTITY")
    token = secrets.token_hex(32)
    with closing(connect(database)) as db, db:
        db.execute("INSERT INTO identities VALUES (?, ?, ?, 1)", (digest(token), role, team))
    return token


def identity(db, token):
    row = db.execute("SELECT digest,role,team,active FROM identities WHERE digest=?", (digest(token),)).fetchone()
    if row is None or not row[3] or not secrets.compare_digest(row[0], digest(token)):
        raise Denied("FORBIDDEN")
    return row[1], row[2]


def masked(message):
    message = re.sub(r"(?i)\b(?:token|password|secret)=[^\s]+", "credential=[REDACTED]", message)
    return re.sub(r"[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}", "[REDACTED]", message)


def fixture_rows():
    rows = []
    for team, expected in FIXTURES.items():
        payload = (Path(__file__).parent / "fixtures" / f"{team}.jsonl").read_bytes()
        if hashlib.sha256(payload).hexdigest() != expected:
            raise ValueError("FIXTURE_CHANGED")
        for number, raw in enumerate(payload.splitlines(), 1):
            event = json.loads(raw)
            # Aktarım sınırında P1 sözleşmesini bağımsız doğrula.
            if (type(event) is not dict or set(event) != {"level", "message"}
                    or event["level"] not in {"info", "warning", "error"}
                    or not isinstance(event["message"], str)
                    or not 1 <= len(event["message"]) <= 256
                    or any(ord(c) < 32 or ord(c) == 127 for c in event["message"])):
                raise ValueError("FIXTURE_FORMAT")
            service = re.match(r"service=(api|worker)\b", event["message"])
            if service is None:
                raise ValueError("FIXTURE_SERVICE")
            event_id = "evt_" + hashlib.sha256(f"{expected}:{number}".encode("ascii") + raw).hexdigest()
            rows.append((event_id, "src_" + expected, number, team,
                         service[1], event["level"], masked(event["message"])))
    return rows


def execute(database, request):
    if type(request) is not dict or set(request) != {"op", "token"}:
        raise ValueError("REQUEST")
    with closing(connect(database)) as db:
        role, team = identity(db, request["token"])
        op = request["op"]
        if op == "import":
            if role != "admin":
                raise Denied("FORBIDDEN")
            rows = fixture_rows()
            with db:
                db.executemany("INSERT INTO events VALUES (?,?,?,?,?,?,?) ON CONFLICT(id) DO NOTHING", rows)
                db.execute("INSERT INTO audit(action,role,count) VALUES ('import',?,?)", (role, len(rows)))
            return {"imported": len(rows)}
        if op == "explain" and role not in {"admin", "analyst"}:
            raise Denied("FORBIDDEN")
        if op not in {"events", "explain", "health"}:
            raise ValueError("OP")
        if op == "health":
            return {"role": role}
        rows = db.execute("SELECT id,source,line,service,level,message FROM events WHERE team=? ORDER BY service,id", (team,)).fetchall()
        events = [dict(zip(("id", "source", "line", "group", "level", "message"), row)) for row in rows]
        # Korelasyon yalnız bu kimliğin görebildiği aynı servis olayları arasındadır.
        for event in events:
            event["related"] = [other["id"] for other in events
                                if other["group"] == event["group"] and other["id"] != event["id"]]
        with db:
            db.execute("INSERT INTO audit(action,role,count) VALUES (?,?,?)", (op, role, len(events)))
        return {"events": events, "role": role, "team": team}


def main(argv):
    try:
        if len(argv) == 4 and argv[1] == "provision":
            # Dizin izinlerini işletim sistemi/hak sahibi yönetir. Token yalnız bir kez stdout'a çıkar.
            print(provision(argv[0], argv[2], argv[3]))
        elif len(argv) == 2 and argv[1] == "request":
            raw = sys.stdin.buffer.read(MAX_INPUT + 1)
            if len(raw) > MAX_INPUT:
                raise ValueError("REQUEST")
            result = execute(argv[0], json.loads(raw))
            print(json.dumps(result, ensure_ascii=False, separators=(",", ":")))
        elif len(argv) == 2 and argv[1] == "revoke":
            token = sys.stdin.read(65).strip()
            with closing(connect(argv[0])) as db, db:
                db.execute("UPDATE identities SET active=0 WHERE digest=?", (digest(token),))
            print("REVOKED")
        else:
            raise ValueError("USAGE")
        return 0
    except Denied:
        print("FORBIDDEN", file=sys.stderr)
        return 3
    except (ValueError, OSError, sqlite3.Error, KeyError, TypeError, UnicodeError):
        print("STORAGE_UNAVAILABLE", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
