import 'package:characters/characters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:locale_lab/main.dart';
import 'package:locale_lab/generated/app_localizations_en.dart';
import 'package:locale_lab/generated/app_localizations_tr.dart';

void main() {
  test('UTF-16, rune ve grapheme birbirinden farklıdır', () {
    const text = '👩‍💻';
    expect(text.length, 5);
    expect(text.runes.length, 3);
    expect(text.characters.length, 1);
    expect(firstVisibleCharacter(text), text);
    expect(firstVisibleCharacter(''), '');
    expect('i'.toUpperCase(), 'I');
    expect('i'.toUpperCase(), isNot('İ'));
    expect('İpek ığüşöç', contains('ığüşöç'));
  });
  test('Plural sıfır, bir, çok; tarih locale ile açık seçilir', () async {
    final en = AppLocalizationsEn();
    final tr = AppLocalizationsTr();
    expect(en.appointments(0), 'No appointments');
    expect(en.appointments(1), '1 appointment');
    expect(en.appointments(5), '5 appointments');
    expect(tr.appointments(0), 'Randevu yok');
    expect(tr.appointments(1), '1 randevu');
    expect(tr.appointments(5), '5 randevu');
    await initializeDateFormatting('tr');
    await initializeDateFormatting('en');
    expect(deterministicDateFormat('tr'), '4 Kasım 2026');
    expect(deterministicDateFormat('en'), 'November 4, 2026');
  });
}
