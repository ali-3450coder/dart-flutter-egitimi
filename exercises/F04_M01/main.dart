class Score {
  final String player;
  int points = 0;

  Score(this.player);

  bool award(int amount) {
    // Öğrenci kopyasında 1..10 aralığını kabul et; ret durumunda puanı koru.
    return false;
  }

  String describe() => '$player: $points';
}

void main() {
  final score = Score('Ece');
  print(score.award(3));
  print(score.describe());
}
