import '../../../core/l10n/l10n.dart';
import '../../../core/ui/material.dart';
import '../domain/entities/category.dart';

/// Icon, accent and localized text for each category.
extension CategoryVisuals on Category {
  IconData get icon => switch (this) {
    Category.general => Icons.shuffle_rounded,
    Category.science => Icons.science_outlined,
    Category.history => Icons.account_balance_outlined,
    Category.geography => Icons.public_rounded,
    Category.sports => Icons.sports_soccer_outlined,
    Category.technology => Icons.memory_rounded,
  };

  /// Alternating violet / cyan as in the design grid.
  bool get cyanAccent => index.isOdd;

  String name(AppLocalizations l) => switch (this) {
    Category.general => l.categoryGeneral,
    Category.science => l.categoryScience,
    Category.history => l.categoryHistory,
    Category.geography => l.categoryGeography,
    Category.sports => l.categorySports,
    Category.technology => l.categoryTechnology,
  };

  String description(AppLocalizations l) => switch (this) {
    Category.general => l.categoryGeneralDesc,
    Category.science => l.categoryScienceDesc,
    Category.history => l.categoryHistoryDesc,
    Category.geography => l.categoryGeographyDesc,
    Category.sports => l.categorySportsDesc,
    Category.technology => l.categoryTechnologyDesc,
  };
}

extension DifficultyVisuals on Difficulty {
  String label(AppLocalizations l) => switch (this) {
    Difficulty.easy => l.difficultyEasy,
    Difficulty.medium => l.difficultyMedium,
    Difficulty.hard => l.difficultyHard,
  };
}

String categoryLabel(Category? c, AppLocalizations l) =>
    c?.name(l) ?? l.categoryMixed;

String difficultyLabel(Difficulty? d, AppLocalizations l) =>
    d?.label(l) ?? l.categoryMixed;
