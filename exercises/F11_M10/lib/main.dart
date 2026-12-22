import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() => runApp(const RestorationApp());

// '/' seçim içermez; açık ve geçersiz URL'ler restore edilmiş seçimi ezer.
int parseLesson(Uri uri) {
  if (uri.hasScheme || uri.hasAuthority || uri.hasQuery || uri.hasFragment) {
    return -1;
  }
  if (uri.path == '/') return 0;
  if (uri.path == '/lesson/1') return 1;
  if (uri.path == '/lesson/2') return 2;
  return -1;
}

class LessonParser extends RouteInformationParser<int> {
  const LessonParser();
  @override
  Future<int> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture(parseLesson(routeInformation.uri));
  @override
  RouteInformation restoreRouteInformation(int configuration) =>
      RouteInformation(
        uri: Uri.parse(
          configuration == 0
              ? '/'
              : configuration < 0
              ? '/invalid'
              : '/lesson/$configuration',
        ),
      );
}

class RestorationApp extends StatefulWidget {
  const RestorationApp({super.key});
  @override
  State<RestorationApp> createState() => _RestorationAppState();
}

class _RestorationAppState extends State<RestorationApp> {
  late final PlatformRouteInformationProvider provider;
  late final LessonDelegate delegate;
  @override
  void initState() {
    super.initState();
    provider = PlatformRouteInformationProvider(
      initialRouteInformation: RouteInformation(
        uri: Uri.parse(
          WidgetsBinding.instance.platformDispatcher.defaultRouteName,
        ),
      ),
    );
    delegate = LessonDelegate(provider);
  }

  @override
  void dispose() {
    delegate.dispose();
    provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    restorationScopeId: 'lesson-app',
    routeInformationProvider: provider,
    routeInformationParser: const LessonParser(),
    routerDelegate: delegate,
  );
}

class LessonDelegate extends RouterDelegate<int>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<int> {
  LessonDelegate(this.provider);
  final RouteInformationProvider provider;
  int lesson = 0;
  @override
  final navigatorKey = GlobalKey<NavigatorState>();
  @override
  int get currentConfiguration => lesson;
  @override
  Future<void> setNewRoutePath(int configuration) {
    lesson = configuration;
    return SynchronousFuture<void>(null);
  }

  @override
  Future<void> setRestoredRoutePath(int configuration) {
    final fromUrl = parseLesson(provider.value.uri);
    // TODO: seçimsiz URL için restoration, diğer URL için fromUrl seç.
    return setNewRoutePath(fromUrl == 0 ? configuration : configuration);
  }

  void open(BuildContext context, int next) {
    Router.navigate(context, () {
      lesson = next;
      notifyListeners();
    });
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    restorationScopeId: 'lesson-stack',
    pages: [
      MaterialPage<void>(
        key: const ValueKey('catalog'),
        restorationId: 'catalog',
        child: Scaffold(
          appBar: AppBar(title: const Text('Restoration laboratuvarı')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Açık URL > geri yüklenen seçim. / seçim içermez.'),
              for (final id in [1, 2])
                FilledButton(
                  key: ValueKey('open-$id'),
                  onPressed: () => open(context, id),
                  child: Text('Ders $id aç'),
                ),
            ],
          ),
        ),
      ),
      if (lesson != 0)
        MaterialPage<void>(
          key: ValueKey('lesson-$lesson'),
          restorationId: 'lesson-$lesson',
          child: lesson < 0
              ? Scaffold(
                  appBar: AppBar(title: const Text('Geçersiz bağlantı')),
                  body: const Center(
                    child: Text('Desteklenmeyen URL; eski ders açılmadı.'),
                  ),
                )
              : LessonCounter(lesson: lesson),
        ),
    ],
    onDidRemovePage: (page) {
      if (page.key == ValueKey('lesson-$lesson')) {
        lesson = 0;
        notifyListeners();
      }
    },
  );
}

class LessonCounter extends StatefulWidget {
  const LessonCounter({super.key, required this.lesson});
  final int lesson;
  @override
  State<LessonCounter> createState() => LessonCounterState();
}

class LessonCounterState extends State<LessonCounter> with RestorationMixin {
  final count = RestorableInt(0);
  @override
  String get restorationId => 'counter';
  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    // TODO: count nesnesini sabit 'count' kimliğiyle kaydet.
  }

  @override
  void dispose() {
    count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Ders ${widget.lesson}')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Tekrar: ${count.value}', key: const ValueKey('count')),
        FilledButton(
          key: const ValueKey('increment'),
          onPressed: () => setState(() => count.value++),
          child: const Text('Tekrar ekle'),
        ),
        const Text(
          'Reload URL’yi okur; framework restoration ayrı test edilir.',
        ),
      ],
    ),
  );
}
