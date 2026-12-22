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
  final _filePath = TextEditingController();
  Map<String, dynamic> _data = const {
    'entries': [],
    'evidence': [],
    'files': [],
  };
  String _kind = 'note';
  String? _selected;
  String _status = '';
  bool _busy = false;
  ({String id, String local, String remote})? _conflict;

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
    _filePath.dispose();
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

  void _resolve(
    ({String id, String local, String remote}) copies,
    String chosen,
  ) {
    _perform('Çatışma kararı kaydedildi.', () async {
      final data = await widget.store.send('resolve', {
        'id': copies.id,
        'shown': copies.local,
        'chosen': chosen,
      });
      if (mounted) setState(() => _conflict = null);
      return data;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rows = (_data['entries'] as List).cast<Map<String, dynamic>>();
    final evidence = (_data['evidence'] as List).cast<Map<String, dynamic>>();
    final files = (_data['files'] as List? ?? []).cast<Map<String, dynamic>>();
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
        for (final file in files.where((row) => row['entryId'] == _selected))
          ListTile(
            title: Text(file['name'] as String),
            subtitle: Text('${file['bytes']} bayt'),
            trailing: Wrap(
              children: [
                IconButton(
                  tooltip: 'Dosyanın kopyasını kaydet',
                  icon: const Icon(Icons.download),
                  onPressed: _busy
                      ? null
                      : () => _perform('Dosya kaydedildi.', () async {
                          final path = _filePath.text.trim();
                          if (path.isEmpty)
                            throw const FormatException('Hedef yol gerekli.');
                          await widget.store.saveFile(
                            file['entryId'] as String,
                            file['id'] as int,
                            File(path),
                          );
                          return null;
                        }),
                ),
                IconButton(
                  tooltip: 'Kanıt dosyasını kaldır',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _busy
                      ? null
                      : () => _perform(
                          'Dosya kaldırıldı.',
                          () => widget.store.send('remove-file', {
                            'id': file['id'],
                            'entryId': file['entryId'],
                          }),
                        ),
                ),
              ],
            ),
          ),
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
          TextField(
            controller: _filePath,
            decoration: const InputDecoration(
              labelText: 'Dosya yolu (kaynak veya yeni hedef)',
            ),
          ),
          ElevatedButton(
            onPressed: _busy || _selected == null
                ? null
                : () => _perform(
                    'Dosya eklendi.',
                    () => widget.store.attachFile(
                      _selected!,
                      File(_filePath.text.trim()),
                    ),
                  ),
            child: const Text('Kanıt dosyası ekle'),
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
                    final copies = conflictCopies(
                      1,
                      2,
                      local['title'] as String,
                      'Örnek uzak düzenleme',
                    );
                    if (copies != null) {
                      _conflict = (
                        id: local['id'] as String,
                        local: copies.local,
                        remote: copies.remote,
                      );
                    }
                  }),
            child: const Text('Yerel çatışma deneyi'),
          ),
          if (_conflict case final copies?) ...[
            Text('Yerel: ${copies.local}'),
            Text('Uzak: ${copies.remote}'),
            ElevatedButton(
              onPressed: _busy ? null : () => _resolve(copies, copies.local),
              child: const Text('Yerel sürümü tut'),
            ),
            ElevatedButton(
              onPressed: _busy ? null : () => _resolve(copies, copies.remote),
              child: const Text('Örnek uzak sürümü uygula'),
            ),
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
