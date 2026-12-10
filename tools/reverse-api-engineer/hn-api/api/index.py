import json
import os
import sys
from http.server import BaseHTTPRequestHandler
from urllib.parse import parse_qs, urlparse

sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
from api_client import get_top_stories  # noqa: E402


class handler(BaseHTTPRequestHandler):
    def do_GET(self):
        query = parse_qs(urlparse(self.path).query)
        try:
            page = max(1, int(query.get("page", ["1"])[0]))
            body, status = json.dumps(get_top_stories(page=page)), 200
        except Exception as exc:
            body, status = json.dumps({"error": str(exc)}), 502
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Cache-Control", "s-maxage=60")
        self.end_headers()
        self.wfile.write(body.encode())
