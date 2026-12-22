import 'dart:io';

import 'labels.dart';

void main() {
  const rows = [
    (entryId: 'a', label: 'Ölçüm'),
    (entryId: 'b', label: 'Not'),
    (entryId: 'a', label: 'Sonuç'),
  ];
  if (labelsFor('a', rows).join(',') != 'Ölçüm,Sonuç' ||
      labelsFor('b', rows).join(',') != 'Not' ||
      labelsFor('c', rows).isNotEmpty ||
      labelsFor('a', []).isNotEmpty) {
    print('Kanıt filtresi başarısız.');
    exitCode = 1;
    return;
  }
  print('Kanıt filtresi geçti.');
}
