from contextlib import closing
import hashlib
import json
from pathlib import Path
import sqlite3
import tempfile
import unittest

from product_store import Denied, execute, fixture_rows, provision


class ProductStoreTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.db = Path(self.temp.name) / "events.sqlite"
        self.admin = provision(self.db, "admin", "ops")
        self.analyst = provision(self.db, "analyst", "ops")
        self.viewer = provision(self.db, "viewer", "other")

    def call(self, op, token):
        return execute(self.db, {"op": op, "token": token})

    def test_random_token_hash_role_revocation_and_restart(self):
        second = provision(self.db, "analyst", "ops")
        self.assertTrue(self.analyst != second, "Tokens must be independently generated")
        with closing(sqlite3.connect(self.db)) as db:
            rows = db.execute("SELECT digest FROM identities").fetchall()
            self.assertIn((hashlib.sha256(self.analyst.encode()).hexdigest(),), rows)
            self.assertFalse(self.analyst in self.db.read_bytes().decode("latin1"), "Raw token persisted")
            db.execute("UPDATE identities SET active=0 WHERE digest=?", (hashlib.sha256(second.encode()).hexdigest(),))
            db.commit()
        with self.assertRaises(Denied):
            self.call("events", second)
        self.assertEqual(self.call("health", self.analyst), {"role": "analyst"})
        for token in ("", "0" * 64, "' OR 1=1 --"):
            with self.assertRaises(Denied):
                self.call("events", token)
        with self.assertRaises(ValueError):
            provision(self.db, "root", "ops")

    def test_atomic_import_idempotency_masking_isolation_and_correlation(self):
        for token in (self.analyst, self.viewer):
            with self.assertRaises(Denied):
                self.call("import", token)
        self.assertEqual(self.call("import", self.admin), {"imported": 4})
        self.call("import", self.admin)
        ops = self.call("events", self.analyst)["events"]
        other = self.call("events", self.viewer)["events"]
        self.assertEqual((len(ops), len(other)), (3, 1))
        self.assertTrue(set(x["id"] for x in ops).isdisjoint(x["id"] for x in other))
        serialized = json.dumps(ops)
        for secret in ("ogrenci@example.test", "DEMO_ONLY", "SYNTHETIC_ONLY", "LOCAL_FIXTURE"):
            self.assertNotIn(secret, serialized)
            self.assertNotIn(secret.encode(), self.db.read_bytes())
        api = [x for x in ops if x["group"] == "api"]
        self.assertEqual(api[0]["related"], [api[1]["id"]])
        self.assertEqual(api[1]["related"], [api[0]["id"]])
        self.assertEqual(self.call("events", self.analyst)["events"], ops)
        with self.assertRaises(Denied):
            self.call("explain", self.viewer)

    def test_unknown_request_preserves_existing_events(self):
        self.call("import", self.admin)
        before = self.call("events", self.analyst)["events"]
        for request in ({"op": "import", "token": self.admin, "path": "../../secret"},
                        {"op": "DROP TABLE events", "token": self.admin}):
            with self.assertRaises(ValueError):
                execute(self.db, request)
        self.assertEqual(self.call("events", self.analyst)["events"], before)
        self.assertEqual(len(fixture_rows()), 4)


if __name__ == "__main__":
    unittest.main()
