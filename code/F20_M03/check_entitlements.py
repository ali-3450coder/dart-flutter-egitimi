"""Yalnız sentetik plist dosyalarını yerel laboratuvar sözleşmesiyle karşılaştırır."""

from pathlib import Path
import plistlib


LAB_DIR = Path(__file__).resolve().parent
SANDBOX = "com.apple.security.app-sandbox"
CLIENT = "com.apple.security.network.client"
DEBUG_KEYS = {"com.apple.security.cs.allow-jit", "com.apple.security.network.server"}


def evaluate(filename, configuration):
    with (LAB_DIR / filename).open("rb") as source:
        settings = plistlib.load(source)
    expected = {SANDBOX, CLIENT}
    if configuration == "DebugProfile":
        expected |= DEBUG_KEYS
    missing = sorted(key for key in expected if settings.get(key) is not True)
    unexpected = sorted(settings.keys() - expected)
    if missing or unexpected:
        return f"eksik={missing}, fazla={unexpected}"
    return "sözleşme uygun"


def main():
    cases = (
        ("DebugProfile.entitlements", "DebugProfile", "sözleşme uygun"),
        ("Release.entitlements", "Release", "sözleşme uygun"),
        (
            "ReleaseMissingClient.entitlements",
            "Release",
            f"eksik=['{CLIENT}'], fazla=[]",
        ),
        (
            "ReleaseDebugLeak.entitlements",
            "Release",
            f"eksik=[], fazla={sorted(DEBUG_KEYS)}",
        ),
    )
    for filename, configuration, expected in cases:
        actual = evaluate(filename, configuration)
        if actual != expected:
            raise ValueError(f"{filename}: {expected} beklenirken {actual} döndü.")
        print(f"{filename}: {actual}")
    print("MACOS_ENTITLEMENTS_FIXTURE_OK")


if __name__ == "__main__":
    main()
