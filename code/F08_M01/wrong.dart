// Bilerek hatalı: başarılı kayıt, reddedilen kaydı gizliyor.
int wrongExit(int accepted, int rejected) {
  if (accepted > 0) return 0;
  if (rejected > 0) return 1;
  return 0;
}
