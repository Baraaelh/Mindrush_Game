import '../ui/material.dart';
import 'generated/mr_colors.g.dart';
import 'generated/mr_dimens.g.dart';
import 'mr_elevation.dart';
import 'mr_typography.dart';

export 'generated/mr_colors.g.dart';
export 'generated/mr_dimens.g.dart';
export 'mr_elevation.dart';
export 'mr_typography.dart';

/// Builds ThemeData from design tokens.
///
/// Dark is the primary theme. [arabic] switches the typography set; text
/// direction itself comes from the locale via MaterialApp.
abstract final class AppTheme {
  static ThemeData build({
    required Brightness brightness,
    required bool arabic,
  }) {
    final c = brightness == Brightness.dark ? MrColors.dark : MrColors.light;
    final e = brightness == Brightness.dark
        ? MrElevation.dark
        : MrElevation.light;
    final t = arabic ? MrTypography.arabic : MrTypography.latin;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary600,
      onPrimary: c.onPrimary,
      secondary: c.secondary400,
      onSecondary: c.onAccent,
      error: c.error,
      onError: c.onAccent,
      surface: c.surface100,
      onSurface: c.ink,
      outline: c.borderStrong,
      outlineVariant: c.borderSubtle,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bgBase,
      fontFamily: t.body.fontFamily,
      fontFamilyFallback: t.body.fontFamilyFallback,
      textTheme: TextTheme(
        displayLarge: t.displayXl,
        displayMedium: t.displayLg,
        headlineMedium: t.titleLg,
        titleMedium: t.titleMd,
        bodyLarge: t.body,
        bodyMedium: t.body,
        labelLarge: t.label,
        labelSmall: t.caption,
      ).apply(bodyColor: c.ink, displayColor: c.ink),
      splashFactory: InkSparkle.splashFactory,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      focusColor: c.focusRing.withValues(alpha: 0.24),
      dividerColor: c.borderSubtle,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface100,
        indicatorColor: c.primaryTint,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => t.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: s.contains(WidgetState.selected) ? c.ink : c.inkMuted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: MrSize.iconLg,
            color: s.contains(WidgetState.selected) ? c.primary300 : c.inkMuted,
          ),
        ),
      ),
      extensions: [c, e, t],
    );
  }
}

/// Short accessors so widgets read tokens as `context.mrColors.ink`.
extension MrThemeContext on BuildContext {
  MrColors get mrColors => Theme.of(this).extension<MrColors>()!;
  MrTypography get mrText => Theme.of(this).extension<MrTypography>()!;
  MrElevation get mrElevation => Theme.of(this).extension<MrElevation>()!;
}
