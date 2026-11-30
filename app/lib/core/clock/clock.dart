/// Source of the current time. Domain logic never calls `DateTime.now()`
/// directly, so timers and deadlines are testable and can follow the server.
abstract interface class Clock {
  DateTime now();
}

/// Device clock.
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}

/// Device clock corrected by a measured offset to the backend clock.
///
/// Countdown rendering uses this so every player sees the same deadline even
/// when device clocks drift. The offset is updated from server timestamps
/// (BRD 10.5 step 6); a sample with lower round-trip time is more accurate,
/// so the best sample wins.
final class ServerSyncedClock implements Clock {
  ServerSyncedClock([this._device = const SystemClock()]);

  final Clock _device;
  Duration _offset = Duration.zero;
  Duration? _bestRoundTrip;

  Duration get offset => _offset;

  /// Records one sync sample.
  ///
  /// [sentAt] and [receivedAt] are device times around the request;
  /// [serverTime] is the timestamp the backend returned.
  void addSample({
    required DateTime sentAt,
    required DateTime receivedAt,
    required DateTime serverTime,
  }) {
    final roundTrip = receivedAt.difference(sentAt);
    if (roundTrip.isNegative) return;
    if (_bestRoundTrip != null && roundTrip > _bestRoundTrip!) return;
    _bestRoundTrip = roundTrip;
    final midpoint = sentAt.add(roundTrip ~/ 2);
    _offset = serverTime.difference(midpoint);
  }

  @override
  DateTime now() => _device.now().add(_offset);
}

/// Manually controlled clock for tests.
final class FakeClock implements Clock {
  FakeClock(this._now);

  DateTime _now;

  void advance(Duration by) => _now = _now.add(by);
  void set(DateTime to) => _now = to;

  @override
  DateTime now() => _now;
}
