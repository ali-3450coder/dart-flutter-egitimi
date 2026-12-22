class Score {
  final String player;
  int points = 0;

  Score(this.player);

  bool award(int amount) {
    if (amount < 1 || amount > 10) return false;
    points += amount;
    return true;
  }

  String describe() => '$player: $points';
}

void main() {
  final score = Score('Ece');
  print(score.award(3));
  print(score.describe());
}
