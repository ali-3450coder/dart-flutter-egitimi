import 'package:flutter/material.dart';

void main() => runApp(const RestorationLab());

class RestorationLab extends StatelessWidget {
  const RestorationLab({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      restorationScopeId: 'restoration_lab',
      home: DraftPage(),
    );
  }
}

class DraftPage extends StatefulWidget {
  const DraftPage({super.key});

  @override
  State<DraftPage> createState() => _DraftPageState();
}

class _DraftPageState extends State<DraftPage> with RestorationMixin {
  final RestorableInt _draftCount = RestorableInt(0);
  int _sessionCount = 0;
  bool _isReviewed = false;

  @override
  String? get restorationId => 'draft_page';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_draftCount, 'draft_count');
  }

  @override
  void dispose() {
    _draftCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Taslak laboratuvarı')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Taslak adedi: ${_draftCount.value}'),
            Text('Oturum adedi: $_sessionCount'),
            SwitchListTile(
              title: const Text('Taslak incelendi'),
              value: _isReviewed,
              onChanged: (checked) => setState(() => _isReviewed = checked),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  _draftCount.value++;
                  _sessionCount++;
                });
              },
              child: const Text('Bir adet ekle'),
            ),
          ],
        ),
      ),
    );
  }
}
