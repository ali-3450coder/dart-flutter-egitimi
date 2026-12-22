import json
from pathlib import Path
import subprocess


ROOT = Path(__file__).resolve().parent


def verify(report):
    assert report["windows"] and report["architecture"]
    assert set(report["path_tools"]) == {"flutter", "dart", "code", "cl", "cmake", "ninja"}
    assert all(value is None or isinstance(value, str) for value in report["path_tools"].values())
    assert report["vswhere"] in {"ok", "vswhere_missing"}
    assert isinstance(report["visual_studio"], list)
    if report["vswhere"] == "vswhere_missing":
        assert not report["visual_studio"]
    assert all(isinstance(item, str) for item in report["sdk_headers"])


run = subprocess.run(
    ["powershell.exe", "-NoProfile", "-File", str(ROOT / "inventory.ps1")],
    capture_output=True, encoding="utf-8", check=True, timeout=60,
)
live = json.loads(run.stdout)
verify(live)
print(json.dumps(live, ensure_ascii=False, indent=2))
print("WINDOWS_INVENTORY_OK")
