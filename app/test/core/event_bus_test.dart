import 'package:flutter_test/flutter_test.dart';
import 'package:mindrush/core/events/domain_event.dart';

class _A extends DomainEvent {
  const _A();
}

class _B extends DomainEvent {
  const _B();
}

void main() {
  test('on<E>() only delivers events of that type', () async {
    final bus = EventBus();
    final received = <DomainEvent>[];
    final sub = bus.on<_A>().listen(received.add);

    bus
      ..emit(const _A())
      ..emit(const _B())
      ..emit(const _A());

    expect(received, hasLength(2));
    expect(received, everyElement(isA<_A>()));
    await sub.cancel();
    await bus.dispose();
  });
}
