sealed class LoadState {}

final class Loaded extends LoadState {}

final class Empty extends LoadState {}

String describe(LoadState state) => switch (state) {
  Loaded() => 'bekliyor',
  Empty() => 'bekliyor',
};

void main() {
  print(describe(Loaded()));
  print(describe(Empty()));
}
