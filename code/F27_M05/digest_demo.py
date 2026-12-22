import hashlib
from pathlib import Path


def digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def main():
    root = Path(__file__).resolve().parent
    for name in ("main.dart", "check.dart"):
        data = (root / name).read_bytes()
        print(f"{name}: {len(data)} bayt, sha256={digest(data)}")


if __name__ == "__main__":
    main()
