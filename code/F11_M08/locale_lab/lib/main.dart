import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'generated/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr');
  await initializeDateFormatting('en');
  runApp(const LocaleApp());
}

// Sabit takvim tarihi: cihaz saati ve saat dilimi dönüşümü kullanılmaz.
String deterministicDateFormat(String locale) =>
    DateFormat.yMMMMd(locale).format(DateTime.utc(2026, 11, 4));

String firstVisibleCharacter(String text) =>
    text.characters.isEmpty ? '' : text.characters.first;

class LocaleApp extends StatefulWidget {
  const LocaleApp({super.key});
  @override
  State<LocaleApp> createState() => _LocaleAppState();
}

class _LocaleAppState extends State<LocaleApp> {
  Locale locale = const Locale('tr');
  int count = 0;

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) {
        final strings = AppLocalizations.of(context);
        final language = Localizations.localeOf(context).languageCode;
        return Scaffold(
          appBar: AppBar(title: Text(strings.title)),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(strings.language),
              Row(
                children: [
                  TextButton(
                    key: const Key('tr'),
                    onPressed: () =>
                        setState(() => locale = const Locale('tr')),
                    child: const Text('Türkçe'),
                  ),
                  TextButton(
                    key: const Key('en'),
                    onPressed: () =>
                        setState(() => locale = const Locale('en')),
                    child: const Text('English'),
                  ),
                ],
              ),
              Text(strings.greeting('İpek')),
              Text(deterministicDateFormat(language)),
              Text(strings.appointments(count)),
              FilledButton(
                key: const Key('add'),
                onPressed: () => setState(() => count++),
                child: Text(strings.add),
              ),
              const Text('İpek • ığüşöç • 👩‍💻'),
              Text(firstVisibleCharacter('👩‍💻 İpek')),
            ],
          ),
        );
      },
    ),
  );
}
