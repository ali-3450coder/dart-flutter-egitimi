class Probe {
  final String name;
  final int expectedExit;
  final int actualExit;
  final String expectedOut;
  final String actualOut;
  final String expectedError;
  final String actualError;

  const Probe({
    required this.name,
    required this.expectedExit,
    required this.actualExit,
    required this.expectedOut,
    required this.actualOut,
    required this.expectedError,
    required this.actualError,
  });
}

List<String> failedProbes(List<Probe> probes) {
  // TODO: Her probun üç kanalını birlikte karşılaştır; başarısız adları sırayla dön.
  return [];
}
