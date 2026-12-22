import 'package:crypto_lab/crypto_lab.dart';

void main() {
  const message = 'abc';
  const changed = 'abd';

  final digest = sha256Hex(message);
  final changedDigest = sha256Hex(changed);

  print('SHA-256($message): $digest');
  print('SHA-256($changed): $changedDigest');
  print('Özet farkı doğrulandı: ${digest != changedDigest}');
}
