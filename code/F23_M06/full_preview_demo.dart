String fullPreview({
  required String expectedChain,
  required String chain,
  required String target,
  required int amount,
  required BigInt fee,
  required int expectedNonce,
  required int nonce,
}) {
  if (chain != expectedChain ||
      target.trim().isEmpty ||
      amount <= 0 ||
      fee.isNegative ||
      nonce != expectedNonce) {
    throw ArgumentError('Genişletilmiş önizleme geçersiz.');
  }
  return '$chain | $target | $amount birim | ücret $fee | nonce $nonce';
}

void main() {
  print(
    fullPreview(
      expectedChain: 'test-a',
      chain: 'test-a',
      target: 'yerel-hedef',
      amount: 2,
      fee: BigInt.parse('100000'),
      expectedNonce: 5,
      nonce: 5,
    ),
  );
}
