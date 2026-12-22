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
  final failed = <String>[];
  for (final probe in probes) {
    if (probe.actualExit != probe.expectedExit ||
        probe.actualOut != probe.expectedOut ||
        probe.actualError != probe.expectedError) {
      failed.add(probe.name);
    }
  }
  return failed;
}
