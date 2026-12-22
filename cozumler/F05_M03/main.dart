enum QuantityIssue { format, negative }

final class QuantityException implements Exception {
  final QuantityIssue reason;
  final int? value;

  const QuantityException(this.reason, {this.value});

  @override
  String toString() => 'QuantityException: ${reason.name}';
}

int quantityOrThrow(String text) {
  final value = int.tryParse(text);
  if (value == null) {
    throw const QuantityException(QuantityIssue.format);
  }
  if (value < 0) {
    throw QuantityException(QuantityIssue.negative, value: value);
  }
  return value;
}

sealed class QuantityResult {
  const QuantityResult();
}

final class QuantitySuccess extends QuantityResult {
  final int value;
  const QuantitySuccess(this.value);
}

final class QuantityFailure extends QuantityResult {
  final QuantityException failure;
  const QuantityFailure(this.failure);
}

QuantityResult quantityResult(String text) {
  try {
    return QuantitySuccess(quantityOrThrow(text));
  } on QuantityException catch (e) {
    return QuantityFailure(e);
  }
}

void main(List<String> args) {
  final result = quantityResult(args.isEmpty ? '2' : args.first);
  print(switch (result) {
    QuantitySuccess(value: final value) => 'Adet: $value',
    QuantityFailure(failure: final error) => 'Ret: ${error.reason.name}',
  });
}
