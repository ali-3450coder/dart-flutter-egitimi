import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const permissionChannel = MethodChannel('permission_lab');

void main() => runApp(const MaterialApp(home: PermissionPage()));

class PermissionPage extends StatefulWidget {
  const PermissionPage({super.key});

  @override
  State<PermissionPage> createState() => _PermissionPageState();
}

class _PermissionPageState extends State<PermissionPage>
    with WidgetsBindingObserver {
  String? status;
  bool busy = false;
  bool error = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    updatePermission('status');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !busy) {
      updatePermission('status');
    }
  }

  Future<void> updatePermission(String action) async {
    setState(() {
      busy = true;
      error = false;
    });
    try {
      final result = await permissionChannel.invokeMethod<String>(action);
      if (mounted && result != null) {
        setState(() => status = result);
      }
    } on PlatformException {
      if (mounted) setState(() => error = true);
    } on MissingPluginException {
      if (mounted) setState(() => error = true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final message = switch (status) {
      'allowed' => 'Bildirim izni açık.',
      'rationale' => 'Bildirimler yaklaşan hatırlatmaları gösterebilir.',
      'settings' => 'Bildirim iznini sistem ayarlarından yönetebilirsin.',
      'ask' => 'Bildirim izni henüz açık değil.',
      _ => 'Bildirim durumu okunuyor.',
    };
    final (action, label) = switch (status) {
      'ask' => ('request', 'Bildirim izni iste'),
      'rationale' => ('request', 'Yeniden iste'),
      'settings' => ('settings', 'Bildirim ayarlarını aç'),
      _ => ('status', 'Durumu yenile'),
    };
    return Scaffold(
      appBar: AppBar(title: const Text('İzin laboratuvarı')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Yerel hatırlatmalar'),
          Text(error ? 'Android izin durumu alınamadı.' : message),
          FilledButton(
            onPressed: busy ? null : () => updatePermission(action),
            child: Text(label),
          ),
          if (status == 'settings')
            OutlinedButton(
              onPressed: busy ? null : () => updatePermission('status'),
              child: const Text('İzni tekrar denetle'),
            ),
          TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => const AlertDialog(
                content: Text('Yerel hatırlatmalar izin olmadan da açık.'),
              ),
            ),
            child: const Text('Hatırlatmaları aç'),
          ),
        ],
      ),
    );
  }
}
