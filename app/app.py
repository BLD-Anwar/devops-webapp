
#!/usr/bin/env python3
"""Small web app. All settings come from environment variables."""

import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HOST = os.environ.get("APP_HOST", "127.0.0.1")
PORT = int(os.environ.get("APP_PORT", "8000"))
NAME = os.environ.get("APP_NAME", "DevOps Web App")


class Handler(BaseHTTPRequestHandler):

    def do_GET(self):

        # Health monitoring endpoint
        if self.path == "/health":
            self.reply(
                200,
                "application/json",
                json.dumps({"status": "ok"})
            )

        # Homepage with welcome message
        elif self.path == "/":
            self.reply(
                200,
                "text/html",
                f"""
                <h1>{NAME}</h1>
                <h2>Welcome to our DevOps Project!</h2>
                <p>App is running successfully.</p>

                <hr>

                <h3>About Our Project</h3>
                <p>This project demonstrates DevOps deployment,
                monitoring and automation.</p>

                <h3>Contact Information</h3>
                <p>Email: admin@devops.local</p>
                """
                )

        # Page not found
        else:
            self.reply(404, "text/plain", "Not found")

    def reply(self, code, ctype, body):
        data = body.encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)


if __name__ == "__main__":
    ThreadingHTTPServer((HOST, PORT), Handler).serve_forever()
