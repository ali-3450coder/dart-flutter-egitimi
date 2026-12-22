sealed class LoadState {}

final class Loaded extends LoadState {}

final class Empty extends LoadState {}

String describe(LoadState state) => switch (state) {
  Loaded() => 'dolu',
  Empty() => 'boş',
};

void main() {
  print(describe(Loaded()));
  print(describe(Empty()));
}
