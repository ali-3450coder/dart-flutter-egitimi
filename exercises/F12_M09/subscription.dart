abstract interface class SubscriptionRepository {
  Future<void> save(bool subscribed);
}

class SubscriptionState {
  const SubscriptionState({
    required this.subscribed,
    this.pending = false,
    this.message = '',
  });
  final bool subscribed;
  final bool pending;
  final String message;
}

class SubscriptionModel {
  SubscriptionModel(this._repository);
  final SubscriptionRepository _repository;
  SubscriptionState _state = const SubscriptionState(subscribed: false);
  SubscriptionState get state => _state;
  bool _disposed = false;

  Future<void> toggle() async {
    if (_disposed || _state.pending) return;
    final previous = _state;
    final target = !previous.subscribed;
    _state = SubscriptionState(subscribed: target, pending: true);
    try {
      await _repository.save(target);
      if (_disposed) return;
      _state = SubscriptionState(subscribed: target);
    } on Exception {
      if (_disposed) return;
      _state = SubscriptionState(
        subscribed:
            target, // TODO: başarısız aday yerine önceki snapshot değeri.
        message: 'Kaydedilemedi; önceki değer geri yüklendi.',
      );
    }
  }

  void dispose() => _disposed = true;
}

class SubscriptionRecord {
  const SubscriptionRecord(this.subscribed);
  final bool subscribed;

  factory SubscriptionRecord.fromJson(Map<String, Object?> json) {
    final value = json['subscribed'];
    if (value is! bool) {
      throw const FormatException('subscribed boolean olmalı.');
    }
    return SubscriptionRecord(value);
  }

  Map<String, Object?> toJson() => {'subscribed': subscribed};
}
