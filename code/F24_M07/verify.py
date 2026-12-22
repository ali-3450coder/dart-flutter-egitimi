import os
from pathlib import Path
import socket
import subprocess
import sys
from tempfile import TemporaryDirectory


def main():
    with TemporaryDirectory(prefix="f24-process-") as temp:
        path = Path(temp, "fixture")
        path.write_bytes(b"synthetic-test-value")
        path.chmod(0o600)
        env = {**os.environ, "APP_SECRET_FILE": str(path)}
        process = subprocess.Popen(
            [sys.executable, "-B", str(Path(__file__).with_name("worker.py"))],
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )
        try:
            ready = process.stdout.readline().split()
            if len(ready) != 2 or ready[0] != b"READY":
                raise RuntimeError("Sunucu hazır olamadı.")
            with socket.create_connection(("127.0.0.1", int(ready[1])), timeout=3) as connection:
                with connection.makefile("rb") as response:
                    if response.read() != b"ready":
                        raise RuntimeError("Yerel cevap uyuşmadı.")
        finally:
            if process.poll() is None:
                process.terminate()
            try:
                remaining, errors = process.communicate(timeout=3)
            except subprocess.TimeoutExpired:
                process.kill()
                process.communicate()
                raise
        if process.returncode != 0 or remaining or errors:
            raise RuntimeError("Normal kapanış sağlanamadı.")
    print("Linux döngü bağlantısı ve SIGTERM kapanışı doğrulandı.")


if __name__ == "__main__":
    main()
