"""APK ve AAB için tek kullanımlık yerel anahtar üretir ve imzaları doğrular."""
import hashlib
import os
from pathlib import Path
import re
import secrets
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

import shutil

base = Path(__file__).resolve().parent
app = base / "signing_lab"

build_name = "1.7.1"
build_number = "18"


def command(argv, env, *, binary=False, timeout=840):
    result = subprocess.run(argv, cwd=app, env=env, capture_output=True, timeout=timeout)
    if result.returncode != 0:
        print(result.stdout.decode("utf-8", errors="replace"), end="")
        print(result.stderr.decode("utf-8", errors="replace"), end="", file=sys.stderr)
        raise SystemExit(result.returncode)
    return result.stdout if binary else result.stdout.decode("utf-8", errors="replace")


def run():
    java_home = os.environ.get("F17M06_JAVA_HOME") or os.environ.get("JAVA_HOME")
    sdk_root = os.environ.get("ANDROID_SDK_ROOT") or os.environ.get("ANDROID_HOME")
    if not java_home or not sdk_root:
        raise SystemExit("JAVA_HOME ve ANDROID_HOME (veya ANDROID_SDK_ROOT) ortam değişkenlerini ayarla.")
    jbr = Path(java_home)
    sdk = Path(sdk_root)
    tools_env = os.environ.get("F17M06_BUILD_TOOLS")
    tools = Path(tools_env) if tools_env else max(sdk.glob("build-tools/*"), default=None)
    if tools is None:
        raise SystemExit("Android SDK build-tools bulunamadı.")
    keytool = jbr / "bin/keytool.exe"
    jarsigner = jbr / "bin/jarsigner.exe"
    flutter = (os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter')
    env = dict(os.environ, CI="true", FLUTTER_SUPPRESS_ANALYTICS="true",
               DART_SUPPRESS_ANALYTICS="true", JAVA_HOME=str(jbr))
    # Sır yalnız alt süreç ortamında kalır. Anahtar deposu otomatik temizlenir.
    with TemporaryDirectory(prefix="f17m06-lab-") as temporary:
        store = Path(temporary) / "lab-release.p12"
        env["F17M06_LAB_STORE"] = str(store)
        env["F17M06_LAB_PASSWORD"] = secrets.token_hex(24)
        locale = ["-J-Duser.language=en", "-J-Duser.country=US"]
        store_args = ["-keystore", str(store), "-storetype", "PKCS12",
                      "-storepass:env", "F17M06_LAB_PASSWORD", "-alias", "lab-release"]
        command([keytool, *locale, "-genkeypair", *store_args, "-keyalg", "RSA",
                 "-keysize", "2048", "-validity", "365",
                 "-dname", "CN=F17 M06 Local Lab"], env)
        certificate = command([keytool, *locale, "-exportcert", *store_args], env, binary=True)
        fingerprint = hashlib.sha256(certificate).hexdigest()

        flags = ["--release", "--no-pub", "--target-platform=android-x64",
                 f"--build-name={build_name}", f"--build-number={build_number}"]
        print(command([flutter, "build", "apk", *flags], env), end="")
        print(command([flutter, "build", "appbundle", *flags], env), end="")
        apk = app / "build/app/outputs/flutter-apk/app-release.apk"
        aab = app / "build/app/outputs/bundle/release/app-release.aab"
        apk_check = command([tools / "apksigner.bat", "verify", "--verbose", "--print-certs", apk], env)
        apk_digests = re.findall(r"certificate SHA-256 digest: ([0-9a-f]{64})", apk_check)
        assert apk_digests == [fingerprint], apk_check
        assert "Verified using v2 scheme (APK Signature Scheme v2): true" in apk_check, apk_check

        bundle_check = command([jarsigner, *locale, "-verify", aab], env)
        assert "jar verified." in bundle_check and "unsigned entries" not in bundle_check, bundle_check
        print("AAB JAR imza kontrolü: JarFile kapsamı")
        stream_entries = []
        for line in bundle_check.splitlines():
            if line.startswith("- Entry ") and "signed in JarFile but is not signed in JarInputStream" in line:
                stream_entries.append(line)
            elif line.strip():
                print(line)
        if stream_entries:
            print(f"JarFile'da imzalı, JarInputStream'de imzalı görünmeyen giriş sayısı: {len(stream_entries)}")
            print(stream_entries[0])
        signer_output = command([keytool, *locale, "-printcert", "-jarfile", aab], env)
        bundle_digests = [value.replace(":", "").lower() for value in re.findall(
            r"SHA256:\s*([0-9A-F:]{95})", signer_output,
        )]
        assert bundle_digests == [fingerprint], signer_output

        badging = command([tools / "aapt2.exe", "dump", "badging", apk], env)
        package_line = next(line for line in badging.splitlines() if line.startswith("package:"))
        assert "name='com.example.signing_lab'" in package_line, package_line
        assert f"versionCode='{build_number}'" in package_line, package_line
        assert f"versionName='{build_name}'" in package_line, package_line
        assert "application-debuggable" not in badging, badging

        with ZipFile(aab) as archive:
            entries = set(archive.namelist())
        bundle_entries = ["BundleConfig.pb", "base/manifest/AndroidManifest.xml",
                          "base/lib/x86_64/libapp.so"]
        assert set(bundle_entries) <= entries, sorted(entries)
        print(package_line)
        print(f"APK/AAB certificate SHA-256: {fingerprint}")
    print("LOCAL_RELEASE_SIGNING_OK")


if __name__ == "__main__":
    if sys.argv[1:]:
        raise SystemExit("Kullanım: sign_release.py")
    run()
