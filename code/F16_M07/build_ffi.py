"""Yerel Android NDK ile x86_64 uygulama kütüphanesini derle."""
import os
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parents[2]
project = Path(sys.argv[1]).resolve() if len(sys.argv) == 2 else Path(__file__).parent / "bridge_lab"
if not project.resolve().is_relative_to(root):
    raise SystemExit("Proje, eğitim deposunun içinde olmalı")
source = project / "native/bridge_math.c"
if not source.is_file() or not (project / "android/app").is_dir():
    raise SystemExit("C kaynağı ve Android app dizini gerekli")
sdk_env = os.environ.get("F16M07_ANDROID_SDK") or os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
if not sdk_env:
    raise SystemExit("Android SDK konumunu ANDROID_HOME (veya F16M07_ANDROID_SDK) ile belirt.")
sdk = Path(sdk_env)
clang = sdk / "ndk/28.2.13676358/toolchains/llvm/prebuilt/windows-x86_64/bin/clang.exe"
if not clang.is_file():
    raise SystemExit("Android NDK 28.2.13676358 clang bulunamadı")

out = project / "android/app/src/main/jniLibs/x86_64/libbridge_math.so"
out.parent.mkdir(parents=True, exist_ok=True)
subprocess.run(
    [
        str(clang), "--target=x86_64-linux-android24", "-shared", "-fPIC",
        "-O2", "-Wall", "-Wextra", "-Werror",
        str(source), "-o", str(out),
    ],
    check=True,
)
print("ANDROID_FFI_BUILT", out.name)
