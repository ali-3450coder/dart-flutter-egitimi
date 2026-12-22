import 'package:flutter/foundation.dart';

// Saf kural: UI, saat, ağ veya depolama bağımlılığı yok.
bool canReserve(int booked, int capacity) => booked >= 0 && booked < capacity;

class MemoryBookings {
  int count = 0;
  final int capacity;
  MemoryBookings(this.capacity);

  bool reserve() {
    if (!canReserve(count, capacity)) return false;
    count++;
    return true;
  }
}

class BookingController extends ChangeNotifier {
  final MemoryBookings repository;
  String message = 'Hazır';
  BookingController(this.repository);

  void reserve() {
    message = repository.reserve() ? 'Kayıt alındı' : 'Kontenjan dolu';
    notifyListeners();
  }
}
