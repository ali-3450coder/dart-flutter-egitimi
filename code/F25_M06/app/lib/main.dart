import 'dart:io';

import 'package:flutter/material.dart';

import 'conflict.dart';
import 'store.dart';

void main() {
  final env = Platform.environment;
  final directory = Directory(
    env['FIELDLAB_DATA_DIR'] ??
        '${env['LOCALAPPDATA'] ?? Directory.current.path}/FieldLab',
  )..createSync(recursive: true);
  runApp(
    MaterialApp(
      home: NotebookScreen(
        store: NotebookStore(
          File('${directory.path}/fieldlab.sqlite'),
          env['FIELDLAB_ADAPTER'] ?? 'storage.py',
        ),
        backup: File('${directory.path}/fieldlab.json'),
      ),
    ),
  );
}

class NotebookScreen extends StatefulWidget {
  const NotebookScreen({required this.store, required this.backup, super.key});

  final NotebookStore store;
  final File backup;

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> {
  final _title = TextEditingController();
  final _search = TextEditingController();
  final _evidence = TextEditingController();
  Map<String, dynamic> _data = const {'entries': [], 'evidence': []};
  String _kind = 'note';
  String? _selected;
  String _status = '';
  bool _busy = false;
  ({String local, String remote})? _conflict;

  @override
  void initState() {
    super.initState();
    _perform('Defter açıldı.', () => widget.store.send('read'));
  }

  @override
  void dispose() {
    _title.dispose();
    _search.dispose();
    _evidence.dispose();
    super.dispose();
  }

  Future<void> _perform(
    String success,
    Future<Map<String, dynamic>?> Function() action,
  ) async {
    setState(() => _busy = true);
    try {
      final data = await action();
      if (!mounted) return;
      setState(() {
        if (data != null) {
          _data = data;
          if (!(data['entries'] as List).any((row) => row['id'] == _selected)) {
            _selected = null;
          }
        }
        _status = success;
      });
    } on Exception {
      if (mounted) setState(() => _status = 'İşlem reddedildi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = (_data['entries'] as List).cast<Map<String, dynamic>>();
    final evidence = (_data['evidence'] as List).cast<Map<String, dynamic>>();
    final query = _search.text.trim().toLowerCase();
    final visible = rows.where(
      (row) => (row['title'] as String).toLowerCase().contains(query),
    );
    final list = Column(
      children: [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Başlık ara'),
        ),
        for (final row in visible)
          ListTile(
            title: Text(row['title'] as String),
            subtitle: Text(row['kind'] as String),
            selected: row['id'] == _selected,
            onTap: _busy
                ? null
                : () => setState(() => _selected = row['id'] as String),
          ),
        for (final row in evidence.where((row) => row['entryId'] == _selected))
          Text(row['label'] as String),
      ],
    );
    final form = FocusTraversalGroup(
      child: Column(
        children: [
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Kayıt başlığı'),
          ),
          ElevatedButton(
            onPressed: _busy
                ? null
                : () => _perform(
                    'Kayıt eklendi.',
                    () => widget.store.send('add', {
                      'id': DateTime.now().microsecondsSinceEpoch.toString(),
                      'title': _title.text,
                      'kind': _kind,
                    }),
                  ),
            child: const Text('Kaydet'),
          ),
          DropdownButton<String>(
            value: _kind,
            onChanged: _busy ? null : (kind) => setState(() => _kind = kind!),
            items: const [
              DropdownMenuItem(value: 'note', child: Text('Not')),
              DropdownMenuItem(value: 'task', child: Text('Görev')),
              DropdownMenuItem(value: 'experiment', child: Text('Deney')),
            ],
          ),
          TextField(
            controller: _evidence,
            decoration: const InputDecoration(labelText: 'Kanıt etiketi'),
          ),
          ElevatedButton(
            onPressed: _busy || _selected == null
                ? null
                : () => _perform(
                    'Kanıt eklendi.',
                    () => widget.store.send('attach', {
                      'entryId': _selected,
                      'label': _evidence.text,
                    }),
                  ),
            child: const Text('Kanıt ekle'),
          ),
          ElevatedButton(
            onPressed: _busy
                ? null
                : () => _perform('Yedek yazıldı.', () async {
                    await widget.store.exportTo(widget.backup);
                    return null;
                  }),
            child: const Text('Dışa aktar'),
          ),
          ElevatedButton(
            onPressed: _busy
                ? null
                : () => _perform(
                    'Yedek geri yüklendi.',
                    () => widget.store.restoreFrom(widget.backup),
                  ),
            child: const Text('Yedeği geri yükle'),
          ),
          ElevatedButton(
            onPressed: _busy || _selected == null
                ? null
                : () => setState(() {
                    final local = rows.singleWhere(
                      (row) => row['id'] == _selected,
                    );
                    _conflict = conflictCopies(
                      1,
                      2,
                      local['title'] as String,
                      'Örnek uzak düzenleme',
                    );
                  }),
            child: const Text('Yerel çatışma deneyi'),
          ),
          if (_conflict case final copies?) ...[
            Text('Yerel: ${copies.local}'),
            Text('Uzak: ${copies.remote}'),
          ],
          Semantics(liveRegion: true, child: Text(_status)),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('FieldLab')),
      body: LayoutBuilder(
        builder: (context, bounds) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: bounds.maxWidth >= 600
              ? Row(
                  key: const Key('wide'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: form),
                    Expanded(child: list),
                  ],
                )
              : Column(key: const Key('narrow'), children: [form, list]),
        ),
      ),
    );
  }
}
