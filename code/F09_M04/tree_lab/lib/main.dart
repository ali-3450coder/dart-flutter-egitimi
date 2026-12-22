import 'package:flutter/material.dart';

void main() {
  runApp(const TreeApp(width: 80));
}

class TreeApp extends StatelessWidget {
  const TreeApp({required this.width, super.key});

  final double width;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(child: SizeCard(width: width)),
      ),
    );
  }
}

class SizeCard extends StatelessWidget {
  const SizeCard({required this.width, super.key});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: width, height: 40);
  }
}
