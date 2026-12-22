from config import public_config

source = {"APP_ENV": "test", "APP_SECRET_FILE": "/sentetik/path", "EXTRA": "test"}
if public_config(source) != {"APP_ENV": "test"} or public_config({}) != {"APP_ENV": "local"}:
    print("Çıktı sözleşmesi başarısız.")
    raise SystemExit(1)
if source != {"APP_ENV": "test", "APP_SECRET_FILE": "/sentetik/path", "EXTRA": "test"}:
    print("Çıktı sözleşmesi başarısız.")
    raise SystemExit(1)
print("Çıktı sözleşmesi geçti.")
