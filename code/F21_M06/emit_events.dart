import 'dart:convert';
import 'dart:io';

/// emit_events.py ile aynı sabit izin listeleri: yalnız bu olay türü ve
/// bu iki sonuç değeri kayda taşınır. Diğer tüm alanlar (e-posta, token,
/// not, serbest metin) okunur ama hiçbir zaman çıktıya yazılmaz.
const allowedEvents = {'document_read'};
const allowedOutcomes = {'allowed', 'denied'};

void main() {
  final events = jsonDecode(File('events.json').readAsStringSync()) as List<dynamic>;
  for (final raw in events) {
    final event = raw as Map<String, dynamic>;
    final eventType = event['event'] as String?;
    final outcome = event['outcome'] as String?;
    if (eventType == null || !allowedEvents.contains(eventType)) continue;
    if (outcome == null || !allowedOutcomes.contains(outcome)) continue;
    print(jsonEncode({'event': eventType, 'outcome': outcome}));
  }
}
