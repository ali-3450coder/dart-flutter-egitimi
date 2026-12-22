String draftId({
  required String chain,
  required String target,
  required int amount,
}) {
  return '$chain|$target|$amount';
}

bool canApprove(String shown, String pending, bool approved) {
  return shown.isNotEmpty && shown == pending && approved;
}

void main() {
  final shown = draftId(chain: 'test-a', target: 'yerel-hedef', amount: 2);
  var pending = draftId(chain: 'test-a', target: 'yerel-hedef', amount: 2);
  print('Aynı taslak: ${canApprove(shown, pending, true)}');

  pending = draftId(chain: 'test-a', target: 'yerel-hedef', amount: 3);
  print('Miktar değişince: ${canApprove(shown, pending, true)}');

  pending = draftId(chain: 'test-a', target: 'başka-hedef', amount: 2);
  print('Hedef değişince: ${canApprove(shown, pending, true)}');
}
