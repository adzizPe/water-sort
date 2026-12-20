"""Serve only the generated web build on this computer."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.request import urlopen
import sys
import webbrowser

root = Path(__file__).resolve().parent.parent / "build" / "web"
url = "http://127.0.0.1:8765/"
launch = "--open" in sys.argv
if not (root / "main.dart.js").is_file():
    raise SystemExit("Jalankan flutter build web terlebih dahulu.")


class LocalPreview(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def list_directory(self, path):
        self.send_error(404)


try:
    server = ThreadingHTTPServer(("127.0.0.1", 8765), partial(LocalPreview, directory=str(root)))
except OSError:
    with urlopen(url, timeout=2) as reply:
        if b"waterSortAudio" not in reply.read(16384):
            raise SystemExit("Port 8765 sedang dipakai aplikasi lain.")
    if launch:
        webbrowser.open(url)
    sys.exit(0)

with server:
    print("Water Sort tersedia di", url, flush=True)
    if launch:
        webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
