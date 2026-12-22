from contextlib import closing
from http.client import HTTPConnection
import json
from pathlib import Path
import tempfile
from threading import Thread
import unittest

from import_logscope import import_report
from serve_summaries import create_server


class SummaryHttpTest(unittest.TestCase):
    def test_persisted_report_with_role_decisions(self):
        report = {"accepted": 2, "rejected": 1, "matched": 1,
                  "levels": {"info": 0, "warning": 0, "error": 1}}
        with tempfile.TemporaryDirectory() as path:
            database = Path(path) / "sentinel.sqlite"
            digest = import_report(database, json.dumps(report).encode())
            with create_server(database) as server:
                runner = Thread(target=server.serve_forever)
                runner.start()
                try:
                    def request(path, headers=None):
                        with closing(HTTPConnection("127.0.0.1", server.server_port, timeout=5)) as client:
                            client.request("GET", path, headers=headers or {})
                            response = client.getresponse()
                            self.assertEqual(response.getheader("Cache-Control"), "no-store")
                            return response.status, json.loads(response.read())

                    endpoint = "/summaries/" + digest
                    self.assertEqual(request(endpoint), (403, {"error": "FORBIDDEN"}))
                    self.assertEqual(request(endpoint, {"X-Demo-Role": "viewer"}),
                                     (403, {"error": "FORBIDDEN"}))
                    role = {"X-Demo-Role": "reviewer"}
                    self.assertEqual(request(endpoint, role), (200, report))
                    for unknown in ("0" * 64, "invalid", digest + "?unexpected=1"):
                        self.assertEqual(request("/summaries/" + unknown, role),
                                         (404, {"error": "NOT_FOUND"}))
                finally:
                    server.shutdown()
                    runner.join()


if __name__ == "__main__":
    unittest.main()
