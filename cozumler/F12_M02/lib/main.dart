import 'package:flutter/material.dart';

import 'counter_model.dart';

void main() => runApp(const ListenableLab());

class ListenableLab extends StatefulWidget {
  const ListenableLab({super.key});

  @override
  State<ListenableLab> createState() => _ListenableLabState();
}

class _ListenableLabState extends State<ListenableLab> {
  final CounterModel _counter = CounterModel();
  final ValueNotifier<bool> _showHint = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _counter.dispose();
    _showHint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Listenable laboratuvarı')),
        body: Column(
          children: [
            ListenableBuilder(
              listenable: _counter,
              child: const Text('Bu başlık sayaçtan bağımsızdır.'),
              builder: (context, child) {
                return Column(
                  children: [
                    child!,
                    Text('Adet: ${_counter.count}'),
                    TextButton(
                      onPressed: _counter.count < 3 ? _counter.increment : null,
                      child: const Text('Artır'),
                    ),
                    TextButton(
                      onPressed: _counter.count > 0 ? _counter.decrement : null,
                      child: const Text('Azalt'),
                    ),
                    TextButton(
                      onPressed: _counter.clear,
                      child: const Text('Temizle'),
                    ),
                  ],
                );
              },
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _showHint,
              builder: (context, visible, child) {
                return Column(
                  children: [
                    TextButton(
                      onPressed: () => _showHint.value = !visible,
                      child: const Text('İpucunu aç/kapat'),
                    ),
                    if (visible) const Text('Sayaç 0 ile 3 arasındadır.'),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
