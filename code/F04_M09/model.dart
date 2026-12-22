part 'local_models.dart';

base class Engine {
  String run() => 'motor';
}

interface class Label {
  String text() => 'etiket';
}

final class FixedLabel {
  String text() => 'sabit';
}

abstract interface class Printer {
  String printText();
}

sealed class Outcome {}

final class Success extends Outcome {}

final class Failure extends Outcome {}

String describe(Outcome outcome) => switch (outcome) {
  Success() => 'başarılı',
  Failure() => 'başarısız',
};
