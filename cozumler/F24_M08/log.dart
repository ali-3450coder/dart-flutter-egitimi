String publicLog(int status, String? requestId, String detail) {
  return 'status=$status id=${requestId ?? 'invalid'}';
}
