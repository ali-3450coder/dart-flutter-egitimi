bool canApprove(String shown, String pending, bool approved) {
  return shown.isNotEmpty && shown == pending && approved;
}

void main() {
  print('Aynı taslak: ${canApprove('yerel-1', 'yerel-1', true)}');
  print('Değişen taslak: ${canApprove('yerel-1', 'yerel-2', true)}');
}
