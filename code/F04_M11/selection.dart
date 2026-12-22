extension ObjectBadge on Object {
  String badge() => 'nesne';
}

extension StringBadge on String {
  String badge() => 'metin:$this';
}

class Member {
  String badge() => 'instance';
}

extension MemberBadge on Member {
  String badge() => 'extension';
}

String fromObject(Object value) => value.badge();

String fromString(String value) => value.badge();

void main() {
  print(fromObject('Dart'));
  print(fromString('Dart'));
  print(Member().badge());
  print(MemberBadge(Member()).badge());
}
