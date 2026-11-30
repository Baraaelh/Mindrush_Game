import '../ui/material.dart';

/// Font families bundled in assets/fonts.
abstract final class MrFonts {
  static const display = 'Sora';
  static const sans = 'IBM Plex Sans';
  static const arabic = 'IBM Plex Sans Arabic';
}

/// Text styles from the design system.
///
/// Two sets exist: Latin (Sora display + IBM Plex Sans) and Arabic
/// (IBM Plex Sans Arabic with taller line heights). The theme picks the set
/// from the active locale, so widgets always read `context.mrText.question`
/// and never branch on language themselves.
@immutable
class MrTypography extends ThemeExtension<MrTypography> {
  const MrTypography({
    required this.displayXl,
    required this.displayLg,
    required this.titleLg,
    required this.titleMd,
    required this.question,
    required this.answer,
    required this.body,
    required this.label,
    required this.overline,
    required this.caption,
    required this.numeric,
    required this.button,
  });

  final TextStyle displayXl;
  final TextStyle displayLg;
  final TextStyle titleLg;
  final TextStyle titleMd;
  final TextStyle question;
  final TextStyle answer;
  final TextStyle body;
  final TextStyle label;
  final TextStyle overline;
  final TextStyle caption;

  /// Scores, timer digits, ranks. Always Latin digits with tabular figures.
  final TextStyle numeric;
  final TextStyle button;

  static TextStyle _s(
    String family,
    double size,
    double lineHeight,
    int weight, {
    double letterSpacingEm = 0,
    bool tabular = false,
  }) {
    return TextStyle(
      fontFamily: family,
      // Mixed-script text (an Arabic name in the English UI, Latin digits in
      // Arabic) falls back to the font that has the glyphs.
      fontFamilyFallback: family == MrFonts.arabic
          ? const [MrFonts.sans]
          : const [MrFonts.arabic],
      fontSize: size,
      height: lineHeight / size,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      // Variable fonts (Sora, IBM Plex Sans) need the weight axis set
      // explicitly; static fonts ignore this.
      fontVariations: [FontVariation('wght', weight.toDouble())],
      letterSpacing: letterSpacingEm * size,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  static final latin = MrTypography(
    displayXl: _s(MrFonts.display, 40, 44, 700, letterSpacingEm: -0.02),
    displayLg: _s(MrFonts.display, 32, 38, 700, letterSpacingEm: -0.01),
    titleLg: _s(MrFonts.display, 24, 30, 700),
    titleMd: _s(MrFonts.display, 18, 24, 600),
    question: _s(MrFonts.sans, 22, 30, 600),
    answer: _s(MrFonts.sans, 17, 24, 500),
    body: _s(MrFonts.sans, 15, 22, 400),
    label: _s(MrFonts.sans, 13, 18, 600, letterSpacingEm: 0.01),
    overline: _s(MrFonts.sans, 12, 16, 600, letterSpacingEm: 0.08),
    caption: _s(MrFonts.sans, 12, 16, 400),
    numeric: _s(MrFonts.display, 28, 32, 700, tabular: true),
    button: _s(MrFonts.display, 16, 20, 600),
  );

  static final arabic = MrTypography(
    displayXl: _s(MrFonts.arabic, 40, 56, 700),
    displayLg: _s(MrFonts.arabic, 32, 46, 700),
    titleLg: _s(MrFonts.arabic, 24, 36, 700),
    titleMd: _s(MrFonts.arabic, 18, 28, 600),
    question: _s(MrFonts.arabic, 22, 36, 600),
    answer: _s(MrFonts.arabic, 17, 28, 500),
    body: _s(MrFonts.arabic, 15, 26, 400),
    label: _s(MrFonts.arabic, 13, 20, 600),
    // Arabic has no letter case; overline keeps size and weight only.
    overline: _s(MrFonts.arabic, 12, 18, 600),
    caption: _s(MrFonts.arabic, 12, 18, 500),
    numeric: _s(MrFonts.display, 28, 32, 700, tabular: true),
    button: _s(MrFonts.arabic, 16, 22, 700),
  );

  @override
  MrTypography copyWith({
    TextStyle? displayXl,
    TextStyle? displayLg,
    TextStyle? titleLg,
    TextStyle? titleMd,
    TextStyle? question,
    TextStyle? answer,
    TextStyle? body,
    TextStyle? label,
    TextStyle? overline,
    TextStyle? caption,
    TextStyle? numeric,
    TextStyle? button,
  }) {
    return MrTypography(
      displayXl: displayXl ?? this.displayXl,
      displayLg: displayLg ?? this.displayLg,
      titleLg: titleLg ?? this.titleLg,
      titleMd: titleMd ?? this.titleMd,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      body: body ?? this.body,
      label: label ?? this.label,
      overline: overline ?? this.overline,
      caption: caption ?? this.caption,
      numeric: numeric ?? this.numeric,
      button: button ?? this.button,
    );
  }

  @override
  MrTypography lerp(MrTypography? other, double t) {
    if (other == null) return this;
    TextStyle l(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return MrTypography(
      displayXl: l(displayXl, other.displayXl),
      displayLg: l(displayLg, other.displayLg),
      titleLg: l(titleLg, other.titleLg),
      titleMd: l(titleMd, other.titleMd),
      question: l(question, other.question),
      answer: l(answer, other.answer),
      body: l(body, other.body),
      label: l(label, other.label),
      overline: l(overline, other.overline),
      caption: l(caption, other.caption),
      numeric: l(numeric, other.numeric),
      button: l(button, other.button),
    );
  }
}
