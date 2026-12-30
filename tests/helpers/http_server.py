import http.server
import sys
import time


class Handler(http.server.BaseHTTPRequestHandler):
    def _send(self, code, body=b"ok", headers=None):
        self.send_response(code)
        for k, v in (headers or {}).items():
            self.send_header(k, v)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def _route(self):
        path = self.path.split("?")[0]
        if path == "/ok":
            self._send(200)
        elif path == "/get-only":
            self._send(405 if self.command == "HEAD" else 200)
        elif path == "/missing":
            self._send(404, b"nope")
        elif path == "/teapot":
            self._send(418, b"teapot")
        elif path == "/redirect":
            self._send(302, b"", {"Location": "/ok"})
        elif path == "/slow":
            time.sleep(30)
            self._send(200, b"slow")
        else:
            self._send(404, b"unknown path")

    do_GET = _route
    do_HEAD = _route

    def log_message(self, *args):
        pass


def main():
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    print("PORT %d" % server.server_address[1], flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
