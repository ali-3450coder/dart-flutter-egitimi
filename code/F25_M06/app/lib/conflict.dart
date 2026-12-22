({String local, String remote})? conflictCopies(
  int baseRevision,
  int remoteRevision,
  String local,
  String remote,
) {
  return baseRevision == remoteRevision ? null : (local: local, remote: remote);
}
