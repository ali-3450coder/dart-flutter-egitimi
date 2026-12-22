import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(
    const FlavorLab(
      flavor: appFlavor,
      mode: kReleaseMode
          ? 'release'
          : kProfileMode
          ? 'profile'
          : 'debug',
    ),
  );
}

String? endpointFor(String? flavor) {
  return switch (flavor) {
    'lab' => 'https://lab.example.invalid',
    _ => null,
  };
}

class FlavorLab extends StatelessWidget {
  const FlavorLab({super.key, required this.flavor, required this.mode});

  final String? flavor;
  final String mode;

  @override
  Widget build(BuildContext context) {
    final endpoint = endpointFor(flavor);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Varyant laboratuvarı')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Flavor: ${flavor ?? 'belirtilmedi'}'),
              Text('Build mode: $mode'),
              Text(endpoint == null ? 'Yapılandırma yok' : 'Adres: $endpoint'),
            ],
          ),
        ),
      ),
    );
  }
}
