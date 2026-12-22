import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel_summary/main.dart';
import 'package:sentinel_summary/summary.dart';

void main() {
  testWidgets('Generic error, retry, and verified counters', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      SummaryApp(
        load: () async {
          attempts++;
          if (attempts == 1) throw const FormatException('private diagnostic');
          return const Summary(
            {'accepted': 12, 'rejected': 1, 'matched': 1},
            {'info': 0, 'warning': 0, 'error': 1},
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Özet alınamadı.'), findsOneWidget);
    expect(find.textContaining('private diagnostic'), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Yerel LogScope özeti'), findsOneWidget);
    expect(find.text('accepted'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(attempts, 2);
  });
}
