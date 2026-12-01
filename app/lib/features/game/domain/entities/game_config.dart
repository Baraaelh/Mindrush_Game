import 'category.dart';

/// Settings for one game session. Defaults follow BRD section 7; they will
/// come from Remote Config once Firebase is added.
class GameConfig {
  const GameConfig({
    required this.languageCode,
    this.category,
    this.difficulty,
    this.questionCount = 10,
    this.questionDuration = const Duration(seconds: 15),
    this.revealDuration = const Duration(seconds: 3),
    this.countdownDuration = const Duration(seconds: 3),
  });

  /// Quick Play: all categories, all difficulties.
  const GameConfig.quickPlay({required String languageCode})
    : this(languageCode: languageCode);

  final String languageCode;

  /// `null` means mixed.
  final Category? category;

  /// `null` means mixed.
  final Difficulty? difficulty;
  final int questionCount;
  final Duration questionDuration;
  final Duration revealDuration;
  final Duration countdownDuration;

  /// Stable key for per-mode records such as personal best.
  String get modeKey =>
      '${category?.key ?? 'mixed'}/${difficulty?.key ?? 'mixed'}';
}
