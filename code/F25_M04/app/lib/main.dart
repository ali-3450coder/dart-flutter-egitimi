import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: NotebookView()));

class NotebookView extends StatelessWidget {
  const NotebookView({super.key});

  @override
  Widget build(BuildContext context) {
    const entries = Text('Not, görev ve deney');
    const evidence = Text('Deney kanıtı: Ölçüm');
    return Scaffold(
      appBar: AppBar(title: const Text('FieldLab')),
      body: LayoutBuilder(
        builder: (context, bounds) {
          final wide = bounds.maxWidth >= 600;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (wide)
                  const Row(
                    key: Key('wide'),
                    children: [
                      Expanded(child: entries),
                      Expanded(child: evidence),
                    ],
                  )
                else
                  const Column(
                    key: Key('narrow'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [entries, evidence],
                  ),
                const SizedBox(height: 16),
                const EntryForm(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class EntryForm extends StatefulWidget {
  const EntryForm({super.key});

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  final _title = TextEditingController();
  String _message = '';

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Kayıt başlığı'),
          ),
          ElevatedButton(
            onPressed: () {
              final title = _title.text.trim();
              setState(
                () => _message = title.isEmpty ? 'Başlık gerekli.' : title,
              );
            },
            child: const Text('Kaydet'),
          ),
          Semantics(liveRegion: true, child: Text(_message)),
        ],
      ),
    );
  }
}
