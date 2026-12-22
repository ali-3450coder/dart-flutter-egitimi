import 'package:flutter/material.dart';

void main() {
  runApp(const ContextApp());
}

class ContextApp extends StatelessWidget {
  const ContextApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: ScopePage());
  }
}

class ScopePage extends StatelessWidget {
  const ScopePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Builder(
        builder: (BuildContext innerContext) {
          final scaffold = Scaffold.of(innerContext);
          final message = scaffold.hasAppBar ? 'Başlık var' : 'Başlık yok';
          return Center(child: Text(message));
        },
      ),
    );
  }
}
