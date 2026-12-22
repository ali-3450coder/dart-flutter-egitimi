"""Inspect existing SDK metadata without invoking Flutter's cache-mutating wrapper."""
import json
from pathlib import Path
import shutil
import subprocess

root = Path(__file__).resolve().parents[1]
dart_wrapper = shutil.which("dart")
flutter_wrapper = shutil.which("flutter")
flutter_root = Path(flutter_wrapper).parent.parent if flutter_wrapper else None
dart = flutter_root / "bin/cache/dart-sdk/bin/dart.exe" if flutter_root else None
result = {"dart_wrapper": dart_wrapper, "flutter_wrapper": flutter_wrapper,
          "flutter_live_verified": False, "platforms_live_verified": [],
          "note": "Metadata and direct Dart only; no install, doctor or global config change."}
if dart and dart.is_file():
    process = subprocess.run([str(dart), "--version"], capture_output=True, text=True,
                             encoding="utf-8", errors="replace", timeout=15)
    result.update(dart_executable=str(dart), dart_exit=process.returncode,
                  dart_version=(process.stdout + process.stderr).strip())
if flutter_root:
    metadata = flutter_root / "bin/cache/flutter.version.json"
    if metadata.is_file():
        result["flutter_cache_metadata"] = json.loads(metadata.read_text(encoding="utf-8"))
print(json.dumps(result, ensure_ascii=False, indent=2))
