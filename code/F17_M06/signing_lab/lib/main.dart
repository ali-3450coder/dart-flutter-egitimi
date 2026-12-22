import 'package:flutter/material.dart';

import 'release_version.dart';

void main() {
  final canAdvance = canPublish(previousCode: 17, candidateCode: 18);
  runApp(
    MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('İmzalama laboratuvarı')),
        body: Center(
          child: Text('17 → 18: ${canAdvance ? 'uygun' : 'uygunsuz'}'),
        ),
      ),
    ),
  );
}
