import json
from pathlib import Path
import subprocess


ROOT = Path(__file__).resolve().parent


def verify(report):
    assert report["vswhere"] in {"queried", "missing_standard_location"}
    for key in ("native_desktop", "msvc_x64_x86", "cmake"):
        paths = report[key]
        if report["vswhere"] == "queried":
            assert isinstance(paths, list) and all(isinstance(path, str) for path in paths)
        else:
            assert paths is None
    candidates = report["sdk_x64_candidates"]
    assert isinstance(candidates, list) and all(isinstance(item, str) for item in candidates)
    sdk_root = report["sdk_root"]
    assert sdk_root is None or isinstance(sdk_root, str)
    if sdk_root is None:
        assert not candidates


run = subprocess.run(
    ["powershell.exe", "-NoProfile", "-File", str(ROOT / "probe.ps1")],
    capture_output=True, encoding="utf-8", timeout=60, check=True,
)
verify(json.loads(run.stdout))
print(run.stdout.rstrip())
print("WINDOWS_COMPONENTS_OK")
