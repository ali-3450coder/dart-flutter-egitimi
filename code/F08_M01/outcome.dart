int outcomeExit({
  required int accepted,
  required int rejected,
  required bool fatal,
}) {
  if (accepted < 0 || rejected < 0) {
    throw ArgumentError('sayaç negatif olamaz');
  }
  if (fatal) return 3;
  if (rejected > 0) return 1;
  return 0;
}
