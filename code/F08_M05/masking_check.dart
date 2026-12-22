import 'masking.dart';

void require(bool value, String label) {
  if (!value) throw StateError(label);
}

void main() {
  for (final secret in [
    '',
    'x',
    'ogrenci@example.test',
    'token-123',
    'Türkçe 😀',
  ]) {
    final original = {'label': 'sentetik', 'email': secret, 'token': secret};
    final masked = maskSensitiveFields(original);
    require(masked['label'] == 'sentetik', 'label preserved');
    require(
      masked['email'] == '[REDACTED]' && masked['token'] == '[REDACTED]',
      'full masking',
    );
    require(
      original['email'] == secret && original['token'] == secret,
      'input mutation',
    );
    masked['label'] = 'new';
    require(original['label'] == 'sentetik', 'alias');
  }
  require(maskSensitiveFields({}).isEmpty, 'empty map');
  for (final key in ['Email', 'password', 'unknown']) {
    try {
      maskSensitiveFields({key: 'SECRET'});
      throw StateError('unknown accepted');
    } on ArgumentError catch (error) {
      require(error.message == 'unknown field', 'raw key leaked');
    }
  }
  // Bu yardımcı içerikten sır keşfetmez; label şeması çağıranın sorumluluğudur.
  require(
    maskSensitiveFields({'label': 'demo@example.test'})['label'] ==
        'demo@example.test',
    'scope boundary',
  );
  print(
    'MASK: 5 hassas değer; boş/Unicode; input korunumu; unknown ret; label sınırı',
  );
}
