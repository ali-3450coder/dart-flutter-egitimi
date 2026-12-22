from pathlib import Path
import os
import shutil
import json
import sqlite3
import subprocess
import sys
import tempfile
import unittest

def _which_dart():
    """PATH'teki dart Windows'ta dart.bat sarmalayıcısı olabilir; zaman aşımında
    sarmalayıcı öldürülse de asıl dart.exe yaşar. Doğrudan dart.exe'yi tercih et."""
    found = shutil.which('dart')
    if found and found.lower().endswith(('.bat', '.cmd')):
        exe = os.path.join(os.path.dirname(found), 'cache', 'dart-sdk', 'bin', 'dart.exe')
        if os.path.isfile(exe):
            return exe
    return found


HERE = Path(__file__).resolve().parent
P1 = HERE.parents[1] / "code/F08_M06"
DART = os.environ.get("DART_BIN") or _which_dart() or "dart"


class ImportTest(unittest.TestCase):
    def test_actual_p1_to_sqlite(self):
        report = subprocess.run(
            [DART, "main.dart", "--input", "fixtures/partial.jsonl", "--level", "error"],
            cwd=P1, capture_output=True, timeout=30,
        )
        self.assertEqual(report.returncode, 1, report.stderr)
        values = json.loads(report.stdout)
        self.assertGreater(values["rejected"], 0)
        self.assertGreater(values["matched"], 0)
        with tempfile.TemporaryDirectory() as path:
            database = Path(path) / "sentinel.sqlite"
            command = [sys.executable, "-B", str(HERE / "import_logscope.py"), str(database)]

            def run(payload):
                return subprocess.run(command, input=payload, capture_output=True, timeout=15)

            def reopen():
                db = sqlite3.connect(database)
                try:
                    return db.execute("SELECT * FROM logscope_summary").fetchall()
                finally:
                    db.close()

            first = run(report.stdout)
            self.assertEqual(first.returncode, 0, first.stderr)
            self.assertEqual(run(json.dumps(values, indent=2).encode()).stdout, first.stdout)
            expected = (first.stdout.decode().strip(), values["accepted"], values["rejected"],
                        values["matched"], *(values["levels"][k] for k in ("info", "warning", "error")))
            self.assertEqual(reopen(), [expected])
            for payload in (
                b"", b"\xff", b" " * 513,
                json.dumps({**values, "message": "private fixture"}).encode(),
                json.dumps({**values, "accepted": True}).encode(),
                json.dumps({**values, "matched": values["accepted"] + 1}).encode(),
                report.stdout.replace(b'{"accepted":', b'{"accepted":0,"accepted":', 1),
            ):
                failure = run(payload)
                self.assertEqual((failure.returncode, failure.stdout, failure.stderr.strip()),
                                 (2, b"", b"INVALID_REPORT"))
            self.assertEqual(reopen(), [expected])


if __name__ == "__main__":
    unittest.main()
