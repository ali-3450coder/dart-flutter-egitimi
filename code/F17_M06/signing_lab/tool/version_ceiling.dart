/// Google Play'in kabul ettiği versionCode aralığı: 1..2100000000 (dahil).
/// `canPublish` yalnız artışı kontrol eder; bu mutlak sınırı değerlendirmez.
/// Uygulama koduna değil sürüm otomasyonuna ait bir kural olduğu için `tool/` altındadır.
bool isValidVersionCode(int code) {
  return code >= 1 && code <= 2100000000;
}
