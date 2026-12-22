import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: ArchivePage()));

class ArchivePage extends StatelessWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        key: const ValueKey('archive_scroll'),
        slivers: [
          const SliverAppBar(
            pinned: false,
            expandedHeight: 192,
            backgroundColor: Color(0xFF23406A),
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            title: Text('Kayıt arşivi'),
            flexibleSpace: FlexibleSpaceBar(
              background: ColoredBox(
                color: Color(0xFF008F83),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Son 80 kayıt',
                      style: TextStyle(color: Colors.white, fontSize: 24),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverList.builder(
            itemCount: 80,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text('Kayıt ${index + 1}'),
                subtitle: const Text('Arşiv kaydı'),
              );
            },
          ),
        ],
      ),
    );
  }
}
