// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get title => 'Randevu kartı';

  @override
  String greeting(String name) {
    return 'Hoş geldin $name';
  }

  @override
  String appointments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count randevu',
      one: '1 randevu',
      zero: 'Randevu yok',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Randevu ekle';

  @override
  String get language => 'Dil';
}
