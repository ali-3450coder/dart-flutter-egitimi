import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'url_setup_stub.dart' if (dart.library.js_interop) 'url_setup_web.dart';

void main() {
  configureUrl();
  runApp(const HistoryLab());
}

String screenTitle(Uri uri) => switch (uri.path) {
  '/' => 'Ders listesi',
  '/ders/42' => 'Ders 42',
  '/yardim' => 'Yardim',
  _ => 'Sayfa bulunamadi',
};

class HistoryLab extends StatefulWidget {
  const HistoryLab({super.key});

  @override
  State<HistoryLab> createState() => _HistoryLabState();
}

class _HistoryLabState extends State<HistoryLab> {
  final _delegate = LessonRouter();

  @override
  void dispose() {
    _delegate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    routeInformationParser: const LessonParser(),
    routerDelegate: _delegate,
  );
}

class LessonParser extends RouteInformationParser<Uri> {
  const LessonParser();

  @override
  Future<Uri> parseRouteInformation(RouteInformation information) =>
      SynchronousFuture(information.uri);

  @override
  RouteInformation restoreRouteInformation(Uri uri) =>
      RouteInformation(uri: uri);
}

class LessonRouter extends RouterDelegate<Uri> with ChangeNotifier {
  Uri _location = Uri(path: '/');

  @override
  Uri get currentConfiguration => _location;

  @override
  Future<void> setNewRoutePath(Uri configuration) {
    _location = configuration;
    return SynchronousFuture<void>(null);
  }

  @override
  Future<bool> popRoute() => SynchronousFuture(false);

  void _open(BuildContext context, String path) {
    Router.navigate(context, () {
      _location = Uri(path: path);
      notifyListeners();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Web rota laboratuvari')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(screenTitle(_location)),
          FilledButton(
            onPressed: () => _open(context, '/'),
            child: const Text('Listeyi ac'),
          ),
          FilledButton(
            onPressed: () => _open(context, '/ders/42'),
            child: const Text('Ders 42 ac'),
          ),
        ],
      ),
    ),
  );
}
