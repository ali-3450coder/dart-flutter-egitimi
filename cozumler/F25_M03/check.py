from pattern import like_pattern

if [like_pattern(value) for value in ("Türkçe", "%_", "!", "")] != [
    "%Türkçe%", "%!%!_%", "%!!%", "%%",
]:
    print("Arama deseni başarısız.")
    raise SystemExit(1)
print("Arama deseni doğrulandı.")
