import os
import subprocess
import sys


parent = os.readlink("/proc/self/ns/user")
code = "import os; print(os.readlink('/proc/self/ns/user'))"
child = subprocess.run(
    ["unshare", "--user", "--map-root-user", sys.executable, "-c", code],
    check=True,
    capture_output=True,
    text=True,
    timeout=5,
).stdout.strip()
if not child.startswith("user:[") or child == parent:
    raise RuntimeError("Kullanıcı ad alanı değişmedi.")
print("Ayrı Linux kullanıcı ad alanı doğrulandı.")
