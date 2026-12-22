import 'package:flutter/material.dart';

void main() {
  runApp(const GreetingApp(message: 'Başlangıç'));
}

class GreetingApp extends StatelessWidget {
  const GreetingApp({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(body: Center(child: Text(message))),
    );
  }
}
