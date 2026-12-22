import argparse
from pathlib import Path
import subprocess
import sys


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("check", choices=["verify.py", "namespace_check.py"])
    parser.add_argument("--distro", default="Ubuntu")
    args = parser.parse_args()
    result = subprocess.run(
        ["wsl.exe", "-d", args.distro, "--exec", "python3", "-B", args.check],
        cwd=Path(__file__).resolve().parent,
        capture_output=True,
        timeout=15,
    )
    for data, stream in ((result.stdout, sys.stdout), (result.stderr, sys.stderr)):
        encoding = "utf-16-le" if b"\0" in data else "utf-8"
        stream.write(data.decode(encoding, errors="replace"))
    raise SystemExit(result.returncode)


if __name__ == "__main__":
    main()
