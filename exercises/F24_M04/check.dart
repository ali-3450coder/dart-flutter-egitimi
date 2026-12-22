import 'dart:io';

import 'session.dart';

void main() {
  final issued = DateTime.utc(2026);
  final expiry = issued.add(const Duration(minutes: 1));
  if (!activeAt(issued, issued, expiry) ||
      !activeAt(issued.add(const Duration(seconds: 1)), issued, expiry) ||
      activeAt(issued.subtract(const Duration(seconds: 1)), issued, expiry) ||
      activeAt(expiry, issued, expiry) ||
      activeAt(expiry.add(const Duration(seconds: 1)), issued, expiry) ||
      activeAt(issued, issued, issued)) {
    print('Oturum süresi kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('Oturum süresi kontrolü geçti.');
}
