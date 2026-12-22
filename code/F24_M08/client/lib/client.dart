import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

class HealthClient extends ChangeNotifier {
  String status = 'idle';

  Future<void> check(Uri uri, String requestId) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(uri);
      request.headers.set('x-request-id', requestId);
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      status =
          response.statusCode == 200 &&
              response.headers.value('x-request-id') == requestId &&
              body == 'ready'
          ? 'ready'
          : 'rejected';
      notifyListeners();
    } finally {
      client.close(force: true);
    }
  }
}
