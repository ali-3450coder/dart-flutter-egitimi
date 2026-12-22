import 'main.dart';

void main() {
  const visible = {'a', 'b'};
  Object? returns(List<Object?> ids) => {'text': 'Bakım', 'sources': ids};
  var called = false;
  if (explain('internal', visible, (_) {
            called = true;
            return returns(['a']);
          }) !=
          null ||
      called ||
      explain('a', visible, (_) => returns(['a', 'internal'])) != null ||
      explain('a', visible, (_) => returns(['a', 'a'])) != null ||
      explain('a', visible, (_) => returns([])) != null ||
      explain('a', visible, (_) => returns([3])) != null ||
      explain(
            'a',
            visible,
            (_) => {
              'text': ' ',
              'sources': ['a'],
            },
          ) !=
          null ||
      explain('a', visible, (_) => returns(['b', 'a']))?.sources.join(',') !=
          'b,a') {
    throw StateError('Açıklama sözleşmesi uyuşmadı.');
  }
  print('Kaynak denetimi ve çekimserlik doğrulandı.');
}
