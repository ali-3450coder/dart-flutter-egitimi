"""Serve an already imported LogScope summary over local HTTP."""
from contextlib import closing
from http.server import BaseHTTPRequestHandler, HTTPServer
import json
from pathlib import Path
import re
import sqlite3
import sys

from import_logscope import FIELDS, LEVELS


class SummaryHandler(BaseHTTPRequestHandler):
    timeout = 5

    def log_message(self, *_):
        pass

    def reply(self, status, body):
        data = json.dumps(body, separators=(",", ":")).encode("ascii")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.headers.get_all("X-Demo-Role") != ["reviewer"]:
            self.reply(403, {"error": "FORBIDDEN"})
            return
        match = re.fullmatch(r"/summaries/([0-9a-f]{64})", self.path)
        if not match:
            self.reply(404, {"error": "NOT_FOUND"})
            return
        try:
            with closing(sqlite3.connect(self.server.database_uri, uri=True)) as db:
                row = db.execute("""
                    SELECT accepted, rejected, matched, info, warning, error
                    FROM logscope_summary WHERE digest = ?
                """, (match[1],)).fetchone()
        except sqlite3.Error:
            self.reply(503, {"error": "STORAGE_UNAVAILABLE"})
            return
        if row is None:
            self.reply(404, {"error": "NOT_FOUND"})
            return
        body = dict(zip(FIELDS, row[:3]))
        body["levels"] = dict(zip(LEVELS, row[3:]))
        self.reply(200, body)


def create_server(database, port=0):
    server = HTTPServer(("127.0.0.1", port), SummaryHandler)
    server.database_uri = Path(database).resolve().as_uri() + "?mode=ro"
    return server


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Usage: python serve_summaries.py DATABASE")
    with create_server(sys.argv[1]) as http:
        print(f"http://127.0.0.1:{http.server_port}", flush=True)
        http.serve_forever()
