import 'dart:async';

/// Base type for in-app domain events (e.g. answer resolved, level up).
///
/// Events let side effects (sound, haptics, analytics) react to game moments
/// without controllers calling each service directly. Concrete events are
/// added with the features that emit them (M2+).
abstract class DomainEvent {
  const DomainEvent();
}

/// Synchronous broadcast bus for [DomainEvent]s.
class EventBus {
  final _controller = StreamController<DomainEvent>.broadcast(sync: true);

  void emit(DomainEvent event) => _controller.add(event);

  /// Stream of events of type [E] only.
  Stream<E> on<E extends DomainEvent>() =>
      _controller.stream.where((e) => e is E).cast<E>();

  Future<void> dispose() => _controller.close();
}
