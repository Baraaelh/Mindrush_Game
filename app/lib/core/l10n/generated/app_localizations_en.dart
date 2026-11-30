// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MindRush';

  @override
  String get navHome => 'Home';

  @override
  String get navLeaderboard => 'Leaderboard';

  @override
  String get navProfile => 'Profile';

  @override
  String get placeholderComingSoon =>
      'This screen arrives in a later milestone.';

  @override
  String get openGallery => 'Component gallery';

  @override
  String get galleryTitle => 'Components';

  @override
  String get gallerySectionButtons => 'Buttons';

  @override
  String get gallerySectionAnswers => 'Answer option';

  @override
  String get gallerySectionTimer => 'Timer';

  @override
  String get gallerySectionXp => 'Level / XP';

  @override
  String get gallerySectionPlayers => 'Player rows';

  @override
  String get gallerySectionCategories => 'Category cards';

  @override
  String get galleryInteractive => 'Interactive: tap an answer';

  @override
  String get galleryRestart => 'Restart';

  @override
  String get switchLanguage => 'العربية';

  @override
  String get switchLanguageTooltip => 'Switch language';

  @override
  String get toggleThemeTooltip => 'Toggle light / dark theme';

  @override
  String get buttonPlayNow => 'Play now';

  @override
  String get buttonStartMatch => 'Start match';

  @override
  String get buttonLeaveRoom => 'Leave room';

  @override
  String get buttonClaim => 'Claim';

  @override
  String get answerLocked => 'Locked';

  @override
  String get answerPending => 'Will send when reconnected';

  @override
  String get answerCorrect => 'Correct';

  @override
  String get answerCorrectAnswer => 'Correct answer';

  @override
  String get answerWrong => 'Wrong';

  @override
  String answerSemantics(String key, String text, String status) {
    return 'Answer $key: $text. $status';
  }

  @override
  String timerSemantics(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds left',
      one: '1 second left',
    );
    return '$_temp0';
  }

  @override
  String levelLabel(int level) {
    return 'Level $level';
  }

  @override
  String xpProgress(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString / $totalString XP';
  }

  @override
  String get youBadge => 'You';

  @override
  String get sampleCategoryScience => 'Science';

  @override
  String get sampleCategoryHistory => 'History';

  @override
  String get sampleCategoryFootball => 'Football';

  @override
  String sampleQuestionCount(int count) {
    return '$count questions';
  }

  @override
  String get sampleAnswerMercury => 'Mercury';

  @override
  String get sampleAnswerJupiter => 'Jupiter';

  @override
  String get sampleAnswerMars => 'Mars';

  @override
  String get sampleAnswerVenus => 'Venus';

  @override
  String get samplePlayerRania => 'Rania Mansour';

  @override
  String get samplePlayerKarim => 'Karim Odeh';

  @override
  String get samplePlayerLina => 'Lina Haddad';

  @override
  String get samplePlayerYousef => 'Yousef Nasser';

  @override
  String get answerKeys => 'A,B,C,D';
}
