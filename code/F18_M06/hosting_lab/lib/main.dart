import 'package:flutter/material.dart';

void main() => runApp(const HostingLab());

class HostingLab extends StatelessWidget {
  const HostingLab({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Yerel Web laboratuvarı')),
        body: const Center(child: Text('Uygulama hazır')),
      ),
    );
  }
}
