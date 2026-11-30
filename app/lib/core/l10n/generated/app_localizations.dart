import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MindRush'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get navLeaderboard;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @placeholderComingSoon.
  ///
  /// In en, this message translates to:
  /// **'This screen arrives in a later milestone.'**
  String get placeholderComingSoon;

  /// No description provided for @openGallery.
  ///
  /// In en, this message translates to:
  /// **'Component gallery'**
  String get openGallery;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Components'**
  String get galleryTitle;

  /// No description provided for @gallerySectionButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get gallerySectionButtons;

  /// No description provided for @gallerySectionAnswers.
  ///
  /// In en, this message translates to:
  /// **'Answer option'**
  String get gallerySectionAnswers;

  /// No description provided for @gallerySectionTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get gallerySectionTimer;

  /// No description provided for @gallerySectionXp.
  ///
  /// In en, this message translates to:
  /// **'Level / XP'**
  String get gallerySectionXp;

  /// No description provided for @gallerySectionPlayers.
  ///
  /// In en, this message translates to:
  /// **'Player rows'**
  String get gallerySectionPlayers;

  /// No description provided for @gallerySectionCategories.
  ///
  /// In en, this message translates to:
  /// **'Category cards'**
  String get gallerySectionCategories;

  /// No description provided for @galleryInteractive.
  ///
  /// In en, this message translates to:
  /// **'Interactive: tap an answer'**
  String get galleryInteractive;

  /// No description provided for @galleryRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get galleryRestart;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get switchLanguage;

  /// No description provided for @switchLanguageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get switchLanguageTooltip;

  /// No description provided for @toggleThemeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle light / dark theme'**
  String get toggleThemeTooltip;

  /// No description provided for @buttonPlayNow.
  ///
  /// In en, this message translates to:
  /// **'Play now'**
  String get buttonPlayNow;

  /// No description provided for @buttonStartMatch.
  ///
  /// In en, this message translates to:
  /// **'Start match'**
  String get buttonStartMatch;

  /// No description provided for @buttonLeaveRoom.
  ///
  /// In en, this message translates to:
  /// **'Leave room'**
  String get buttonLeaveRoom;

  /// No description provided for @buttonClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get buttonClaim;

  /// No description provided for @answerLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get answerLocked;

  /// No description provided for @answerPending.
  ///
  /// In en, this message translates to:
  /// **'Will send when reconnected'**
  String get answerPending;

  /// No description provided for @answerCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get answerCorrect;

  /// No description provided for @answerCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get answerCorrectAnswer;

  /// No description provided for @answerWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get answerWrong;

  /// No description provided for @answerSemantics.
  ///
  /// In en, this message translates to:
  /// **'Answer {key}: {text}. {status}'**
  String answerSemantics(String key, String text, String status);

  /// No description provided for @timerSemantics.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{1 second left} other{{seconds} seconds left}}'**
  String timerSemantics(int seconds);

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelLabel(int level);

  /// No description provided for @xpProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total} XP'**
  String xpProgress(int current, int total);

  /// No description provided for @youBadge.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youBadge;

  /// No description provided for @sampleCategoryScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get sampleCategoryScience;

  /// No description provided for @sampleCategoryHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get sampleCategoryHistory;

  /// No description provided for @sampleCategoryFootball.
  ///
  /// In en, this message translates to:
  /// **'Football'**
  String get sampleCategoryFootball;

  /// No description provided for @sampleQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String sampleQuestionCount(int count);

  /// No description provided for @sampleAnswerMercury.
  ///
  /// In en, this message translates to:
  /// **'Mercury'**
  String get sampleAnswerMercury;

  /// No description provided for @sampleAnswerJupiter.
  ///
  /// In en, this message translates to:
  /// **'Jupiter'**
  String get sampleAnswerJupiter;

  /// No description provided for @sampleAnswerMars.
  ///
  /// In en, this message translates to:
  /// **'Mars'**
  String get sampleAnswerMars;

  /// No description provided for @sampleAnswerVenus.
  ///
  /// In en, this message translates to:
  /// **'Venus'**
  String get sampleAnswerVenus;

  /// No description provided for @samplePlayerRania.
  ///
  /// In en, this message translates to:
  /// **'Rania Mansour'**
  String get samplePlayerRania;

  /// No description provided for @samplePlayerKarim.
  ///
  /// In en, this message translates to:
  /// **'Karim Odeh'**
  String get samplePlayerKarim;

  /// No description provided for @samplePlayerLina.
  ///
  /// In en, this message translates to:
  /// **'Lina Haddad'**
  String get samplePlayerLina;

  /// No description provided for @samplePlayerYousef.
  ///
  /// In en, this message translates to:
  /// **'Yousef Nasser'**
  String get samplePlayerYousef;

  /// Comma-separated letters shown on the four answer options.
  ///
  /// In en, this message translates to:
  /// **'A,B,C,D'**
  String get answerKeys;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
