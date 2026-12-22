import 'package:flutter/material.dart';

import 'booking.dart';

void main() => runApp(BookingApp(BookingController(MemoryBookings(1))));

class BookingPanel extends StatelessWidget {
  final int count;
  final String message;
  final VoidCallback onReserve;
  const BookingPanel({
    super.key,
    required this.count,
    required this.message,
    required this.onReserve,
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('Kayıt: $count', key: const ValueKey('count')),
      Text(message, key: const ValueKey('message')),
      ElevatedButton(
        key: const ValueKey('reserve'),
        onPressed: onReserve,
        child: const Text('Yer ayır'),
      ),
    ],
  );
}

class BookingApp extends StatelessWidget {
  final BookingController controller;
  const BookingApp(this.controller, {super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('Test sınırları')),
      body: Center(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, child) => BookingPanel(
            count: controller.repository.count,
            message: controller.message,
            onReserve: controller.reserve,
          ),
        ),
      ),
    ),
  );
}
