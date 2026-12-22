bool canPublish({required int previousCode, required int candidateCode}) {
  return candidateCode >= previousCode;
}

void main() {
  print('17 → 18: ${canPublish(previousCode: 17, candidateCode: 18)}');
  print('18 → 18: ${canPublish(previousCode: 18, candidateCode: 18)}');
}
