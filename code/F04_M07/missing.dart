class Observed {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    print(invocation.isMethod);
    print(invocation.memberName == #missing);
    print(invocation.positionalArguments.length);
    print(invocation.namedArguments.length);
    return super.noSuchMethod(invocation);
  }
}

void main() {
  dynamic receiver = Observed();
  receiver.missing(7, tag: 'x');
}
