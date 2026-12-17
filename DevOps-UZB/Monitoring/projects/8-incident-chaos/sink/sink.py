"""webhook-sink: Alertmanager webhook larini qabul qiladi (lab uchun «soxta Telegram/Slack»).

POST /<yoʻl>  — tanani /data/received.jsonl ga yozadi.   GET /received — hamma yozuvlar (har satr bitta JSON).
"""
import json
import os
import time
from http.server import BaseHTTPRequestHandler, HTTPServer

LOG = "/data/received.jsonl"
os.makedirs("/data", exist_ok=True)


class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        raw = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        try:
            body = json.loads(raw)
        except ValueError:
            body = {"raw": raw.decode(errors="replace")}
        names = sorted({a.get("labels", {}).get("alertname", "?") for a in body.get("alerts", [])})
        rec = {"time": int(time.time()), "path": self.path, "status": body.get("status"), "alerts": names}
        with open(LOG, "a", encoding="utf-8") as f:
            f.write(json.dumps(rec) + "\n")
        print(f"POST {self.path} {rec['status']} {names}", flush=True)
        self.send_response(200)
        self.end_headers()

    def do_GET(self):
        data = open(LOG, "rb").read() if os.path.exists(LOG) else b""
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        pass


HTTPServer(("0.0.0.0", 5001), Handler).serve_forever()
