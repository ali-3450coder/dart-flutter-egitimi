BigInt readUnits(String text) {
  if (text.length > 40 || !RegExp(r'^[0-9]+$').hasMatch(text)) {
    throw const FormatException('Ondalık miktar geçersiz.');
  }
  return BigInt.parse(text);
}
