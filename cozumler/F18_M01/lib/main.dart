import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'browser_info_stub.dart'
    if (dart.library.js_interop) 'browser_info_web.dart';

String targetLabel({required bool isWeb, required bool isWasm}) {
  if (isWasm) return 'Dart: Wasm';
  if (isWeb) return 'Dart: JavaScript';
  return 'Dart: yerel';
}

void main() {
  runApp(
    RendererLab(
      target: targetLabel(isWeb: kIsWeb, isWasm: kIsWasm),
      language: readBrowserLanguage(),
    ),
  );
}

class RendererLab extends StatelessWidget {
  const RendererLab({super.key, required this.target, required this.language});

  final String target;
  final String language;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: RendererPage(target: target, language: language),
    );
  }
}

class RendererPage extends StatefulWidget {
  const RendererPage({super.key, required this.target, required this.language});

  final String target;
  final String language;

  @override
  State<RendererPage> createState() => _RendererPageState();
}

class _RendererPageState extends State<RendererPage> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter web laboratuvarı')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.target),
            Text('Tarayıcı dili: ${widget.language}'),
            Text('Sayaç: $_count'),
            FilledButton(
              onPressed: () => setState(() => _count++),
              child: const Text('Sayacı artır'),
            ),
          ],
        ),
      ),
    );
  }
}
