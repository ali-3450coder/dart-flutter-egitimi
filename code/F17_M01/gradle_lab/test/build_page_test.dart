import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradle_lab/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(BuildApi.channel, null));

  testWidgets('shows_package_namespace_and_api_levels_separately', (
    tester,
  ) async {
    messenger.setMockMethodCallHandler(BuildApi.channel, (call) async {
      expect(call.method, 'read');
      return {
        'applicationId': 'com.example.gradle_lab_app',
        'namespace': 'com.example.gradle_lab',
        'targetSdk': 36,
        'runtimeSdk': 37,
      };
    });
    await tester.pumpWidget(const MaterialApp(home: BuildPage()));
    await tester.pump();
    expect(find.text('Uygulama: com.example.gradle_lab_app'), findsOneWidget);
    expect(find.text('Kotlin: com.example.gradle_lab'), findsOneWidget);
    expect(find.text('Hedef SDK: 36'), findsOneWidget);
    expect(find.text('Cihaz API: 37'), findsOneWidget);
  });

  testWidgets('empty_android_reply_shows_failure', (tester) async {
    messenger.setMockMethodCallHandler(BuildApi.channel, (_) async => null);
    await tester.pumpWidget(const MaterialApp(home: BuildPage()));
    await tester.pump();
    expect(find.text('Android yapı bilgisi okunamadı'), findsOneWidget);
  });

  testWidgets('android_platform_exception_shows_same_failure_text', (
    tester,
  ) async {
    messenger.setMockMethodCallHandler(BuildApi.channel, (call) async {
      throw PlatformException(
        code: 'UNAVAILABLE',
        message: 'Android tarafı yapı bilgisini okuyamadı',
      );
    });
    await tester.pumpWidget(const MaterialApp(home: BuildPage()));
    await tester.pump();
    expect(find.text('Android yapı bilgisi okunamadı'), findsOneWidget);
  });
}
