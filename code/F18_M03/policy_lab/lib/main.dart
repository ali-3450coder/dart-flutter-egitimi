import 'package:flutter/material.dart';

import 'request_stub.dart' if (dart.library.js_interop) 'request_web.dart';

String credentialMode(bool withCookie) => withCookie ? 'include' : 'omit';

void main() => runApp(const MaterialApp(home: PolicyLab()));

class PolicyLab extends StatefulWidget {
  const PolicyLab({super.key});

  @override
  State<PolicyLab> createState() => _PolicyLabState();
}

class _PolicyLabState extends State<PolicyLab> {
  String _result = 'Hazir';

  Future<void> _check(String key, {bool withCookie = false}) async {
    final result = await readFixture(key, credentialMode(withCookie));
    if (mounted) setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tarayici guven siniri')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_result),
          FilledButton(
            onPressed: () => _check('allow'),
            child: const Text('Izinli okuma'),
          ),
          FilledButton(
            onPressed: () => _check('cors'),
            child: const Text('CORS kontrolu'),
          ),
          FilledButton(
            onPressed: () => _check('csp'),
            child: const Text('CSP kontrolu'),
          ),
          FilledButton(
            onPressed: () => _check('set', withCookie: true),
            child: const Text('Demo cerez olustur'),
          ),
          FilledButton(
            onPressed: () => _check('check', withCookie: true),
            child: const Text('Cerezli istek'),
          ),
          FilledButton(
            onPressed: () => _check('check'),
            child: const Text('Cerezsiz istek'),
          ),
        ],
      ),
    ),
  );
}
