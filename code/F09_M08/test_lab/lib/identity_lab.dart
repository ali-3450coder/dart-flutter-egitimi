import 'package:flutter/material.dart';

class IdentityTile extends StatefulWidget {
  const IdentityTile({required this.label, super.key});
  final String label;

  @override
  State<IdentityTile> createState() => IdentityTileState();
}

class IdentityTileState extends State<IdentityTile> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => setState(() => count += 1),
      child: Text('${widget.label}: $count'),
    );
  }
}

class SiblingBoard extends StatelessWidget {
  const SiblingBoard({required this.labels, required this.keyed, super.key});
  final List<String> labels;
  final bool keyed;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Row(
          children: [
            for (final label in labels)
              IdentityTile(key: keyed ? ValueKey(label) : null, label: label),
          ],
        ),
      ),
    );
  }
}

class GlobalBoard extends StatelessWidget {
  const GlobalBoard({required this.tileKey, required this.right, super.key});
  final GlobalKey<IdentityTileState> tileKey;
  final bool right;

  @override
  Widget build(BuildContext context) {
    final tile = IdentityTile(key: tileKey, label: 'G');
    return MaterialApp(
      home: Scaffold(
        body: Row(
          children: [
            Column(children: [if (!right) tile]),
            Column(children: [if (right) tile]),
          ],
        ),
      ),
    );
  }
}
