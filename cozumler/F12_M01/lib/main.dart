import 'package:flutter/material.dart';

void main() => runApp(const StateLab());

class StateLab extends StatefulWidget {
  const StateLab({super.key});

  @override
  State<StateLab> createState() => _StateLabState();
}

class _StateLabState extends State<StateLab> {
  bool _favorite = false;
  bool _showDetails = true;

  void _toggleFavorite() {
    setState(() {
      _favorite = !_favorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('State sahipliği')),
        body: Column(
          children: [
            Text('Favori adedi: ${_favorite ? 1 : 0}'),
            TextButton(
              onPressed: () => setState(() => _favorite = false),
              child: const Text('Tüm favorileri temizle'),
            ),
            TextButton(
              onPressed: _toggleFavorite,
              child: Text(_favorite ? 'Favoriden çıkar' : 'Favoriye ekle'),
            ),
            TextButton(
              onPressed: () => setState(() => _showDetails = !_showDetails),
              child: Text(_showDetails ? 'Detayı kaldır' : 'Detayı kur'),
            ),
            if (_showDetails)
              DetailPanel(
                favorite: _favorite,
                onToggleFavorite: _toggleFavorite,
              ),
          ],
        ),
      ),
    );
  }
}

class DetailPanel extends StatefulWidget {
  const DetailPanel({
    super.key,
    required this.favorite,
    required this.onToggleFavorite,
  });

  final bool favorite;
  final VoidCallback onToggleFavorite;

  @override
  State<DetailPanel> createState() => _DetailPanelState();
}

class _DetailPanelState extends State<DetailPanel> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(widget.favorite ? 'Detay: favori' : 'Detay: normal'),
        TextButton(
          onPressed: widget.onToggleFavorite,
          child: const Text('Detaydan değiştir'),
        ),
        TextButton(
          onPressed: () => setState(() => _expanded = !_expanded),
          child: const Text('Açıklamayı aç/kapat'),
        ),
        if (_expanded) const Text('Bu açıklama yalnız detaya aittir.'),
      ],
    );
  }
}
