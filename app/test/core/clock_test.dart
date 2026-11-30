import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/clock/clock.dart';

void main() {
  final t0 = DateTime.utc(2026, 1, 1, 12);

  test('FakeClock advances and sets', () {
    final clock = FakeClock(t0)..advance(const Duration(seconds: 3));
    expect(clock.now(), t0.add(const Duration(seconds: 3)));
    clock.set(t0);
    expect(clock.now(), t0);
  });

  group('ServerSyncedClock', () {
    test('applies offset measured at the round-trip midpoint', () {
      final device = FakeClock(t0);
      final clock = ServerSyncedClock(device)
        ..addSample(
          sentAt: t0,
          receivedAt: t0.add(const Duration(milliseconds: 200)),
          // Server is 5 s ahead of the device at the midpoint (t0 + 100 ms).
          serverTime: t0.add(const Duration(seconds: 5, milliseconds: 100)),
        );
      expect(clock.offset, const Duration(seconds: 5));
      expect(clock.now(), t0.add(const Duration(seconds: 5)));
    });

    test('keeps the sample with the lowest round-trip time', () {
      final clock = ServerSyncedClock(FakeClock(t0))
        ..addSample(
          sentAt: t0,
          receivedAt: t0.add(const Duration(milliseconds: 100)),
          serverTime: t0.add(const Duration(seconds: 2, milliseconds: 50)),
        )
        // Slower, less accurate sample: ignored.
        ..addSample(
          sentAt: t0,
          receivedAt: t0.add(const Duration(seconds: 1)),
          serverTime: t0.add(const Duration(seconds: 9)),
        );
      expect(clock.offset, const Duration(seconds: 2));
    });

    test('ignores samples with negative round trip', () {
      final clock = ServerSyncedClock(FakeClock(t0))
        ..addSample(
          sentAt: t0,
          receivedAt: t0.subtract(const Duration(seconds: 1)),
          serverTime: t0.add(const Duration(hours: 1)),
        );
      expect(clock.offset, Duration.zero);
    });
  });
}
