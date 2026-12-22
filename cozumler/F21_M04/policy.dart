enum Action { read, edit }

enum Decision { allowed, denied }

class ServerPolicy {
  final Map<String, String> _owners;

  ServerPolicy(Map<String, String> owners) : _owners = Map.unmodifiable(owners);

  final Set<String> _editors = const {'ada'};

  Decision decide(String? verifiedUserId, String documentId, Action action) {
    final ownerId = _owners[documentId];
    if (verifiedUserId == null || ownerId == null) return Decision.denied;
    if (action == Action.read && verifiedUserId == ownerId) {
      return Decision.allowed;
    }
    if (action == Action.edit &&
        verifiedUserId == ownerId &&
        _editors.contains(verifiedUserId)) {
      return Decision.allowed;
    }
    return Decision.denied;
  }
}
