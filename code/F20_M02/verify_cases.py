"""Sentetik Linux kabul kayıtlarını dağıtım sırasına göre sınıflandırır."""

import json
from pathlib import Path


def next_check(case):
    if case["build_exit"] != 0:
        return "toolchain" if not case["gtk_detected"] else "build_log"
    if not case["bundle_complete"]:
        return "bundle"
    if case["missing_libraries"]:
        return "runtime"
    if not case["window_smoke"]:
        return "window"
    return "tested_host_only"


def main():
    data = json.loads(Path(__file__).with_name("cases.json").read_text(encoding="utf-8"))
    if data["kind"] != "synthetic":
        raise ValueError("Yalnız sentetik kayıt kabul edilir.")
    for case in data["cases"]:
        actual = next_check(case)
        if actual != case["next"]:
            raise ValueError(f'{case["id"]}: {case["next"]} beklenirken {actual} döndü.')
        print(f'{case["id"]}: {actual}')
    print("LINUX_FIXTURE_OK")


if __name__ == "__main__":
    main()
