import 'model.dart';

final class ExternalEngine extends Engine {}

class ExternalLabel implements Label {
  @override
  String text() => 'dış etiket';
}

class TextPrinter implements Printer {
  @override
  String printText() => 'yazdır';
}

void main() {
  print(ExternalEngine().run());
  print(LocalEngine().run());
  print(LocalLabel().text());
  print(LocalFixed().text());
  print(ExternalLabel().text());
  print(TextPrinter().printText());
  print(describe(Success()));
  print(describe(Failure()));
}
