mixin NamedMessage {
  String get name;
  String message() => 'Merhaba $name';
}

class User with NamedMessage {
  @override
  final String name;
  User(this.name);
}

mixin class Counter {
  int count = 0;
  void increment() {
    count++;
  }
}

class Task with Counter {}

class SpecialCounter extends Counter {}

void main() {
  print(User('Öykü').message());
  final direct = Counter();
  final task = Task();
  final special = SpecialCounter();
  direct.increment();
  task.increment();
  task.increment();
  print(direct.count);
  print(task.count);
  print(special.count);
}
