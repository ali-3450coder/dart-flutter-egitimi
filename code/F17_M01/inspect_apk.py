"""Paketlenmiş Android manifestini aapt2 ile okuyup beklenen alanlarla karşılaştırır."""
import json
import os
from pathlib import Path
import re
import subprocess

module = Path(__file__).parent
apk = module / "gradle_lab/build/app/outputs/flutter-apk/app-debug.apk"
sdk_env = os.environ.get("F17M01_ANDROID_SDK") or os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
if not sdk_env:
    raise SystemExit("Android SDK konumunu ANDROID_HOME (veya F17M01_ANDROID_SDK) ile belirt.")
sdk = Path(sdk_env)
aapt2 = next(iter(sorted(sdk.glob("build-tools/*/aapt2*"), reverse=True)), None)
if aapt2 is None:
    raise SystemExit("Android SDK build-tools içinde aapt2 bulunamadı.")


def fields(output):
    result = {}
    for label, key in (
        ("name", "applicationId"),
        ("versionCode", "versionCode"),
        ("versionName", "versionName"),
        ("compileSdkVersion", "compileSdk"),
    ):
        package_line = next(line for line in output.splitlines() if line.startswith("package:"))
        result[key] = re.search(rf"\b{label}='([^']+)'", package_line)[1]
    for label, key in (("minSdkVersion", "minSdk"), ("targetSdkVersion", "targetSdk")):
        result[key] = re.search(rf"(?m)^{label}:'(\d+)'", output)[1]
    result["debuggable"] = "application-debuggable" in output
    result["launchableActivity"] = re.search(r"(?m)^launchable-activity: name='([^']+)'", output)[1]
    result["nativeAbis"] = re.findall(r"'([^']+)'", re.search(r"(?m)^native-code:.*$", output)[0])
    return result


completed = subprocess.run(
    [str(aapt2), "dump", "badging", str(apk)],
    check=True,
    capture_output=True,
    text=True,
    encoding="utf-8",
    errors="replace",
    timeout=30,
)
actual = fields(completed.stdout)
assert actual == {
    "applicationId": "com.example.gradle_lab_app",
    "versionCode": "1",
    "versionName": "0.1.0",
    "compileSdk": "36",
    "minSdk": "24",
    "targetSdk": "36",
    "debuggable": True,
    "launchableActivity": "com.example.gradle_lab.MainActivity",
    "nativeAbis": ["x86_64"],
}
print("APK_METADATA_OK", json.dumps(actual, ensure_ascii=False))
