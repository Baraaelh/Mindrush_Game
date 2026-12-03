/// Backend settings shared by the app's Firebase calls.
abstract final class BackendConfig {
  /// Must match REGION in functions/src/config.ts.
  static const functionsRegion = 'europe-west1';

  /// `flutter run --dart-define=USE_EMULATORS=true` talks to the local
  /// Firebase emulators instead of the real project.
  static const useEmulators = bool.fromEnvironment('USE_EMULATORS');

  /// Host of the emulators. Android emulators reach the computer at 10.0.2.2.
  static const emulatorHost = String.fromEnvironment(
    'EMULATOR_HOST',
    defaultValue: 'localhost',
  );
}
