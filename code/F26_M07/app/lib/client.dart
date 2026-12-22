import 'dart:convert';
import 'dart:io';

import 'policy.dart';

typedef SentinelResult = ({String title, List<String> sources});

class SentinelClient {
  const SentinelClient(this.endpoint, this.session);
  final Uri endpoint;
  final String session;

  Future<SentinelResult?> read() async {
    final client = HttpClient();
    try {
      for (var attempt = 0; attempt < 2; attempt++) {
        final request = await client.getUrl(endpoint);
        request.headers.set('x-demo-session', session);
        final response = await request.close();
        final body = await utf8.decoder.bind(response).join();
        if (response.statusCode == 503) continue;
        if (response.statusCode != 200) return null;
        final Object? value = jsonDecode(body);
        if (value is! Map<String, dynamic>) return null;
        final title = value['title'];
        final events = value['events'];
        final sources = value['sources'];
        if (title is! String ||
            title.trim().isEmpty ||
            events is! List ||
            sources is! List ||
            events.any((id) => id is! String) ||
            sources.any((id) => id is! String)) {
          return null;
        }
        final checked = visibleSources(
          sources.cast<String>(),
          events.cast<String>().toSet(),
        );
        return checked == null ? null : (title: title, sources: checked);
      }
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
