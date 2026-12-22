import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'routing.dart';

void main() => runApp(const RoutingApp());

class RoutingApp extends StatefulWidget {
  const RoutingApp({super.key, this.provider});
  final RouteInformationProvider? provider;
  @override
  State<RoutingApp> createState() => _RoutingAppState();
}

class _RoutingAppState extends State<RoutingApp> {
  final delegate = LessonDelegate();
  @override
  void dispose() {
    delegate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    routeInformationProvider: widget.provider,
    routeInformationParser: const LessonParser(),
    routerDelegate: delegate,
    backButtonDispatcher: RootBackButtonDispatcher(),
  );
}

class LessonDelegate extends RouterDelegate<LessonPath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<LessonPath> {
  LessonPath path = const LessonPath.home();
  @override
  final navigatorKey = GlobalKey<NavigatorState>();
  @override
  LessonPath get currentConfiguration => path;
  @override
  Future<void> setNewRoutePath(LessonPath configuration) {
    path = configuration;
    return SynchronousFuture<void>(null);
  }

  void showPath(BuildContext context, LessonPath next) {
    if (path.uri == next.uri) return;
    Router.navigate(context, () {
      path = next;
      notifyListeners();
    });
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    pages: [
      MaterialPage<void>(
        key: const ValueKey('catalog'),
        child: Scaffold(
          appBar: AppBar(title: const Text('Ders kataloğu')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('URL ile görünüm aynı route verisinden üretilir.'),
              for (int id = 1; id <= 3; id++)
                FilledButton(
                  key: ValueKey('lesson-$id'),
                  onPressed: () =>
                      showPath(context, LessonPath.detail(id, 'short')),
                  child: Text('Ders $id aç'),
                ),
            ],
          ),
        ),
      ),
      if (!path.isHome)
        MaterialPage<void>(
          key: path.pageKey,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                path.errorUri != null
                    ? 'Geçersiz bağlantı'
                    : 'Ders ${path.lessonId}',
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Route URI: ${path.uri}', key: const ValueKey('uri')),
                  if (path.errorUri != null)
                    const Text(
                      'Yol veya parametre desteklenmiyor; ders açılmadı.',
                    )
                  else ...[
                    Text('Görünüm: ${path.mode == 'short' ? 'Kısa' : 'Tam'}'),
                    FilledButton(
                      key: const ValueKey('mode'),
                      onPressed: () => showPath(
                        context,
                        LessonPath.detail(
                          path.lessonId!,
                          path.mode == 'short' ? 'full' : 'short',
                        ),
                      ),
                      child: const Text('Görünümü değiştir'),
                    ),
                  ],
                  TextButton(
                    key: const ValueKey('home'),
                    onPressed: () => showPath(context, const LessonPath.home()),
                    child: const Text('Kataloğa git'),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
    onDidRemovePage: (page) {
      if (!path.isHome && page.key == path.pageKey) {
        path = const LessonPath.home();
        notifyListeners();
      }
    },
  );
}
