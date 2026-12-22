import 'package:flutter_test/flutter_test.dart';
import 'package:flavor_lab/main.dart';

void main() {
  testWidgets('lab debug adresini gösterir', (tester) async {
    await tester.pumpWidget(const FlavorLab(flavor: 'lab', mode: 'debug'));
    expect(find.text('Flavor: lab'), findsOneWidget);
    expect(find.text('Build mode: debug'), findsOneWidget);
    expect(find.text('Adres: https://lab.example.invalid'), findsOneWidget);
  });

  testWidgets('demo release adresini ayri gosterir', (tester) async {
    await tester.pumpWidget(const FlavorLab(flavor: 'demo', mode: 'release'));
    expect(find.text('Flavor: demo'), findsOneWidget);
    expect(find.text('Build mode: release'), findsOneWidget);
    expect(find.text('Adres: https://demo.example.invalid'), findsOneWidget);
  });

  test('bilinmeyen veya eksik flavor adres seçmez', () {
    expect(endpointFor('unknown'), isNull);
    expect(endpointFor(null), isNull);
  });
}
