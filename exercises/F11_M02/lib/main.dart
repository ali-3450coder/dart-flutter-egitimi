import 'package:flutter/material.dart';

void main() => runApp(const ControllerApp());

class ControllerApp extends StatelessWidget {
  const ControllerApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    home: Scaffold(body: SafeArea(child: ControllerOwner())),
  );
}

class ControllerOwner extends StatefulWidget {
  const ControllerOwner({super.key});

  @override
  State<ControllerOwner> createState() => _ControllerOwnerState();
}

class _ControllerOwnerState extends State<ControllerOwner> {
  final first = TextEditingController(text: 'Ankara');
  final second = TextEditingController(text: 'İzmir');
  bool useSecond = false;
  bool showEditor = true;

  @override
  void dispose() {
    first.dispose();
    second.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Etkin kaynak: ${useSecond ? 'B' : 'A'}'),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              key: const ValueKey('switch'),
              onPressed: () => setState(() => useSecond = !useSecond),
              child: const Text('Kaynağı değiştir'),
            ),
            TextButton(
              key: const ValueKey('toggle'),
              onPressed: () => setState(() => showEditor = !showEditor),
              child: Text(showEditor ? 'Editörü kaldır' : 'Editörü getir'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (showEditor)
          BorrowedEditor(controller: useSecond ? second : first)
        else
          const Text('Editör yok; kaynak sahibi yaşamaya devam ediyor.'),
      ],
    ),
  );
}

class BorrowedEditor extends StatefulWidget {
  const BorrowedEditor({required this.controller, super.key});

  final TextEditingController controller;

  @override
  State<BorrowedEditor> createState() => _BorrowedEditorState();
}

class _BorrowedEditorState extends State<BorrowedEditor> {
  String observedText = '';
  int cursor = -1;
  int userChanges = 0;

  void readSnapshot() {
    observedText = widget.controller.text;
    cursor = widget.controller.selection.baseOffset;
  }

  void observeEditing() => setState(readSnapshot);

  @override
  void initState() {
    super.initState();
    readSnapshot();
    widget.controller.addListener(observeEditing);
  }

  @override
  void didUpdateWidget(covariant BorrowedEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      // Öğrenci: Önce eski kaynaktaki aboneliği bırak.
      // Öğrenci: Yeni kaynağı dinlemeye başla.
      // Öğrenci: Yeni kaynağın ilk görünümünü oku.
    }
  }

  void loadDraft() {
    const draft = 'Yeni taslak';
    widget.controller.value = TextEditingValue(
      text: draft,
      selection: TextSelection.collapsed(offset: draft.length),
    );
  }

  @override
  void dispose() {
    widget.controller.removeListener(observeEditing);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        key: const ValueKey('editor'),
        controller: widget.controller,
        decoration: const InputDecoration(labelText: 'Şehir taslağı'),
        onChanged: (text) => setState(() => userChanges++),
      ),
      Text('Dinlenen metin: $observedText'),
      Text('İmleç UTF-16 konumu: $cursor'),
      Text('Kullanıcı değişimi: $userChanges'),
      const SizedBox(height: 16),
      FilledButton(
        key: const ValueKey('load'),
        onPressed: loadDraft,
        child: const Text('Taslağı yükle'),
      ),
    ],
  );
}
