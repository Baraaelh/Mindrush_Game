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

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeWelcome;

  /// No description provided for @homeGuestName.
  ///
  /// In en, this message translates to:
  /// **'Guest player'**
  String get homeGuestName;

  /// No description provided for @quickPlayOverline.
  ///
  /// In en, this message translates to:
  /// **'Solo · {count} questions'**
  String quickPlayOverline(int count);

  /// No description provided for @quickPlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Play'**
  String get quickPlayTitle;

  /// No description provided for @quickPlayBody.
  ///
  /// In en, this message translates to:
  /// **'Mixed categories, {seconds} seconds each. Beat your best streak.'**
  String quickPlayBody(int seconds);

  /// No description provided for @chooseCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Category'**
  String get chooseCategoryTitle;

  /// No description provided for @chooseCategorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Solo, your pick'**
  String get chooseCategorySubtitle;

  /// No description provided for @privateRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Private Room'**
  String get privateRoomTitle;

  /// No description provided for @privateRoomSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create or join with a code'**
  String get privateRoomSubtitle;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming in a later update.'**
  String get comingSoon;

  /// No description provided for @soloGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Solo game'**
  String get soloGameTitle;

  /// No description provided for @pickCategory.
  ///
  /// In en, this message translates to:
  /// **'Pick a category'**
  String get pickCategory;

  /// No description provided for @pickCategorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} questions, {seconds} seconds each.'**
  String pickCategorySubtitle(int count, int seconds);

  /// No description provided for @difficultyLabel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficultyLabel;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @categoryMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get categoryMixed;

  /// No description provided for @startButton.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startButton;

  /// No description provided for @startWithCount.
  ///
  /// In en, this message translates to:
  /// **'Start · {count} questions'**
  String startWithCount(int count);

  /// No description provided for @chooseCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a category to start'**
  String get chooseCategoryHint;

  /// No description provided for @startSummary.
  ///
  /// In en, this message translates to:
  /// **'{category} · {difficulty} · {seconds} s per question'**
  String startSummary(String category, String difficulty, int seconds);

  /// No description provided for @categoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General Knowledge'**
  String get categoryGeneral;

  /// No description provided for @categoryGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'A bit of everything'**
  String get categoryGeneralDesc;

  /// No description provided for @categoryScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get categoryScience;

  /// No description provided for @categoryScienceDesc.
  ///
  /// In en, this message translates to:
  /// **'Space, biology, physics'**
  String get categoryScienceDesc;

  /// No description provided for @categoryHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get categoryHistory;

  /// No description provided for @categoryHistoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Empires, inventions, events'**
  String get categoryHistoryDesc;

  /// No description provided for @categoryGeography.
  ///
  /// In en, this message translates to:
  /// **'Geography'**
  String get categoryGeography;

  /// No description provided for @categoryGeographyDesc.
  ///
  /// In en, this message translates to:
  /// **'Countries, capitals, maps'**
  String get categoryGeographyDesc;

  /// No description provided for @categorySports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get categorySports;

  /// No description provided for @categorySportsDesc.
  ///
  /// In en, this message translates to:
  /// **'Records, teams, rules'**
  String get categorySportsDesc;

  /// No description provided for @categoryTechnology.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get categoryTechnology;

  /// No description provided for @categoryTechnologyDesc.
  ///
  /// In en, this message translates to:
  /// **'Gadgets, code, the web'**
  String get categoryTechnologyDesc;

  /// No description provided for @getReady.
  ///
  /// In en, this message translates to:
  /// **'Get ready'**
  String get getReady;

  /// No description provided for @nextUp.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get nextUp;

  /// No description provided for @questionXofY.
  ///
  /// In en, this message translates to:
  /// **'Question {number} of {total}'**
  String questionXofY(int number, int total);

  /// No description provided for @secondsOnClock.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds on the clock'**
  String secondsOnClock(int seconds);

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoreLabel;

  /// No description provided for @tapToLock.
  ///
  /// In en, this message translates to:
  /// **'Tap an answer to lock it in'**
  String get tapToLock;

  /// No description provided for @feedbackCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get feedbackCorrect;

  /// No description provided for @feedbackIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get feedbackIncorrect;

  /// No description provided for @feedbackTimeout.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up'**
  String get feedbackTimeout;

  /// No description provided for @answeredIn.
  ///
  /// In en, this message translates to:
  /// **'Answered in {seconds} s'**
  String answeredIn(String seconds);

  /// No description provided for @answerWas.
  ///
  /// In en, this message translates to:
  /// **'The answer is {answer}'**
  String answerWas(String answer);

  /// No description provided for @nextQuestionIn.
  ///
  /// In en, this message translates to:
  /// **'Next question in {seconds}s'**
  String nextQuestionIn(int seconds);

  /// No description provided for @resultsIn.
  ///
  /// In en, this message translates to:
  /// **'Results in {seconds}s'**
  String resultsIn(int seconds);

  /// No description provided for @reportQuestion.
  ///
  /// In en, this message translates to:
  /// **'Report question'**
  String get reportQuestion;

  /// No description provided for @quitTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this game?'**
  String get quitTitle;

  /// No description provided for @quitBody.
  ///
  /// In en, this message translates to:
  /// **'Your score for this game won\'t be saved.'**
  String get quitBody;

  /// No description provided for @quitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get quitConfirm;

  /// No description provided for @quitCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get quitCancel;

  /// No description provided for @closeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeTooltip;

  /// No description provided for @backTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backTooltip;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report question'**
  String get reportTitle;

  /// No description provided for @reportBody.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong with it? Your report goes to our content team.'**
  String get reportBody;

  /// No description provided for @reportReasonWrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'The answer is wrong'**
  String get reportReasonWrongAnswer;

  /// No description provided for @reportReasonUnclear.
  ///
  /// In en, this message translates to:
  /// **'The question is unclear'**
  String get reportReasonUnclear;

  /// No description provided for @reportReasonTypo.
  ///
  /// In en, this message translates to:
  /// **'Typo or translation error'**
  String get reportReasonTypo;

  /// No description provided for @reportReasonOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive or inappropriate'**
  String get reportReasonOffensive;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportReasonOther;

  /// No description provided for @reportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note (optional)'**
  String get reportNoteHint;

  /// No description provided for @reportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSend;

  /// No description provided for @reportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks. We\'ll review this question.'**
  String get reportThanks;

  /// No description provided for @loadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get loadErrorTitle;

  /// No description provided for @loadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load the questions. Try again.'**
  String get loadErrorBody;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @soloResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Solo results'**
  String get soloResultsTitle;

  /// No description provided for @pointsLabel.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get pointsLabel;

  /// No description provided for @yourBest.
  ///
  /// In en, this message translates to:
  /// **'Your best: {score}'**
  String yourBest(String score);

  /// No description provided for @newPersonalBest.
  ///
  /// In en, this message translates to:
  /// **'New personal best'**
  String get newPersonalBest;

  /// No description provided for @yourAnswers.
  ///
  /// In en, this message translates to:
  /// **'Your answers'**
  String get yourAnswers;

  /// No description provided for @correctOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} correct'**
  String correctOfTotal(int correct, int total);

  /// No description provided for @statCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get statCorrect;

  /// No description provided for @statAvgTime.
  ///
  /// In en, this message translates to:
  /// **'Avg. answer time'**
  String get statAvgTime;

  /// No description provided for @statBestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get statBestStreak;

  /// No description provided for @secondsUnit.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get secondsUnit;

  /// No description provided for @homeButton.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeButton;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @changeCategory.
  ///
  /// In en, this message translates to:
  /// **'Change category'**
  String get changeCategory;

  /// No description provided for @practiceNote.
  ///
  /// In en, this message translates to:
  /// **'XP and coins arrive with accounts in a later update.'**
  String get practiceNote;

  /// No description provided for @questionShort.
  ///
  /// In en, this message translates to:
  /// **'Q{number}'**
  String questionShort(int number);

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Think fast. Win faster.'**
  String get splashTagline;

  /// No description provided for @splashLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get splashLoading;

  /// No description provided for @splashErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your profile'**
  String get splashErrorTitle;

  /// No description provided for @connectionErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get connectionErrorBody;

  /// No description provided for @onboardingHeadline.
  ///
  /// In en, this message translates to:
  /// **'Fast trivia battles.\n15 seconds to prove it.'**
  String get onboardingHeadline;

  /// No description provided for @onboardingBody.
  ///
  /// In en, this message translates to:
  /// **'Play solo or challenge friends with a room code.'**
  String get onboardingBody;

  /// No description provided for @playAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Play as Guest'**
  String get playAsGuest;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @connectingGoogle.
  ///
  /// In en, this message translates to:
  /// **'Connecting to Google…'**
  String get connectingGoogle;

  /// No description provided for @signInCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in cancelled'**
  String get signInCancelledTitle;

  /// No description provided for @signInCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'No problem. Try again, or play as a guest and sign in later.'**
  String get signInCancelledBody;

  /// No description provided for @signInErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with Google'**
  String get signInErrorTitle;

  /// No description provided for @guestErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start a guest session'**
  String get guestErrorTitle;

  /// No description provided for @providerDisabledBody.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method isn\'t enabled yet.'**
  String get providerDisabledBody;

  /// No description provided for @legalNotice.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the Terms and Privacy Policy.'**
  String get legalNotice;

  /// No description provided for @homeWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get homeWelcomeBack;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @editNameTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit nickname'**
  String get editNameTooltip;

  /// No description provided for @changeAvatarTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change avatar'**
  String get changeAvatarTooltip;

  /// No description provided for @nameHelper.
  ///
  /// In en, this message translates to:
  /// **'3–16 characters. Letters, numbers and spaces. Shown on leaderboards.'**
  String get nameHelper;

  /// No description provided for @nameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use 3–16 letters, numbers or spaces.'**
  String get nameInvalid;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsTitle;

  /// No description provided for @statGamesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Games played'**
  String get statGamesPlayed;

  /// No description provided for @statWins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get statWins;

  /// No description provided for @statBestScore.
  ///
  /// In en, this message translates to:
  /// **'Best score'**
  String get statBestScore;

  /// No description provided for @statsNote.
  ///
  /// In en, this message translates to:
  /// **'Stats update from online matches.'**
  String get statsNote;

  /// No description provided for @guestBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Playing as a guest'**
  String get guestBannerTitle;

  /// No description provided for @guestBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Link a Google account to keep your progress on any device.'**
  String get guestBannerBody;

  /// No description provided for @linkGoogle.
  ///
  /// In en, this message translates to:
  /// **'Link Google account'**
  String get linkGoogle;

  /// No description provided for @linkSuccess.
  ///
  /// In en, this message translates to:
  /// **'Google account linked.'**
  String get linkSuccess;

  /// No description provided for @linkInUseTitle.
  ///
  /// In en, this message translates to:
  /// **'This Google account is already used'**
  String get linkInUseTitle;

  /// No description provided for @linkInUseBody.
  ///
  /// In en, this message translates to:
  /// **'It belongs to another MindRush account. Switch to it? Your guest progress on this device will be lost.'**
  String get linkInUseBody;

  /// No description provided for @switchAccount.
  ///
  /// In en, this message translates to:
  /// **'Switch account'**
  String get switchAccount;

  /// No description provided for @avatarSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an avatar'**
  String get avatarSheetTitle;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Check your connection and try again.'**
  String get saveFailed;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get genericError;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get settingsGame;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get soundEffects;

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get haptics;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSheetBody.
  ///
  /// In en, this message translates to:
  /// **'The whole app switches to this language and reading direction.'**
  String get languageSheetBody;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpSupport;

  /// No description provided for @signedInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Signed in with Google'**
  String get signedInWithGoogle;

  /// No description provided for @guestAccount.
  ///
  /// In en, this message translates to:
  /// **'Guest account'**
  String get guestAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes your profile, XP, coins, avatars and leaderboard history. It can\'t be undone.'**
  String get deleteBody;

  /// No description provided for @keepAccount.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get keepAccount;

  /// No description provided for @guestSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of the guest account?'**
  String get guestSignOutTitle;

  /// No description provided for @guestSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'Guest progress can\'t be recovered after signing out. Link Google first to keep it.'**
  String get guestSignOutBody;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'MindRush v{version}'**
  String versionLabel(String version);

  /// No description provided for @privacyWhatWeStore.
  ///
  /// In en, this message translates to:
  /// **'What we store'**
  String get privacyWhatWeStore;

  /// No description provided for @privacyProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get privacyProfileTitle;

  /// No description provided for @privacyProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Nickname, avatar and level. Your nickname is shown on leaderboards and in rooms.'**
  String get privacyProfileBody;

  /// No description provided for @privacyActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Game activity'**
  String get privacyActivityTitle;

  /// No description provided for @privacyActivityBody.
  ///
  /// In en, this message translates to:
  /// **'Scores, XP and coins, so your progress is saved.'**
  String get privacyActivityBody;

  /// No description provided for @privacyGoogleTitle.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in'**
  String get privacyGoogleTitle;

  /// No description provided for @privacyGoogleBody.
  ///
  /// In en, this message translates to:
  /// **'Only your email and name, if you sign in with Google. Guests share none.'**
  String get privacyGoogleBody;

  /// No description provided for @privacyDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get privacyDocuments;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @privacyYourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get privacyYourData;

  /// No description provided for @deleteAccountAndData.
  ///
  /// In en, this message translates to:
  /// **'Delete account and data'**
  String get deleteAccountAndData;

  /// No description provided for @helpCommon.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get helpCommon;

  /// No description provided for @faqRoomQ.
  ///
  /// In en, this message translates to:
  /// **'How do I join a friend\'s room?'**
  String get faqRoomQ;

  /// No description provided for @faqRoomA.
  ///
  /// In en, this message translates to:
  /// **'Private rooms arrive in a coming update. You\'ll enter the 6-character code your friend shares.'**
  String get faqRoomA;

  /// No description provided for @faqCoinsQ.
  ///
  /// In en, this message translates to:
  /// **'How do I earn coins?'**
  String get faqCoinsQ;

  /// No description provided for @faqCoinsA.
  ///
  /// In en, this message translates to:
  /// **'Coins come from online matches and daily rewards, arriving in a coming update.'**
  String get faqCoinsA;

  /// No description provided for @faqOfflineQ.
  ///
  /// In en, this message translates to:
  /// **'What happens if I lose connection?'**
  String get faqOfflineQ;

  /// No description provided for @faqOfflineA.
  ///
  /// In en, this message translates to:
  /// **'In a match, the round keeps going. If you\'re back before time\'s up, your answer still counts.'**
  String get faqOfflineA;

  /// No description provided for @faqProgressQ.
  ///
  /// In en, this message translates to:
  /// **'My progress is missing'**
  String get faqProgressQ;

  /// No description provided for @faqProgressA.
  ///
  /// In en, this message translates to:
  /// **'Guest progress stays on one device. Link a Google account from Settings to keep it everywhere.'**
  String get faqProgressA;

  /// No description provided for @stillNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Still need help?'**
  String get stillNeedHelp;

  /// No description provided for @helpReplyTime.
  ///
  /// In en, this message translates to:
  /// **'Our team usually replies within a day.'**
  String get helpReplyTime;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get contactSupport;

  /// No description provided for @onboardingTeaser.
  ///
  /// In en, this message translates to:
  /// **'Which planet has the shortest day?'**
  String get onboardingTeaser;

  /// No description provided for @linkShort.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get linkShort;

  /// No description provided for @popupBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in window blocked'**
  String get popupBlockedTitle;

  /// No description provided for @popupBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Allow pop-ups for this site in your browser, then try again.'**
  String get popupBlockedBody;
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
