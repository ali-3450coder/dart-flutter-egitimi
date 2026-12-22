import 'dart:convert';
import 'dart:io';

import 'lab.dart';
import 'save.dart';

void main() {
  final root = newLab();
  try {
    final file = File('${root.path}${Platform.pathSeparator}policy.bin');
    for (final fault in [Fault.none, Fault.write]) {
      final events = <String>[];
      try {
        writeOpen(
          file,
          utf8.encode('İ😀'),
          events,
          fault: fault,
          failClose: true,
        );
      } on FileSystemException catch (error) {
        print('Birincil: ${error.message}');
        print('Gerçek close tamam: ${events.contains('kapandı')}');
        print(
          'İkincil rapor: ${events.any((e) => e.startsWith('ikincil kapatma'))}',
        );
      }
    }
  } finally {
    removeLab(root);
  }
}
