import 'package:label_kit/label_kit.dart' as kit show label, localMark;
import 'package:label_kit/src/other.dart' hide label;
import 'package:label_kit/src/other.dart' as other show label;
import 'package:label_kit/import_only.dart' show preview;

void main() {
  print(kit.label('Merhaba'));
  print(kit.localMark());
  print(other.label('Öğrenci'));
  print(extra());
  print(preview());
}
