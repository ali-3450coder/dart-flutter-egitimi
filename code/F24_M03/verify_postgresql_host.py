import argparse
import io
import os
from pathlib import Path
import subprocess
import sys
import tarfile
from tempfile import TemporaryDirectory


SQL_FILES = ("001_accounts.sql", "verify_postgresql.sql")


def run_linux(args):
    env = {key: val for key, val in os.environ.items() if not key.startswith("PG")}
    env["LC_ALL"] = "C.UTF-8"
    if args.bin_dir:
        bin_dir = Path(args.bin_dir)
    elif args.package_root:
        # Paketi sistem geneline kurmadan bir dizine açtıysan kökünü ver.
        root = Path(args.package_root)
        bin_dir = root / "usr/lib/postgresql/16/bin"
        env["LD_LIBRARY_PATH"] = str(root / "usr/lib/x86_64-linux-gnu")
    else:
        # Sistem kurulumunda pg_config ikili dizinini bildirir.
        try:
            found = subprocess.run(["pg_config", "--bindir"], capture_output=True, text=True, check=True)
        except (OSError, subprocess.CalledProcessError):
            raise SystemExit("PostgreSQL bulunamadı: --bin-dir veya --package-root ver.")
        bin_dir = Path(found.stdout.strip())

    def run(name, *arguments, check=True):
        return subprocess.run(
            [str(bin_dir / name), *map(str, arguments)],
            env=env,
            check=check,
            capture_output=True,
            text=True,
            encoding="utf-8",
            timeout=45,
        )

    with TemporaryDirectory(prefix="f24-pg-") as temp:
        work = Path(temp)
        with tarfile.open(fileobj=sys.stdin.buffer, mode="r|") as files:
            for member in files:
                if member.isfile() and member.name in SQL_FILES:
                    data = files.extractfile(member)
                    (work / member.name).write_bytes(data.read())
        data = work / "data"
        run(
            "initdb", "-D", data, "-U", "training", "--encoding=UTF8",
            "--locale=C", "--auth-local=trust", "--auth-host=reject",
        )
        try:
            run(
                "pg_ctl", "-D", data, "-l", work / "server.log", "-w", "-t", "20",
                "-o", f"-c listen_addresses='' -c unix_socket_directories={work}",
                "start",
            )
            result = run(
                "psql", "-X", "-h", work, "-U", "training", "-d", "postgres",
                "-f", work / "verify_postgresql.sql",
            )
            expected = "PostgreSQL denetimi geçti."
            if expected not in result.stdout.splitlines():
                raise RuntimeError("PostgreSQL başarı satırı eksik.")
            print(expected)
        finally:
            if (data / "postmaster.pid").exists():
                run("pg_ctl", "-D", data, "-m", "fast", "-w", "-t", "20", "stop")


def run_windows(args):
    here = Path(__file__).resolve().parent
    archive = io.BytesIO()
    with tarfile.open(fileobj=archive, mode="w") as files:
        for name in SQL_FILES:
            files.add(here / name, arcname=name)
    result = subprocess.run(
        [
            "wsl.exe", "-d", args.distro, "--exec", "python3", "-c",
            Path(__file__).read_text(encoding="utf-8"), "--linux",
            *(["--package-root", args.package_root] if args.package_root else []),
            *(["--bin-dir", args.bin_dir] if args.bin_dir else []),
        ],
        input=archive.getvalue(),
        capture_output=True,
        timeout=150,
    )
    sys.stdout.write(result.stdout.decode("utf-8", errors="replace"))
    if result.returncode:
        sys.stderr.write(result.stderr.decode("utf-8", errors="replace"))
        raise SystemExit(result.returncode)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--linux", action="store_true", help=argparse.SUPPRESS)
    parser.add_argument("--distro", default="Ubuntu")
    parser.add_argument("--package-root", help="Sistem dışına açılmış PostgreSQL paket kökü")
    parser.add_argument("--bin-dir", help="Kurulu PostgreSQL initdb, pg_ctl ve psql dizini")
    args = parser.parse_args()
    try:
        if args.linux:
            run_linux(args)
        else:
            run_windows(args)
    except subprocess.CalledProcessError as error:
        print(error, file=sys.stderr)
        if error.stderr:
            print(error.stderr, file=sys.stderr)
        raise SystemExit(1) from error


if __name__ == "__main__":
    main()
