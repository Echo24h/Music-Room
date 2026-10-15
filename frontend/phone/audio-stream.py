"""The phone's sound, for the browser: noVNC carries the screen but no audio.

The app plays into PulseAudio's "music" null sink (entrypoint.sh); each GET
/stream.mp3 records that sink's monitor and sends it as an endless MP3, which
sound.js plays (its Sound button over the screen). One encoder per listener, stopped
when the listener leaves.
"""

import os
import signal
import subprocess
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

CAPTURE = (
    "parec -d music.monitor --raw --format=s16le --rate=44100 --channels=2"
    " | lame -r -s 44.1 -b 128 --quiet - -"
)


class Stream(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path.split("?")[0] != "/stream.mp3":
            self.send_error(404)
            return
        self.send_response(200)
        self.send_header("Content-Type", "audio/mpeg")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        # Its own process group, so parec and lame stop with the shell.
        encoder = subprocess.Popen(CAPTURE, shell=True, stdout=subprocess.PIPE, start_new_session=True)
        try:
            while chunk := encoder.stdout.read(4096):
                self.wfile.write(chunk)
        except (BrokenPipeError, ConnectionResetError):
            pass
        finally:
            os.killpg(encoder.pid, signal.SIGTERM)
            encoder.wait()

    def log_message(self, *args):
        pass


ThreadingHTTPServer(("", 6090), Stream).serve_forever()
