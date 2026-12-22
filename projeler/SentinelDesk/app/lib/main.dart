import 'package:flutter/material.dart';

import 'summary.dart';
import 'product_view.dart';

void main() {
  if (const String.fromEnvironment('SUMMARY_URL').isEmpty) {
    runApp(const ProductApp());
    return;
  }
  final endpoint = Uri.tryParse(const String.fromEnvironment('SUMMARY_URL'));
  runApp(
    SummaryApp(
      load: () {
        if (endpoint == null) {
          return Future.error(const FormatException('Missing endpoint'));
        }
        return fetchSummary(endpoint);
      },
    ),
  );
}

class SummaryApp extends StatefulWidget {
  const SummaryApp({super.key, required this.load});

  final Future<Summary> Function() load;

  @override
  State<SummaryApp> createState() => _SummaryAppState();
}

class _SummaryAppState extends State<SummaryApp> {
  late Future<Summary> summary = widget.load();

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: const Text('Sentinel Desk')),
      body: FutureBuilder(
        future: summary,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data;
          if (data == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Özet alınamadı.'),
                  FilledButton(
                    onPressed: () {
                      final next = widget.load();
                      setState(() {
                        summary = next;
                      });
                    },
                    child: const Text('Tekrar dene'),
                  ),
                ],
              ),
            );
          }
          return ListView(
            children: [
              const ListTile(title: Text('Yerel LogScope özeti')),
              for (final entry in {...data.counts, ...data.levels}.entries)
                ListTile(
                  title: Text(entry.key),
                  trailing: Text('${entry.value}'),
                ),
            ],
          );
        },
      ),
    ),
  );
}
