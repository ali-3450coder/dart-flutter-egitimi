typedef Draft = ({int revision, String text});
typedef SyncResult = ({String state, Draft local, Draft? remote});

SyncResult synchronize(
  Draft local,
  int baseRevision,
  Draft? Function() readRemote,
  int maxAttempts,
) {
  if (maxAttempts < 1) throw ArgumentError('Deneme sınırı pozitif olmalı.');
  for (var count = 0; count < maxAttempts; count++) {
    final remote = readRemote();
    if (remote == null) continue;
    if (remote.revision != baseRevision) {
      return (state: 'conflict', local: local, remote: remote);
    }
    return (state: 'ready', local: local, remote: remote);
  }
  return (state: 'offline', local: local, remote: null);
}

void main() {
  final result = synchronize(
    (revision: 2, text: 'Yerel ölçüm'),
    1,
    () => (revision: 2, text: 'Uzak ölçüm'),
    2,
  );
  print(result.state);
  print(result.local.text);
  print(result.remote!.text);
}
