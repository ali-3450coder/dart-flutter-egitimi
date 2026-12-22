import 'package:flutter/material.dart';

void main() => runApp(const AdaptiveApp());

class AdaptiveApp extends StatefulWidget {
  const AdaptiveApp({super.key});

  @override
  State<AdaptiveApp> createState() => _AdaptiveAppState();
}

class _AdaptiveAppState extends State<AdaptiveApp> {
  int count = 0;
  bool large = false;
  bool rtl = false;
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        fontFamily: 'LessonRoboto',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: large
              ? const TextScaler.linear(2)
              : MediaQuery.textScalerOf(context),
        ),
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
      ),
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => setState(() => large = !large),
                      child: Text(large ? 'Sistem ölçeği' : 'Yazı 2x'),
                    ),
                    TextButton(
                      onPressed: () => setState(() => rtl = !rtl),
                      child: Text(rtl ? 'LTR yön' : 'RTL yön'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AdaptiveBoard(
                  count: count,
                  hovered: hovered,
                  onPressed: () => setState(() => count++),
                  onHover: (value) => setState(() => hovered = value),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AdaptiveBoard extends StatelessWidget {
  const AdaptiveBoard({
    required this.count,
    required this.hovered,
    required this.onPressed,
    required this.onHover,
    super.key,
  });
  final int count;
  final bool hovered;
  final VoidCallback onPressed;
  final ValueChanged<bool> onHover;

  @override
  Widget build(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 576;
        final info = Padding(
          key: const ValueKey('info'),
          padding: const EdgeInsetsDirectional.only(start: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                wide ? 'Yan yana' : 'Alt alta',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                'Pencere: ${window.width.toInt()} / Yerel: ${constraints.maxWidth.toInt()}',
              ),
              const Text(
                'Küçük alanda içerik alt alta, geniş alanda iki bölme olur.',
              ),
              Image.asset(
                'assets/images/banner.png',
                width: 160,
                height: 80,
                fit: BoxFit.contain,
                semanticLabel: 'İki renkli örnek görsel',
              ),
            ],
          ),
        );
        final action = Column(
          key: const ValueKey('action'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('İşlem sayısı: $count'),
            Text(hovered ? 'İşaretçi düğmede' : 'İşaretçi dışarıda'),
            FilledButton(
              key: const ValueKey('activate'),
              autofocus: true,
              style: FilledButton.styleFrom(
                minimumSize: const Size(88, 48),
                visualDensity: VisualDensity.standard,
              ),
              onHover: onHover,
              onPressed: onPressed,
              child: const Text('İşlemi uygula'),
            ),
          ],
        );
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: info),
              const SizedBox(width: 16),
              Expanded(child: action),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [info, const SizedBox(height: 16), action],
        );
      },
    );
  }
}
