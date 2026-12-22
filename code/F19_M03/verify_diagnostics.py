import json

from windows_probe import collect


def verify(report):
    assert type(report["doctor_exit"]) is int
    assert report["devices_exit"] == 0
    assert any("Visual Studio - develop Windows apps" in line
               for line in report["visual_studio_diagnostic"])
    assert isinstance(report["windows_devices"], list)
    for device in report["windows_devices"]:
        assert device["id"] and device["target"].startswith("windows-")


live = collect()
verify(live)
print(json.dumps(live, indent=2))
print("WINDOWS_DIAGNOSTICS_OK")
