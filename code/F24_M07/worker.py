import os
from pathlib import Path
import signal
import socket


def stop(_signal, _frame):
    raise SystemExit(0)


def main():
    secret = Path(os.environ["APP_SECRET_FILE"]).read_bytes()
    if not secret:
        raise ValueError("Yerel test dosyası boş.")
    signal.signal(signal.SIGTERM, stop)
    with socket.socket() as server:
        server.bind(("127.0.0.1", 0))
        server.listen()
        print(f"READY {server.getsockname()[1]}", flush=True)
        while True:
            connection, _ = server.accept()
            with connection:
                connection.sendall(b"ready")


if __name__ == "__main__":
    main()
