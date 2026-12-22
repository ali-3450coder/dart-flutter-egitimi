class Animal {}

class Cat extends Animal {}

Cat adopt(Animal animal) => Cat();

class Feeder {
  String feed(Animal animal) => 'hayvan';
}

class CatFeeder extends Feeder {
  @override
  String feed(covariant Cat animal) => 'kedi';
}

void main() {
  Animal Function(Cat) callback = adopt;
  print(callback(Cat()) is Cat);
  final cats = <Cat>[Cat()];
  List<Animal> animals = cats;
  try {
    animals.add(Animal());
  } on TypeError {
    print('liste yazımı reddedildi');
  }
  Feeder feeder = CatFeeder();
  print(feeder.feed(Cat()));
  try {
    feeder.feed(Animal());
  } on TypeError {
    print('dar parametre reddedildi');
  }
}
