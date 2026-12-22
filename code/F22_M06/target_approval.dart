bool mayDelete(Object? suggestion, Set<String> approvedTargets) {
  if (suggestion is! Map<String, Object?>) return false;
  final action = suggestion['action'];
  final targetId = suggestion['targetId'];
  if (action != 'delete' || targetId is! String) return false;
  return approvedTargets.contains(targetId);
}

void main() {
  const approved = {'kayit-1'};
  final allowedTarget = mayDelete({
    'action': 'delete',
    'targetId': 'kayit-1',
  }, approved);
  final otherTarget = mayDelete({
    'action': 'delete',
    'targetId': 'kayit-2',
  }, approved);
  print('Onaylı hedef: $allowedTarget');
  print('Onaysız hedef: $otherTarget');
}
