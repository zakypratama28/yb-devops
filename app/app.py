import json, os, sys, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ENV = os.environ.get('APP_ENV', '')
if not ENV:
    sys.exit('FATAL: APP_ENV kosong')   # config salah = gagal cepat dan jelas
VERSION = os.environ.get('APP_VERSION', 'dev')
COMMIT = os.environ.get('GIT_SHA', 'unknown')
START = time.time()
ROUTES = {
    '/health': lambda: {'status': 'OK', 'uptime_s': round(time.time() - START)},
    '/version': lambda: {'version': VERSION, 'commit': COMMIT},
    '/environment': lambda: {'environment': ENV},
}

class H(BaseHTTPRequestHandler):
    def do_GET(self):
        fn = ROUTES.get(self.path.split('?')[0])
        code, body = (200, fn()) if fn else (404, {'error': 'not found'})
        data = json.dumps(body).encode()
        self.send_response(code)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(data)))
        self.end_headers()
        self.wfile.write(data)
    def log_message(self, fmt, *a):
        print(json.dumps({'ts': time.strftime('%Y-%m-%dT%H:%M:%S%z'), 'env': ENV, 'msg': fmt % a}), flush=True)

ThreadingHTTPServer(('0.0.0.0', 8080), H).serve_forever()
