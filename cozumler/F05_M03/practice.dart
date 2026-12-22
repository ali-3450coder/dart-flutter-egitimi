sealed class Reading {
  const Reading();
}

final class Valid extends Reading {
  final int value;
  const Valid(this.value);
}

final class Invalid extends Reading {
  final String code;
  const Invalid(this.code);
}

Reading read(String text) {
  final value = int.tryParse(text);
  if (value == null) {
    return const Invalid('format');
  }
  return Valid(value);
}

void main(List<String> args) {
  final result = read(args.isEmpty ? 'x' : args.first);
  print(switch (result) {
    Valid(value: final value) => 'Değer: $value',
    Invalid(code: final code) => 'Ret: $code',
  });
}
