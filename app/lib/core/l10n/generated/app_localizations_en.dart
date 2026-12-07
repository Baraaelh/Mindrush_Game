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

  @override
  String get homeWelcome => 'Welcome';

  @override
  String get homeGuestName => 'Guest player';

  @override
  String quickPlayOverline(int count) {
    return 'Solo · $count questions';
  }

  @override
  String get quickPlayTitle => 'Quick Play';

  @override
  String quickPlayBody(int seconds) {
    return 'Mixed categories, $seconds seconds each. Beat your best streak.';
  }

  @override
  String get chooseCategoryTitle => 'Choose Category';

  @override
  String get chooseCategorySubtitle => 'Solo, your pick';

  @override
  String get privateRoomTitle => 'Private Room';

  @override
  String get privateRoomSubtitle => 'Create or join with a code';

  @override
  String get comingSoon => 'Coming in a later update.';

  @override
  String get soloGameTitle => 'Solo game';

  @override
  String get pickCategory => 'Pick a category';

  @override
  String pickCategorySubtitle(int count, int seconds) {
    return '$count questions, $seconds seconds each.';
  }

  @override
  String get difficultyLabel => 'Difficulty';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get categoryMixed => 'Mixed';

  @override
  String get startButton => 'Start';

  @override
  String startWithCount(int count) {
    return 'Start · $count questions';
  }

  @override
  String get chooseCategoryHint => 'Choose a category to start';

  @override
  String startSummary(String category, String difficulty, int seconds) {
    return '$category · $difficulty · $seconds s per question';
  }

  @override
  String get categoryGeneral => 'General Knowledge';

  @override
  String get categoryGeneralDesc => 'A bit of everything';

  @override
  String get categoryScience => 'Science';

  @override
  String get categoryScienceDesc => 'Space, biology, physics';

  @override
  String get categoryHistory => 'History';

  @override
  String get categoryHistoryDesc => 'Empires, inventions, events';

  @override
  String get categoryGeography => 'Geography';

  @override
  String get categoryGeographyDesc => 'Countries, capitals, maps';

  @override
  String get categorySports => 'Sports';

  @override
  String get categorySportsDesc => 'Records, teams, rules';

  @override
  String get categoryTechnology => 'Technology';

  @override
  String get categoryTechnologyDesc => 'Gadgets, code, the web';

  @override
  String get getReady => 'Get ready';

  @override
  String get nextUp => 'Next up';

  @override
  String questionXofY(int number, int total) {
    return 'Question $number of $total';
  }

  @override
  String secondsOnClock(int seconds) {
    return '$seconds seconds on the clock';
  }

  @override
  String get scoreLabel => 'Score';

  @override
  String get tapToLock => 'Tap an answer to lock it in';

  @override
  String get feedbackCorrect => 'Correct!';

  @override
  String get feedbackIncorrect => 'Incorrect';

  @override
  String get feedbackTimeout => 'Time\'s up';

  @override
  String answeredIn(String seconds) {
    return 'Answered in $seconds s';
  }

  @override
  String answerWas(String answer) {
    return 'The answer is $answer';
  }

  @override
  String nextQuestionIn(int seconds) {
    return 'Next question in ${seconds}s';
  }

  @override
  String resultsIn(int seconds) {
    return 'Results in ${seconds}s';
  }

  @override
  String get reportQuestion => 'Report question';

  @override
  String get quitTitle => 'Leave this game?';

  @override
  String get quitBody => 'Your score for this game won\'t be saved.';

  @override
  String get quitConfirm => 'Leave';

  @override
  String get quitCancel => 'Keep playing';

  @override
  String get closeTooltip => 'Close';

  @override
  String get backTooltip => 'Back';

  @override
  String get reportTitle => 'Report question';

  @override
  String get reportBody =>
      'What\'s wrong with it? Your report goes to our content team.';

  @override
  String get reportReasonWrongAnswer => 'The answer is wrong';

  @override
  String get reportReasonUnclear => 'The question is unclear';

  @override
  String get reportReasonTypo => 'Typo or translation error';

  @override
  String get reportReasonOffensive => 'Offensive or inappropriate';

  @override
  String get reportReasonOther => 'Something else';

  @override
  String get reportNoteHint => 'Add a note (optional)';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportThanks => 'Thanks. We\'ll review this question.';

  @override
  String get loadErrorTitle => 'Something went wrong';

  @override
  String get loadErrorBody => 'We couldn\'t load the questions. Try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get soloResultsTitle => 'Solo results';

  @override
  String get pointsLabel => 'points';

  @override
  String yourBest(String score) {
    return 'Your best: $score';
  }

  @override
  String get newPersonalBest => 'New personal best';

  @override
  String get yourAnswers => 'Your answers';

  @override
  String correctOfTotal(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get statCorrect => 'Correct';

  @override
  String get statAvgTime => 'Avg. answer time';

  @override
  String get statBestStreak => 'Best streak';

  @override
  String get secondsUnit => 's';

  @override
  String get homeButton => 'Home';

  @override
  String get playAgain => 'Play again';

  @override
  String get changeCategory => 'Change category';

  @override
  String get practiceNote => 'Practice results stay on this device.';

  @override
  String questionShort(int number) {
    return 'Q$number';
  }

  @override
  String get splashTagline => 'Think fast. Win faster.';

  @override
  String get splashLoading => 'Loading…';

  @override
  String get splashErrorTitle => 'Couldn\'t load your profile';

  @override
  String get connectionErrorBody => 'Check your connection and try again.';

  @override
  String get onboardingHeadline =>
      'Fast trivia battles.\n15 seconds to prove it.';

  @override
  String get onboardingBody =>
      'Play solo or challenge friends with a room code.';

  @override
  String get playAsGuest => 'Play as Guest';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get connectingGoogle => 'Connecting to Google…';

  @override
  String get signInCancelledTitle => 'Sign-in cancelled';

  @override
  String get signInCancelledBody =>
      'No problem. Try again, or play as a guest and sign in later.';

  @override
  String get signInErrorTitle => 'Couldn\'t sign in with Google';

  @override
  String get guestErrorTitle => 'Couldn\'t start a guest session';

  @override
  String get providerDisabledBody => 'This sign-in method isn\'t enabled yet.';

  @override
  String get legalNotice =>
      'By continuing you agree to the Terms and Privacy Policy.';

  @override
  String get homeWelcomeBack => 'Welcome back';

  @override
  String get profileTitle => 'Profile';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get editNameTooltip => 'Edit nickname';

  @override
  String get changeAvatarTooltip => 'Change avatar';

  @override
  String get nameHelper =>
      '3–16 characters. Letters, numbers and spaces. Shown on leaderboards.';

  @override
  String get nameInvalid => 'Use 3–16 letters, numbers or spaces.';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get statsTitle => 'Stats';

  @override
  String get statGamesPlayed => 'Games played';

  @override
  String get statWins => 'Wins';

  @override
  String get statBestScore => 'Best score';

  @override
  String get statsNote => 'Stats update from online matches.';

  @override
  String get guestBannerTitle => 'Playing as a guest';

  @override
  String get guestBannerBody =>
      'Link a Google account to keep your progress on any device.';

  @override
  String get linkGoogle => 'Link Google account';

  @override
  String get linkSuccess => 'Google account linked.';

  @override
  String get linkInUseTitle => 'This Google account is already used';

  @override
  String get linkInUseBody =>
      'It belongs to another MindRush account. Switch to it? Your guest progress on this device will be lost.';

  @override
  String get switchAccount => 'Switch account';

  @override
  String get avatarSheetTitle => 'Choose an avatar';

  @override
  String get saveFailed =>
      'Couldn\'t save. Check your connection and try again.';

  @override
  String get genericError => 'Something went wrong. Try again.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGame => 'Game';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsAccount => 'Account';

  @override
  String get soundEffects => 'Sound effects';

  @override
  String get music => 'Music';

  @override
  String get haptics => 'Haptics';

  @override
  String get language => 'Language';

  @override
  String get languageSheetBody =>
      'The whole app switches to this language and reading direction.';

  @override
  String get done => 'Done';

  @override
  String get privacy => 'Privacy';

  @override
  String get helpSupport => 'Help & support';

  @override
  String get signedInWithGoogle => 'Signed in with Google';

  @override
  String get guestAccount => 'Guest account';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteTitle => 'Delete your account?';

  @override
  String get deleteBody =>
      'This permanently removes your profile, XP, coins, avatars and leaderboard history. It can\'t be undone.';

  @override
  String get keepAccount => 'Keep my account';

  @override
  String get guestSignOutTitle => 'Sign out of the guest account?';

  @override
  String get guestSignOutBody =>
      'Guest progress can\'t be recovered after signing out. Link Google first to keep it.';

  @override
  String versionLabel(String version) {
    return 'MindRush v$version';
  }

  @override
  String get privacyWhatWeStore => 'What we store';

  @override
  String get privacyProfileTitle => 'Your profile';

  @override
  String get privacyProfileBody =>
      'Nickname, avatar and level. Your nickname is shown on leaderboards and in rooms.';

  @override
  String get privacyActivityTitle => 'Game activity';

  @override
  String get privacyActivityBody =>
      'Scores, XP and coins, so your progress is saved.';

  @override
  String get privacyGoogleTitle => 'Google sign-in';

  @override
  String get privacyGoogleBody =>
      'Only your email and name, if you sign in with Google. Guests share none.';

  @override
  String get privacyDocuments => 'Documents';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get privacyYourData => 'Your data';

  @override
  String get deleteAccountAndData => 'Delete account and data';

  @override
  String get helpCommon => 'Common questions';

  @override
  String get faqRoomQ => 'How do I join a friend\'s room?';

  @override
  String get faqRoomA =>
      'Private rooms arrive in a coming update. You\'ll enter the 6-character code your friend shares.';

  @override
  String get faqCoinsQ => 'How do I earn coins?';

  @override
  String get faqCoinsA =>
      'Coins come from online matches and daily rewards, arriving in a coming update.';

  @override
  String get faqOfflineQ => 'What happens if I lose connection?';

  @override
  String get faqOfflineA =>
      'In a match, the round keeps going. If you\'re back before time\'s up, your answer still counts.';

  @override
  String get faqProgressQ => 'My progress is missing';

  @override
  String get faqProgressA =>
      'Guest progress stays on one device. Link a Google account from Settings to keep it everywhere.';

  @override
  String get stillNeedHelp => 'Still need help?';

  @override
  String get helpReplyTime => 'Our team usually replies within a day.';

  @override
  String get contactSupport => 'Contact support';

  @override
  String get onboardingTeaser => 'Which planet has the shortest day?';

  @override
  String get linkShort => 'Link';

  @override
  String get popupBlockedTitle => 'Sign-in window blocked';

  @override
  String get popupBlockedBody =>
      'Allow pop-ups for this site in your browser, then try again.';

  @override
  String get privateRoomSheetBody =>
      'Play with friends using a short room code.';

  @override
  String get createRoomTitle => 'Create Room';

  @override
  String get createRoomSubtitle => 'Set the rules, get a code, invite friends';

  @override
  String get joinRoomTitle => 'Join Room';

  @override
  String get joinRoomSubtitle => 'Enter the 6-character code from a friend';

  @override
  String get roomSettingsTitle => 'Room settings';

  @override
  String get roomSettingsBody =>
      'You\'re the host. You can start the match once at least one friend is ready.';

  @override
  String get numberOfQuestions => 'Number of questions';

  @override
  String secondsEach(int seconds) {
    return '$seconds seconds each';
  }

  @override
  String get categoryLabel => 'Category';

  @override
  String get categoryHint => 'One category or a mix';

  @override
  String get maxPlayers => 'Max players';

  @override
  String maxPlayersHint(int min, int max) {
    return '$min to $max, including you';
  }

  @override
  String get createRoomButton => 'Create room';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get roomCreatedOverline => 'Room created';

  @override
  String get inviteFriends => 'Invite your friends';

  @override
  String get inviteFriendsBody =>
      'Share this code. Friends enter it under Join Room.';

  @override
  String questionsChip(int count) {
    return '$count questions';
  }

  @override
  String upToPlayers(int count) {
    return 'Up to $count players';
  }

  @override
  String get codeValidity => 'Works until the match starts or the room closes.';

  @override
  String get copy => 'Copy';

  @override
  String get share => 'Share';

  @override
  String get codeCopied => 'Code copied';

  @override
  String get goToLobby => 'Go to lobby';

  @override
  String shareMessage(String code) {
    return 'Join my MindRush room! Code: $code';
  }

  @override
  String get enterRoomCode => 'Enter room code';

  @override
  String get enterRoomCodeBody => 'Ask your friend for the 6-character code.';

  @override
  String get roomCodeField => 'Room code';

  @override
  String get joinButton => 'Join room';

  @override
  String get joining => 'Joining…';

  @override
  String get errNotFoundTitle => 'No room found with this code';

  @override
  String get errNotFoundBody =>
      'Check the code with your friend and try again.';

  @override
  String get errFullTitle => 'This room is full';

  @override
  String get errFullBody =>
      'All spots are taken. Ask the host to make space, or start your own room.';

  @override
  String get errExpiredTitle => 'This room has expired';

  @override
  String get errExpiredBody =>
      'The host closed it or it was inactive too long. Ask your friend for a new code.';

  @override
  String get errStartedTitle => 'This match has already started';

  @override
  String get errStartedBody =>
      'Players can\'t join mid-match. Ask the host to invite you to the rematch, or create your own room.';

  @override
  String get lobbyTitle => 'Lobby';

  @override
  String get roomCodeLabel => 'Room code';

  @override
  String get playersTitle => 'Players';

  @override
  String get hostBadge => 'Host';

  @override
  String get ready => 'Ready';

  @override
  String get notReady => 'Not ready';

  @override
  String get waitingForPlayer => 'Waiting for a player…';

  @override
  String get startMatch => 'Start match';

  @override
  String get imReady => 'I\'m ready';

  @override
  String get cancelReady => 'Not ready';

  @override
  String get leaveRoom => 'Leave room';

  @override
  String waitingForReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Waiting for $count players to get ready',
      one: 'Waiting for 1 player to get ready',
    );
    return '$_temp0';
  }

  @override
  String get needOneFriend => 'Invite at least one friend to start';

  @override
  String everyoneReady(int count, int max) {
    return 'Everyone\'s ready · $count/$max';
  }

  @override
  String get hostStartsHint => 'The match starts when the host taps Start';

  @override
  String waitingForHost(String name) {
    return 'Waiting for $name to start…';
  }

  @override
  String get answerLockedTitle => 'Answer locked';

  @override
  String get waitingOthers => 'Waiting for the other players…';

  @override
  String answeredOfPlayers(int answered, int total) {
    return '$answered of $total answered';
  }

  @override
  String gotItRight(int correct, int total) {
    return '$correct of $total got it right';
  }

  @override
  String get sendingAnswer => 'Your answer will send as soon as you\'re back';

  @override
  String get leaveMatchTitle => 'Leave the match?';

  @override
  String get leaveMatchBody =>
      'You\'ll leave the room. The others keep playing.';

  @override
  String get matchResultsTitle => 'Match Results';

  @override
  String playersCountChip(int count) {
    return '$count players';
  }

  @override
  String get yourResult => 'Your result';

  @override
  String rankOf(String rank, int total) {
    return '$rank of $total';
  }

  @override
  String correctOf(int correct, int total) {
    return '$correct / $total correct';
  }

  @override
  String get rematch => 'Rematch';

  @override
  String get rematchWaiting => 'Waiting for the host to start a rematch…';

  @override
  String get roomGoneTitle => 'Room no longer available';

  @override
  String get roomGoneBody =>
      'The room was closed. You can join another room or play solo.';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get chooseNameTitle => 'What should we call you?';

  @override
  String get chooseNameBody =>
      'Your name shows in rooms and on leaderboards. You can change it later in Profile.';

  @override
  String get later => 'Later';

  @override
  String get missionsTitle => 'Missions & rewards';

  @override
  String get dailyRewardTitle => 'Daily reward';

  @override
  String dailyRewardReady(int day, int coins) {
    return 'Day $day of 7 · +$coins coins today';
  }

  @override
  String dailyRewardClaimed(int day, int next) {
    return 'Day $day of 7 · back tomorrow for day $next';
  }

  @override
  String dailyRewardShort(int day, int coins) {
    return 'Day $day · +$coins coins';
  }

  @override
  String dayNumber(int day) {
    return 'Day $day';
  }

  @override
  String get claim => 'Claim';

  @override
  String get claimed => 'Claimed';

  @override
  String get dailyMissions => 'Daily missions';

  @override
  String resetsIn(String time) {
    return 'Resets in $time';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String durationDaysHours(int d, int h) {
    return '${d}d ${h}h';
  }

  @override
  String get missionCorrect15 => 'Answer 15 questions correctly';

  @override
  String get missionPlay3 => 'Play 3 games';

  @override
  String get missionStreak5 => 'Get 5 correct in a row';

  @override
  String get missionRoomWin1 => 'Win a private room match';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String get todayTitle => 'Today';

  @override
  String get allMissions => 'All missions';

  @override
  String get weeklyLeaderboard => 'Weekly leaderboard';

  @override
  String get seeAll => 'See all';

  @override
  String get missionComplete => 'Mission complete';

  @override
  String get xpLabel => 'XP';

  @override
  String get coinsLabel => 'Coins';

  @override
  String get collect => 'Collect';

  @override
  String get periodWeekly => 'Weekly';

  @override
  String get periodAllTime => 'All-time';

  @override
  String get allTimeSubtitle => 'Best totals since launch';

  @override
  String get leaderboardEmptyWeekTitle => 'No scores yet this week';

  @override
  String get leaderboardEmptyWeekBody =>
      'The board just reset. Play a match to claim the top spot.';

  @override
  String get leaderboardEmptyTitle => 'No scores yet';

  @override
  String get leaderboardEmptyBody => 'Play a match to get on the board.';

  @override
  String get loadFailed => 'Couldn\'t load. Check your connection.';

  @override
  String get rewardsTitle => 'Rewards';

  @override
  String get rewardSaving => 'Saving your rewards…';

  @override
  String get rewardOffline =>
      'No connection, so this game\'s rewards weren\'t saved.';

  @override
  String get rewardFailed => 'Rewards couldn\'t be saved this time.';

  @override
  String get dailyXpCapReached =>
      'You reached today\'s XP limit from games. Coins still count.';

  @override
  String levelUp(int level) {
    return 'Level up! You reached level $level';
  }

  @override
  String get claimFailed => 'Couldn\'t claim. Try again.';

  @override
  String get shopTitle => 'Shop';

  @override
  String get shopTooltip => 'Open the shop';

  @override
  String get shopAvatars => 'Avatars';

  @override
  String get shopFrames => 'Frames';

  @override
  String get shopYourLook => 'Your look';

  @override
  String get shopPickHint => 'Tap an item to preview it';

  @override
  String get shopEquipped => 'Equipped';

  @override
  String get shopEquip => 'Equip';

  @override
  String get shopOwned => 'Owned';

  @override
  String get shopFree => 'Free';

  @override
  String shopPrice(String price) {
    return '$price coins';
  }

  @override
  String shopBuyFor(String price) {
    return 'Unlock for $price';
  }

  @override
  String get shopBuy => 'Unlock';

  @override
  String shopNeedMore(String missing) {
    return 'Need $missing more coins';
  }

  @override
  String shopConfirmTitle(String name) {
    return 'Unlock $name?';
  }

  @override
  String shopConfirmBody(String price) {
    return '$price coins will come off your balance.';
  }

  @override
  String shopUnlocked(String name) {
    return '$name unlocked';
  }

  @override
  String get shopOffline => 'You\'re offline. Connect to buy.';

  @override
  String get shopFailed => 'Couldn\'t complete the purchase. Try again.';

  @override
  String avatarName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'slash': 'Bolt',
      'wave': 'Wave',
      'peak': 'Peak',
      'orbit': 'Orbit',
      'grid': 'Grid',
      'hex': 'Hex',
      'nova': 'Nova',
      'pulse': 'Pulse',
      'comet': 'Comet',
      'prism': 'Prism',
      'atom': 'Atom',
      'crown': 'Crown',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String frameName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'none': 'No frame',
      'violet': 'Violet',
      'cyan': 'Cyan',
      'ember': 'Ember',
      'gold': 'Gold',
      'aurora': 'Aurora',
      'spectrum': 'Spectrum',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get linkFailed => 'Couldn\'t open the link.';

  @override
  String emailUs(String email) {
    return 'Email us at $email';
  }
}
