import 'dart:math';

/// Display-name rules shared by the UI and mirrored in firestore.rules:
/// 3-16 characters; letters (any script, including Arabic), digits, spaces;
/// no leading or trailing spaces.
abstract final class DisplayName {
  static const minLength = 3;
  static const maxLength = 16;

  static final _allowed = RegExp(r'^[\p{L}\p{M}\p{N} ]+$', unicode: true);

  /// Trims and collapses repeated spaces.
  static String normalize(String input) =>
      input.trim().replaceAll(RegExp(' {2,}'), ' ');

  static bool isValid(String value) {
    final length = value.runes.length;
    return value == normalize(value) &&
        length >= minLength &&
        length <= maxLength &&
        _allowed.hasMatch(value);
  }

  /// Default name for new accounts, e.g. "Player 4821" or "لاعب 4821".
  static String generated([Random? random, String prefix = 'Player']) =>
      '$prefix ${1000 + (random ?? Random()).nextInt(9000)}';

  /// Best default from a provider name (Google), or a generated one using
  /// [prefix] (localized "Player").
  static String fromProvider(
    String? name, [
    Random? random,
    String prefix = 'Player',
  ]) {
    if (name == null) return generated(random, prefix);
    final cleaned = normalize(
      name.replaceAll(RegExp(r'[^\p{L}\p{M}\p{N} ]', unicode: true), ''),
    );
    final cut = cleaned.runes.length > maxLength
        ? normalize(String.fromCharCodes(cleaned.runes.take(maxLength)))
        : cleaned;
    return isValid(cut) ? cut : generated(random, prefix);
  }
}
