int accessStatus(
  String? token,
  String requestedOwner,
  Map<String, ({String user, DateTime expiresAt})> sessions,
  DateTime now,
) {
  final session = sessions[token];
  if (session == null || !now.isBefore(session.expiresAt)) return 401;
  if (session.user != requestedOwner) return 403;
  return 200;
}
