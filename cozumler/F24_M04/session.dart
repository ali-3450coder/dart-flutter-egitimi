bool activeAt(DateTime now, DateTime issuedAt, DateTime expiresAt) {
  return !now.isBefore(issuedAt) && now.isBefore(expiresAt);
}
