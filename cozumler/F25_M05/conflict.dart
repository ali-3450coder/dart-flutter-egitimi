bool hasConflict(int baseRevision, int? remoteRevision) {
  return remoteRevision != null && remoteRevision != baseRevision;
}
