import 'package:label_kit/report_api.dart' as current show format;
import 'package:label_kit/src/legacy.dart' as legacy show format;

void main() {
  print(current.format('Çağrı 😀'));
  print(legacy.format('Çağrı 😀'));
}
