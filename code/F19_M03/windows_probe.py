"""Windows hedefini ve Visual Studio tanı satırını ayrı alanlarda raporlar."""
import json
import os
from pathlib import Path
import re
import shutil
import subprocess


ROOT = Path(__file__).resolve().parents[2]
FLUTTER = shutil.which("flutter")
ENV = dict(os.environ, CI="true", FLUTTER_SUPPRESS_ANALYTICS="true",
           DART_SUPPRESS_ANALYTICS="true")


def run(*args):
    result = subprocess.run([FLUTTER, *args], cwd=ROOT, env=ENV,
                            capture_output=True, encoding="utf-8",
                            errors="replace", timeout=150)
    return result.returncode, result.stdout + result.stderr


def collect():
    if FLUTTER is None:
        raise RuntimeError("Flutter komut yolu bulunamadı")
    doctor_exit, doctor_text = run("doctor", "-v")
    devices_exit, devices_text = run("devices", "--machine")
    if devices_exit != 0:
        raise RuntimeError(f"flutter devices exit={devices_exit}: {devices_text}")
    devices = json.loads(devices_text[devices_text.index("["):])
    windows = [dict(id=device["id"], target=device["targetPlatform"])
               for device in devices if device.get("targetPlatform", "").startswith("windows-")]
    lines = [line.strip() for line in doctor_text.splitlines()
             if re.search(r"Visual Studio - develop Windows apps|Visual Studio not installed", line)]
    if not lines:
        raise RuntimeError(f"Visual Studio tanı satırı yok, exit={doctor_exit}: {doctor_text}")
    return dict(doctor_exit=doctor_exit, visual_studio_diagnostic=lines,
                devices_exit=devices_exit, windows_devices=windows)


if __name__ == "__main__":
    print(json.dumps(collect(), ensure_ascii=True, indent=2))
