import 'package:flutter_test/flutter_test.dart';
import 'package:locale_lab/generated/app_localizations_en.dart';
import 'package:locale_lab/generated/app_localizations_tr.dart';

void main() {
  test('Ödev: kart sahibinin boş olmayan adı ve iki dilde karşılama', () {
    expect(AppLocalizationsTr().greeting('Ece'), 'Hoş geldin Ece');
    expect(AppLocalizationsEn().greeting('Ece'), 'Welcome Ece');
  });
}
