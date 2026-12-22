// Bu bir duman testidir — kabuğun açıldığını doğrular. Gerçek barındırma/dağıtım
// görevi (host.cjs, host.test.cjs) node tarafındadır (bkz. modül dersi).
import 'package:flutter_test/flutter_test.dart';
import 'package:hosting_lab/main.dart';

void main() {
  testWidgets('Kabuk hazır mesajını gösterir', (tester) async {
    await tester.pumpWidget(const HostingLab());
    expect(find.text('Uygulama hazır'), findsOneWidget);
  });
}
