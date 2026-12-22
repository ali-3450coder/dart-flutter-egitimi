class Lease {
  final DateTime deadline;
  final DateTime Function() now;
  Lease(this.deadline, {required this.now});

  bool get valid => now().isBefore(deadline);
}
