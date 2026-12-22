import 'package:flutter/material.dart';

void main() => runApp(const NestedApp());

class NestedApp extends StatelessWidget {
  const NestedApp({super.key, this.rootKey});
  final GlobalKey<NavigatorState>? rootKey;
  @override
  Widget build(BuildContext context) =>
      MaterialApp(navigatorKey: rootKey, home: const LobbyPage());
}

class LobbyPage extends StatelessWidget {
  const LobbyPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ana alan')),
    body: Center(
      child: FilledButton(
        key: const ValueKey('open-flow'),
        onPressed: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: (context) => const StudyFlow()),
        ),
        child: const Text('Çalışma akışını aç'),
      ),
    ),
  );
}

class StudyFlow extends StatefulWidget {
  const StudyFlow({super.key});
  @override
  State<StudyFlow> createState() => _StudyFlowState();
}

class _StudyFlowState extends State<StudyFlow> {
  final childKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Çalışma akışı / dış kabuk'),
      leading: BackButton(
        key: const ValueKey('flow-back'),
        onPressed: () => Navigator.of(context).maybePop<void>(),
      ),
    ),
    body: NavigatorPopHandler<void>(
      onPopWithResult: (result) => childKey.currentState?.pop<void>(result),
      child: Navigator(
        key: childKey,
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => const TopicPage(),
        ),
      ),
    ),
  );
}

class TopicPage extends StatelessWidget {
  const TopicPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('İç kök: Konular'),
          const Text('İç yığın ayrı; dış kabuk yerinde kalır.'),
          FilledButton(
            key: const ValueKey('open-leaf'),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (context) => const TopicDetail(),
              ),
            ),
            child: const Text('Konunun ayrıntısını aç'),
          ),
          TextButton(
            key: const ValueKey('close-root'),
            onPressed: () => closeWholeFlow(context),
            child: const Text('Akışı kökten kapat'),
          ),
        ],
      ),
    ),
  );
}

void closeWholeFlow(BuildContext context) {
  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pop<void>();
}

class TopicDetail extends StatelessWidget {
  const TopicDetail({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('İç ayrıntı: Tek konu'),
          FilledButton(
            key: const ValueKey('child-back'),
            onPressed: () {
              if (!context.mounted) return;
              Navigator.of(context, rootNavigator: true).pop<void>();
            },
            child: const Text('Yalnız iç sayfayı geri al'),
          ),
          TextButton(
            key: const ValueKey('close-root'),
            onPressed: () => closeWholeFlow(context),
            child: const Text('Akışı kökten kapat'),
          ),
        ],
      ),
    ),
  );
}
