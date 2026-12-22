import 'package:flutter/material.dart';

void main() => runApp(const ThemeApp());

class AppTokens {
  static const seed = Colors.teal;
  static const gap = 16.0;
}

ThemeData appTheme(Brightness brightness) => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppTokens.seed,
    brightness: brightness,
  ),
);

class ThemeApp extends StatefulWidget {
  const ThemeApp({super.key});

  @override
  State<ThemeApp> createState() => _ThemeAppState();
}

class _ThemeAppState extends State<ThemeApp> {
  bool dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: ThemeMode.light, // TODO: seçimi dark durumuna bağla.
      home: ThemePage(onToggle: () => setState(() => dark = !dark)),
    );
  }
}

class ThemePage extends StatelessWidget {
  const ThemePage({required this.onToggle, super.key});
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Tema atölyesi')),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.gap),
        children: [
          Text(
            isDark ? 'Karanlık' : 'Aydınlık',
            key: const ValueKey('mode'),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppTokens.gap),
          const StatusTile(label: 'Ortak tema'),
          const SizedBox(height: AppTokens.gap),
          Theme(
            data: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.orange,
                brightness: theme.brightness,
              ),
            ),
            child: const StatusTile(label: 'Yerel tema'),
          ),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: onToggle,
            child: const Text('Temayı değiştir'),
          ),
        ],
      ),
    );
  }
}

class StatusTile extends StatelessWidget {
  const StatusTile({required this.label, super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      key: ValueKey(label),
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.gap),
        child: Text(label, style: TextStyle(color: scheme.onPrimaryContainer)),
      ),
    );
  }
}
