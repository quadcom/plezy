class FutureCoalescer<T> {
  Future<T>? _inFlight;

  Future<T> run(Future<T> Function() create) {
    final existing = _inFlight;
    if (existing != null) return existing;

    late final Future<T> future;
    future = create().whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
    _inFlight = future;
    return future;
  }

  /// Detach the in-flight future (it keeps running, but the next [run]
  /// starts fresh instead of joining it). The identical-guard above keeps
  /// the detached future's completion from clearing a newer slot.
  void reset() {
    _inFlight = null;
  }
}

/// Keyed [FutureCoalescer]: one in-flight future per key.
class KeyedFutureCoalescer<K, T> {
  final Map<K, Future<T>> _inFlight = {};

  Future<T> run(K key, Future<T> Function() create) {
    final existing = _inFlight[key];
    if (existing != null) return existing;

    late final Future<T> future;
    future = create().whenComplete(() {
      if (identical(_inFlight[key], future)) _inFlight.remove(key);
    });
    _inFlight[key] = future;
    return future;
  }

  /// Detach every in-flight future — the keyed form of [FutureCoalescer.reset].
  void clear() {
    _inFlight.clear();
  }
}
