typedef Snapshot = ({String chain, String block, int observedAt});

String classify(Snapshot cached, String expected, Set<String> active, int now) {
  if (cached.chain != expected) return 'wrong-chain';
  if (!active.contains(cached.block)) return 'orphaned';
  if (cached.observedAt < 0 || cached.observedAt > now) return 'invalid-time';
  return now - cached.observedAt > 10 ? 'stale' : 'fresh';
}

void main() {
  const cached = (chain: 'a', block: 'b', observedAt: 10);
  print(classify(cached, 'a', {'a', 'b', 'c'}, 20));
  print(classify(cached, 'a', {'a', 'b', 'c'}, 21));
  print(classify(cached, 'a', {'a', 'x', 'y'}, 21));
}
