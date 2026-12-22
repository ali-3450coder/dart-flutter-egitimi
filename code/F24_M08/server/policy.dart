String? readRequestId(String? value) {
  if (value == null || !RegExp(r'^[a-z0-9-]{1,24}$').hasMatch(value)) {
    return null;
  }
  return value;
}
