/// Typed failures that can cross layer boundaries.
///
/// Presentation maps each case to an actionable, localized message. New
/// cases are added per feature as milestones introduce them (rooms, auth...).
sealed class Failure {
  const Failure();
}

/// No connection, timeout, or backend unreachable.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// The user's session is missing or expired.
final class UnauthenticatedFailure extends Failure {
  const UnauthenticatedFailure();
}

/// The backend rejected the request as invalid for the current state.
final class RejectedFailure extends Failure {
  const RejectedFailure(this.code);

  /// Stable machine-readable reason, e.g. `room-full`, `late-submission`.
  final String code;
}

/// Anything unexpected. Carries the cause for logging (Crashlytics), never
/// for display.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(this.cause, [this.stackTrace]);

  final Object cause;
  final StackTrace? stackTrace;
}
