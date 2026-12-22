import 'package:flutter/material.dart';

void main() => runApp(const ScrollApp());

const gridLayout = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  mainAxisSpacing: 8,
  crossAxisSpacing: 8,
  mainAxisExtent: 60,
);

class ScrollApp extends StatefulWidget {
  const ScrollApp({super.key});

  @override
  State<ScrollApp> createState() => _ScrollAppState();
}

class _ScrollAppState extends State<ScrollApp> {
  int mode = 0;

  @override
  Widget build(BuildContext context) {
    final labels = ['Liste', 'Izgara', 'Karma'];
    final panels = [const ListPanel(), const GridPanel(), const MixedPanel()];
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(labels[mode]),
              SizedBox(width: 320, height: 300, child: panels[mode]),
              TextButton(
                onPressed: () => setState(() => mode = (mode + 1) % 3),
                child: const Text('Görünümü değiştir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ListPanel extends StatelessWidget {
  const ListPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      key: const ValueKey('list'),
      padding: EdgeInsets.zero,
      itemExtent: 50,
      itemCount: 50,
      itemBuilder: (context, index) => ScrollCell(label: 'Satır $index'),
    );
  }
}

class GridPanel extends StatelessWidget {
  const GridPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      key: const ValueKey('grid'),
      padding: EdgeInsets.zero,
      gridDelegate: gridLayout,
      itemCount: 50,
      itemBuilder: (context, index) => ScrollCell(label: 'Hücre $index'),
    );
  }
}

class MixedPanel extends StatelessWidget {
  const MixedPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const ValueKey('mixed'),
      slivers: [
        const SliverToBoxAdapter(
          child: SizedBox(
            height: 60,
            child: Center(child: Text('Ortak başlık')),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => SizedBox(
              height: 50,
              child: ScrollCell(label: 'Karma satır $index'),
            ),
            childCount: 4,
          ),
        ),
        SliverGrid(
          gridDelegate: gridLayout,
          delegate: SliverChildBuilderDelegate(
            (context, index) => ScrollCell(label: 'Karma hücre $index'),
            childCount: 8,
          ),
        ),
      ],
    );
  }
}

class ScrollCell extends StatelessWidget {
  const ScrollCell({required this.label, super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      key: ValueKey(label),
      color: Colors.blue,
      child: Center(child: Text(label)),
    );
  }
}
