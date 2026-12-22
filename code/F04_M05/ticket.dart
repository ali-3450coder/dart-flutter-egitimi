class Ticket {
  static const int maxNumber = 9;
  static int _created = 0;
  final int number;

  Ticket(this.number) {
    if (!accepts(number)) {
      throw ArgumentError('Numara 1..9 olmalı');
    }
    _created++;
  }

  static int get created => _created;

  static bool accepts(int number) => number >= 1 && number <= maxNumber;
}

void main() {
  print(Ticket.created);
  final first = Ticket(2);
  final second = Ticket(7);
  print(first.number);
  print(second.number);
  print(Ticket.created);
  print(Ticket.accepts(10));
}
