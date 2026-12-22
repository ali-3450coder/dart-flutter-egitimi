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

  testWidgets(
    'flavor hiç verilmemiş profile derlemesi yapılandırmasız gösterilir',
    (tester) async {
      // appFlavor sağlanmadan derlenmiş bir paket (flavor dimension
      // kurulmamış) durumunu temsil eder: flavor null, mod ise debug/release
      // dışındaki üçüncü seçenek olan profile'dır. İki eksen aynı anda
      // uçta: null flavor ile "belirtilmedi" dalı ve profile ile mod
      // metninin ayrı render edildiği hiçbir mevcut testte birlikte
      // sınanmıyordu.
      await tester.pumpWidget(const FlavorLab(flavor: null, mode: 'profile'));
      expect(find.text('Flavor: belirtilmedi'), findsOneWidget);
      expect(find.text('Build mode: profile'), findsOneWidget);
      expect(find.text('Yapılandırma yok'), findsOneWidget);
      // debug/release'e özgü metinler bu dalda hiç görünmemeli.
      expect(find.textContaining('Adres:'), findsNothing);
    },
  );
}
