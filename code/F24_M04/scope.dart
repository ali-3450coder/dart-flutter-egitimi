import 'policy.dart';

/// `accessStatus` ile aynı 401/403/200 sırasını korur, ayrıca yazma
/// isteklerinde (`GET` dışı yöntem) oturumun `write` kapsamını taşımasını
/// zorunlu kılar. Salt okunur bir oturumla sahiplik eşleşse de yazma
/// isteği 403 ile reddedilir.
int accessStatusWithScope(
  String? token,
  String requestedOwner,
  String method,
  Map<String, ({String user, DateTime expiresAt, Set<String> scopes})> sessions,
  DateTime now,
) {
  final session = sessions[token];
  if (session == null || !now.isBefore(session.expiresAt)) return 401;
  if (session.user != requestedOwner) return 403;
  if (method != 'GET' && !session.scopes.contains('write')) return 403;
  return 200;
}

void main() {
  final now = DateTime.utc(2026);
  final sessions = {
    'demo-read': (
      user: 'a',
      expiresAt: now.add(const Duration(minutes: 1)),
      scopes: <String>{'read'},
    ),
    'demo-write': (
      user: 'a',
      expiresAt: now.add(const Duration(minutes: 1)),
      scopes: <String>{'read', 'write'},
    ),
  };
  for (final (token, method) in [
    ('demo-read', 'GET'),
    ('demo-read', 'POST'),
    ('demo-write', 'POST'),
  ]) {
    final plain = accessStatus(
      token,
      'a',
      sessions.map(
        (k, v) => MapEntry(k, (user: v.user, expiresAt: v.expiresAt)),
      ),
      now,
    );
    final scoped = accessStatusWithScope(token, 'a', method, sessions, now);
    print('$method $token -> plain=$plain scoped=$scoped');
  }
}
