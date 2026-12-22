import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:test_lab/booking.dart';
import 'package:test_lab/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('integration: root controller repository kayıt ve dolu akışı', (
    tester,
  ) async {
    final repository = MemoryBookings(1);
    final controller = BookingController(repository);
    addTearDown(controller.dispose);
    await tester.pumpWidget(BookingApp(controller));
    expect(find.text('Kayıt: 0'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('reserve')));
    await tester.pump();
    expect(find.text('Kayıt: 1'), findsOneWidget);
    expect(find.text('Kayıt alındı'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('reserve')));
    await tester.pump();
    expect(find.text('Kayıt: 1'), findsOneWidget);
    expect(find.text('Kontenjan dolu'), findsOneWidget);
    expect(repository.count, 1);
  });
}
