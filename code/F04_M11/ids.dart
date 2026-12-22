extension type UserId(int value) {
  String get label => 'kullanıcı:$value';
}

extension type OpenId(int value) implements int {
  String get label => 'açık:$value';
}

extension type Port._(int value) implements Object {
  factory Port(int value) {
    if (value < 1 || value > 65535) {
      throw RangeError.range(value, 1, 65535, 'value');
    }
    return Port._(value);
  }

  String get label => 'port:$value';
}
