import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/errors/failure.dart';
import 'package:mindrush/core/errors/result.dart';

void main() {
  group('Result', () {
    test('Ok exposes value and maps', () {
      const Result<int> r = Ok(2);
      expect(r.isOk, isTrue);
      expect(r.valueOrNull, 2);
      expect(r.failureOrNull, isNull);
      expect(r.map((v) => v * 10).valueOrNull, 20);
    });

    test('Err keeps failure through map', () {
      const Result<int> r = Err(NetworkFailure());
      final mapped = r.map((v) => v * 10);
      expect(mapped.isOk, isFalse);
      expect(mapped.failureOrNull, isA<NetworkFailure>());
    });

    test('fold picks the matching branch', () {
      const Result<int> ok = Ok(1);
      const Result<int> err = Err(RejectedFailure('room-full'));
      expect(ok.fold((v) => 'ok $v', (_) => 'err'), 'ok 1');
      expect(
        err.fold((_) => 'ok', (f) => (f as RejectedFailure).code),
        'room-full',
      );
    });

    test('guard converts thrown errors to UnexpectedFailure', () async {
      final ok = await Result.guard(() async => 5);
      final err = await Result.guard<int>(() async => throw StateError('x'));
      expect(ok.valueOrNull, 5);
      final failure = err.failureOrNull;
      expect(failure, isA<UnexpectedFailure>());
      expect((failure! as UnexpectedFailure).cause, isA<StateError>());
    });
  });
}
