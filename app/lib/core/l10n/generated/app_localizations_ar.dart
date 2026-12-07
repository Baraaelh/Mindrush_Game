// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مايند رش';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navLeaderboard => 'المتصدرون';

  @override
  String get navProfile => 'حسابي';

  @override
  String get placeholderComingSoon => 'هذه الشاشة تأتي في مرحلة لاحقة.';

  @override
  String get openGallery => 'معرض المكوّنات';

  @override
  String get galleryTitle => 'المكوّنات';

  @override
  String get gallerySectionButtons => 'الأزرار';

  @override
  String get gallerySectionAnswers => 'خيار الإجابة';

  @override
  String get gallerySectionTimer => 'المؤقت';

  @override
  String get gallerySectionXp => 'المستوى / الخبرة';

  @override
  String get gallerySectionPlayers => 'صفوف اللاعبين';

  @override
  String get gallerySectionCategories => 'بطاقات الفئات';

  @override
  String get galleryInteractive => 'تجربة: اضغط على إجابة';

  @override
  String get galleryRestart => 'إعادة';

  @override
  String get switchLanguage => 'English';

  @override
  String get switchLanguageTooltip => 'تغيير اللغة';

  @override
  String get toggleThemeTooltip => 'تبديل الوضع الفاتح / الداكن';

  @override
  String get buttonPlayNow => 'العب الآن';

  @override
  String get buttonStartMatch => 'ابدأ المباراة';

  @override
  String get buttonLeaveRoom => 'مغادرة الغرفة';

  @override
  String get buttonClaim => 'استلم';

  @override
  String get answerLocked => 'مقفلة';

  @override
  String get answerPending => 'ستُرسل عند عودة الاتصال';

  @override
  String get answerCorrect => 'صحيحة';

  @override
  String get answerCorrectAnswer => 'الإجابة الصحيحة';

  @override
  String get answerWrong => 'خاطئة';

  @override
  String answerSemantics(String key, String text, String status) {
    return 'الإجابة $key: $text. $status';
  }

  @override
  String timerSemantics(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'بقيت $seconds ثانية',
      many: 'بقيت $seconds ثانية',
      few: 'بقيت $seconds ثوانٍ',
      two: 'بقيت ثانيتان',
      one: 'بقيت ثانية واحدة',
      zero: 'انتهى الوقت',
    );
    return '$_temp0';
  }

  @override
  String levelLabel(int level) {
    return 'المستوى $level';
  }

  @override
  String xpProgress(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString / $totalString نقطة خبرة';
  }

  @override
  String get youBadge => 'أنت';

  @override
  String get sampleCategoryScience => 'العلوم';

  @override
  String get sampleCategoryHistory => 'التاريخ';

  @override
  String get sampleCategoryFootball => 'كرة القدم';

  @override
  String sampleQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال',
      many: '$count سؤالًا',
      few: '$count أسئلة',
      two: 'سؤالان',
      one: 'سؤال واحد',
    );
    return '$_temp0';
  }

  @override
  String get sampleAnswerMercury => 'عطارد';

  @override
  String get sampleAnswerJupiter => 'المشتري';

  @override
  String get sampleAnswerMars => 'المريخ';

  @override
  String get sampleAnswerVenus => 'الزهرة';

  @override
  String get samplePlayerRania => 'رانيا منصور';

  @override
  String get samplePlayerKarim => 'كريم عودة';

  @override
  String get samplePlayerLina => 'لينا حداد';

  @override
  String get samplePlayerYousef => 'يوسف ناصر';

  @override
  String get answerKeys => 'أ,ب,ج,د';

  @override
  String get homeWelcome => 'أهلًا بك';

  @override
  String get homeGuestName => 'لاعب ضيف';

  @override
  String quickPlayOverline(int count) {
    return 'فردي · $count أسئلة';
  }

  @override
  String get quickPlayTitle => 'لعب سريع';

  @override
  String quickPlayBody(int seconds) {
    return 'فئات متنوّعة، $seconds ثانية لكل سؤال. حطّم أفضل سلسلة لك.';
  }

  @override
  String get chooseCategoryTitle => 'اختر فئة';

  @override
  String get chooseCategorySubtitle => 'لعب فردي على ذوقك';

  @override
  String get privateRoomTitle => 'غرفة خاصة';

  @override
  String get privateRoomSubtitle => 'أنشئ غرفة أو انضم برمز';

  @override
  String get comingSoon => 'قادم في تحديث لاحق.';

  @override
  String get soloGameTitle => 'لعب فردي';

  @override
  String get pickCategory => 'اختر فئة';

  @override
  String pickCategorySubtitle(int count, int seconds) {
    return '$count أسئلة، $seconds ثانية لكل سؤال.';
  }

  @override
  String get difficultyLabel => 'الصعوبة';

  @override
  String get difficultyEasy => 'سهل';

  @override
  String get difficultyMedium => 'متوسط';

  @override
  String get difficultyHard => 'صعب';

  @override
  String get categoryMixed => 'متنوّع';

  @override
  String get startButton => 'ابدأ';

  @override
  String startWithCount(int count) {
    return 'ابدأ · $count أسئلة';
  }

  @override
  String get chooseCategoryHint => 'اختر فئة لتبدأ';

  @override
  String startSummary(String category, String difficulty, int seconds) {
    return '$category · $difficulty · $seconds ثانية لكل سؤال';
  }

  @override
  String get categoryGeneral => 'معلومات عامة';

  @override
  String get categoryGeneralDesc => 'قليل من كل شيء';

  @override
  String get categoryScience => 'العلوم';

  @override
  String get categoryScienceDesc => 'الفضاء والأحياء والفيزياء';

  @override
  String get categoryHistory => 'التاريخ';

  @override
  String get categoryHistoryDesc => 'إمبراطوريات واختراعات وأحداث';

  @override
  String get categoryGeography => 'الجغرافيا';

  @override
  String get categoryGeographyDesc => 'دول وعواصم وخرائط';

  @override
  String get categorySports => 'الرياضة';

  @override
  String get categorySportsDesc => 'أرقام وفرق وقوانين';

  @override
  String get categoryTechnology => 'التقنية';

  @override
  String get categoryTechnologyDesc => 'أجهزة وبرمجة وويب';

  @override
  String get getReady => 'استعد';

  @override
  String get nextUp => 'التالي';

  @override
  String questionXofY(int number, int total) {
    return 'السؤال $number من $total';
  }

  @override
  String secondsOnClock(int seconds) {
    return '$seconds ثانية على المؤقت';
  }

  @override
  String get scoreLabel => 'النقاط';

  @override
  String get tapToLock => 'اضغط على إجابة لتثبيتها';

  @override
  String get feedbackCorrect => 'إجابة صحيحة!';

  @override
  String get feedbackIncorrect => 'إجابة خاطئة';

  @override
  String get feedbackTimeout => 'انتهى الوقت';

  @override
  String answeredIn(String seconds) {
    return 'أجبت خلال $seconds ثانية';
  }

  @override
  String answerWas(String answer) {
    return 'الإجابة هي $answer';
  }

  @override
  String nextQuestionIn(int seconds) {
    return 'السؤال التالي بعد $seconds ث';
  }

  @override
  String resultsIn(int seconds) {
    return 'النتيجة بعد $seconds ث';
  }

  @override
  String get reportQuestion => 'الإبلاغ عن السؤال';

  @override
  String get quitTitle => 'مغادرة اللعبة؟';

  @override
  String get quitBody => 'لن تُحفظ نتيجتك في هذه اللعبة.';

  @override
  String get quitConfirm => 'مغادرة';

  @override
  String get quitCancel => 'تابع اللعب';

  @override
  String get closeTooltip => 'إغلاق';

  @override
  String get backTooltip => 'رجوع';

  @override
  String get reportTitle => 'الإبلاغ عن السؤال';

  @override
  String get reportBody => 'ما المشكلة فيه؟ يصل بلاغك إلى فريق المحتوى.';

  @override
  String get reportReasonWrongAnswer => 'الإجابة خاطئة';

  @override
  String get reportReasonUnclear => 'السؤال غير واضح';

  @override
  String get reportReasonTypo => 'خطأ إملائي أو في الترجمة';

  @override
  String get reportReasonOffensive => 'مسيء أو غير لائق';

  @override
  String get reportReasonOther => 'سبب آخر';

  @override
  String get reportNoteHint => 'أضف ملاحظة (اختياري)';

  @override
  String get reportSend => 'إرسال البلاغ';

  @override
  String get reportThanks => 'شكرًا. سنراجع هذا السؤال.';

  @override
  String get loadErrorTitle => 'حدث خطأ ما';

  @override
  String get loadErrorBody => 'تعذّر تحميل الأسئلة. حاول مرة أخرى.';

  @override
  String get tryAgain => 'حاول مجددًا';

  @override
  String get soloResultsTitle => 'نتيجة اللعب الفردي';

  @override
  String get pointsLabel => 'نقطة';

  @override
  String yourBest(String score) {
    return 'أفضل نتيجة لك: $score';
  }

  @override
  String get newPersonalBest => 'رقم قياسي شخصي جديد';

  @override
  String get yourAnswers => 'إجاباتك';

  @override
  String correctOfTotal(int correct, int total) {
    return '$correct من $total صحيحة';
  }

  @override
  String get statCorrect => 'صحيحة';

  @override
  String get statAvgTime => 'متوسط وقت الإجابة';

  @override
  String get statBestStreak => 'أفضل سلسلة';

  @override
  String get secondsUnit => 'ث';

  @override
  String get homeButton => 'الرئيسية';

  @override
  String get playAgain => 'العب مجددًا';

  @override
  String get changeCategory => 'تغيير الفئة';

  @override
  String get practiceNote => 'نتائج التدريب بتضل على هالجهاز.';

  @override
  String questionShort(int number) {
    return 'س$number';
  }

  @override
  String get splashTagline => 'فكّر بسرعة. اربح أسرع.';

  @override
  String get splashLoading => 'جارٍ التحميل…';

  @override
  String get splashErrorTitle => 'تعذّر تحميل ملفك';

  @override
  String get connectionErrorBody => 'تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get onboardingHeadline => 'معارك أسئلة سريعة.\n15 ثانية لتثبت نفسك.';

  @override
  String get onboardingBody => 'العب وحدك أو تحدَّ أصدقاءك برمز غرفة.';

  @override
  String get playAsGuest => 'العب كضيف';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get connectingGoogle => 'جارٍ الاتصال بـ Google…';

  @override
  String get signInCancelledTitle => 'أُلغي تسجيل الدخول';

  @override
  String get signInCancelledBody =>
      'لا مشكلة. حاول مرة أخرى، أو العب كضيف وسجّل الدخول لاحقًا.';

  @override
  String get signInErrorTitle => 'تعذّر تسجيل الدخول بـ Google';

  @override
  String get guestErrorTitle => 'تعذّر بدء جلسة الضيف';

  @override
  String get providerDisabledBody => 'طريقة تسجيل الدخول هذه غير مفعّلة بعد.';

  @override
  String get legalNotice => 'بالمتابعة، أنت توافق على الشروط وسياسة الخصوصية.';

  @override
  String get homeWelcomeBack => 'أهلًا بعودتك';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get settingsTooltip => 'الإعدادات';

  @override
  String get editNameTooltip => 'تعديل الاسم';

  @override
  String get changeAvatarTooltip => 'تغيير الصورة الرمزية';

  @override
  String get nameHelper =>
      'من 3 إلى 16 حرفًا. أحرف وأرقام ومسافات. يظهر في لوحات المتصدرين.';

  @override
  String get nameInvalid => 'استخدم من 3 إلى 16 حرفًا أو رقمًا أو مسافة.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get statsTitle => 'الإحصاءات';

  @override
  String get statGamesPlayed => 'مباريات لُعبت';

  @override
  String get statWins => 'انتصارات';

  @override
  String get statBestScore => 'أفضل نتيجة';

  @override
  String get statsNote => 'تتحدّث الإحصاءات من المباريات عبر الإنترنت.';

  @override
  String get guestBannerTitle => 'تلعب كضيف';

  @override
  String get guestBannerBody => 'اربط حساب Google لتحتفظ بتقدّمك على أي جهاز.';

  @override
  String get linkGoogle => 'ربط حساب Google';

  @override
  String get linkSuccess => 'تم ربط حساب Google.';

  @override
  String get linkInUseTitle => 'حساب Google هذا مستخدم بالفعل';

  @override
  String get linkInUseBody =>
      'إنه مرتبط بحساب آخر في مايند رش. هل تريد الانتقال إليه؟ سيُفقد تقدّمك كضيف على هذا الجهاز.';

  @override
  String get switchAccount => 'تبديل الحساب';

  @override
  String get avatarSheetTitle => 'اختر صورة رمزية';

  @override
  String get saveFailed => 'تعذّر الحفظ. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get genericError => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsGame => 'اللعبة';

  @override
  String get settingsGeneral => 'عام';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get soundEffects => 'المؤثرات الصوتية';

  @override
  String get music => 'الموسيقى';

  @override
  String get haptics => 'الاهتزاز';

  @override
  String get language => 'اللغة';

  @override
  String get languageSheetBody =>
      'يتحوّل التطبيق كله إلى هذه اللغة واتجاه القراءة.';

  @override
  String get done => 'تم';

  @override
  String get privacy => 'الخصوصية';

  @override
  String get helpSupport => 'المساعدة والدعم';

  @override
  String get signedInWithGoogle => 'مسجّل الدخول بـ Google';

  @override
  String get guestAccount => 'حساب ضيف';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteTitle => 'حذف حسابك؟';

  @override
  String get deleteBody =>
      'سيؤدي هذا إلى حذف ملفك ونقاط خبرتك وعملاتك وصورك الرمزية وسجلّك في لوحات المتصدرين نهائيًا. لا يمكن التراجع عن ذلك.';

  @override
  String get keepAccount => 'الإبقاء على حسابي';

  @override
  String get guestSignOutTitle => 'تسجيل الخروج من حساب الضيف؟';

  @override
  String get guestSignOutBody =>
      'لا يمكن استعادة تقدّم الضيف بعد تسجيل الخروج. اربط حساب Google أولًا لتحتفظ به.';

  @override
  String versionLabel(String version) {
    return 'مايند رش v$version';
  }

  @override
  String get privacyWhatWeStore => 'ما نحفظه';

  @override
  String get privacyProfileTitle => 'ملفك الشخصي';

  @override
  String get privacyProfileBody =>
      'الاسم والصورة الرمزية والمستوى. يظهر اسمك في لوحات المتصدرين وفي الغرف.';

  @override
  String get privacyActivityTitle => 'نشاط اللعب';

  @override
  String get privacyActivityBody =>
      'النتائج ونقاط الخبرة والعملات، ليُحفظ تقدّمك.';

  @override
  String get privacyGoogleTitle => 'تسجيل الدخول بـ Google';

  @override
  String get privacyGoogleBody =>
      'بريدك واسمك فقط إذا سجّلت الدخول بـ Google. الضيوف لا يشاركون أي شيء.';

  @override
  String get privacyDocuments => 'المستندات';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsOfService => 'شروط الخدمة';

  @override
  String get privacyYourData => 'بياناتك';

  @override
  String get deleteAccountAndData => 'حذف الحساب والبيانات';

  @override
  String get helpCommon => 'أسئلة شائعة';

  @override
  String get faqRoomQ => 'كيف أنضم إلى غرفة صديقي؟';

  @override
  String get faqRoomA =>
      'الغرف الخاصة قادمة في تحديث قريب. ستُدخل الرمز المكوّن من 6 خانات الذي يرسله صديقك.';

  @override
  String get faqCoinsQ => 'كيف أكسب العملات؟';

  @override
  String get faqCoinsA =>
      'تأتي العملات من المباريات عبر الإنترنت والمكافآت اليومية، وهي قادمة في تحديث قريب.';

  @override
  String get faqOfflineQ => 'ماذا يحدث إذا انقطع الاتصال؟';

  @override
  String get faqOfflineA =>
      'في المباراة، تستمر الجولة. إذا عدت قبل انتهاء الوقت، تُحتسب إجابتك.';

  @override
  String get faqProgressQ => 'تقدّمي مفقود';

  @override
  String get faqProgressA =>
      'تقدّم الضيف يبقى على جهاز واحد. اربط حساب Google من الإعدادات لتحتفظ به في كل مكان.';

  @override
  String get stillNeedHelp => 'ما زلت بحاجة إلى مساعدة؟';

  @override
  String get helpReplyTime => 'يردّ فريقنا عادةً خلال يوم.';

  @override
  String get contactSupport => 'تواصل مع الدعم';

  @override
  String get onboardingTeaser => 'أيّ كوكب له أقصر يوم؟';

  @override
  String get linkShort => 'ربط';

  @override
  String get popupBlockedTitle => 'نافذة تسجيل الدخول محجوبة';

  @override
  String get popupBlockedBody =>
      'اسمح بالنوافذ المنبثقة لهذا الموقع في متصفحك، ثم حاول مرة أخرى.';

  @override
  String get privateRoomSheetBody => 'العب مع أصدقائك برمز غرفة قصير.';

  @override
  String get createRoomTitle => 'إنشاء غرفة';

  @override
  String get createRoomSubtitle => 'حدّد القواعد واحصل على رمز وادعُ أصدقاءك';

  @override
  String get joinRoomTitle => 'الانضمام إلى غرفة';

  @override
  String get joinRoomSubtitle => 'أدخل الرمز المكوّن من 6 خانات من صديقك';

  @override
  String get roomSettingsTitle => 'إعدادات الغرفة';

  @override
  String get roomSettingsBody =>
      'أنت المضيف. يمكنك بدء المباراة عندما يكون صديق واحد على الأقل جاهزًا.';

  @override
  String get numberOfQuestions => 'عدد الأسئلة';

  @override
  String secondsEach(int seconds) {
    return '$seconds ثانية لكل سؤال';
  }

  @override
  String get categoryLabel => 'الفئة';

  @override
  String get categoryHint => 'فئة واحدة أو مزيج';

  @override
  String get maxPlayers => 'أقصى عدد للاعبين';

  @override
  String maxPlayersHint(int min, int max) {
    return 'من $min إلى $max، وأنت منهم';
  }

  @override
  String get createRoomButton => 'إنشاء الغرفة';

  @override
  String get decrease => 'إنقاص';

  @override
  String get increase => 'زيادة';

  @override
  String get roomCreatedOverline => 'تم إنشاء الغرفة';

  @override
  String get inviteFriends => 'ادعُ أصدقاءك';

  @override
  String get inviteFriendsBody =>
      'شارك هذا الرمز. يُدخله أصدقاؤك من خيار الانضمام إلى غرفة.';

  @override
  String questionsChip(int count) {
    return '$count أسئلة';
  }

  @override
  String upToPlayers(int count) {
    return 'حتى $count لاعبين';
  }

  @override
  String get codeValidity => 'يعمل حتى تبدأ المباراة أو تُغلق الغرفة.';

  @override
  String get copy => 'نسخ';

  @override
  String get share => 'مشاركة';

  @override
  String get codeCopied => 'تم نسخ الرمز';

  @override
  String get goToLobby => 'إلى غرفة الانتظار';

  @override
  String shareMessage(String code) {
    return 'انضم إلى غرفتي في مايند رش! الرمز: $code';
  }

  @override
  String get enterRoomCode => 'أدخل رمز الغرفة';

  @override
  String get enterRoomCodeBody => 'اطلب من صديقك الرمز المكوّن من 6 خانات.';

  @override
  String get roomCodeField => 'رمز الغرفة';

  @override
  String get joinButton => 'انضم إلى الغرفة';

  @override
  String get joining => 'جارٍ الانضمام…';

  @override
  String get errNotFoundTitle => 'لا توجد غرفة بهذا الرمز';

  @override
  String get errNotFoundBody => 'تأكّد من الرمز مع صديقك وحاول مرة أخرى.';

  @override
  String get errFullTitle => 'هذه الغرفة ممتلئة';

  @override
  String get errFullBody =>
      'كل الأماكن مشغولة. اطلب من المضيف إفساح مكان، أو أنشئ غرفتك.';

  @override
  String get errExpiredTitle => 'انتهت صلاحية هذه الغرفة';

  @override
  String get errExpiredBody =>
      'أغلقها المضيف أو بقيت دون نشاط مدة طويلة. اطلب رمزًا جديدًا من صديقك.';

  @override
  String get errStartedTitle => 'بدأت هذه المباراة بالفعل';

  @override
  String get errStartedBody =>
      'لا يمكن الانضمام أثناء المباراة. اطلب من المضيف دعوتك إلى الجولة التالية، أو أنشئ غرفتك.';

  @override
  String get lobbyTitle => 'غرفة الانتظار';

  @override
  String get roomCodeLabel => 'رمز الغرفة';

  @override
  String get playersTitle => 'اللاعبون';

  @override
  String get hostBadge => 'المضيف';

  @override
  String get ready => 'جاهز';

  @override
  String get notReady => 'غير جاهز';

  @override
  String get waitingForPlayer => 'بانتظار لاعب…';

  @override
  String get startMatch => 'ابدأ المباراة';

  @override
  String get imReady => 'أنا جاهز';

  @override
  String get cancelReady => 'إلغاء الجاهزية';

  @override
  String get leaveRoom => 'مغادرة الغرفة';

  @override
  String waitingForReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بانتظار جاهزية $count لاعبًا',
      few: 'بانتظار جاهزية $count لاعبين',
      two: 'بانتظار جاهزية لاعبَين',
      one: 'بانتظار جاهزية لاعب واحد',
    );
    return '$_temp0';
  }

  @override
  String get needOneFriend => 'ادعُ صديقًا واحدًا على الأقل لتبدأ';

  @override
  String everyoneReady(int count, int max) {
    return 'الجميع جاهزون · $count/$max';
  }

  @override
  String get hostStartsHint => 'تبدأ المباراة عندما يضغط المضيف «ابدأ»';

  @override
  String waitingForHost(String name) {
    return 'بانتظار أن يبدأ $name…';
  }

  @override
  String get answerLockedTitle => 'تم تثبيت الإجابة';

  @override
  String get waitingOthers => 'بانتظار بقية اللاعبين…';

  @override
  String answeredOfPlayers(int answered, int total) {
    return 'أجاب $answered من $total';
  }

  @override
  String gotItRight(int correct, int total) {
    return '$correct من $total أجابوا بشكل صحيح';
  }

  @override
  String get sendingAnswer => 'ستُرسل إجابتك فور عودتك';

  @override
  String get leaveMatchTitle => 'مغادرة المباراة؟';

  @override
  String get leaveMatchBody => 'ستغادر الغرفة، ويكمل الآخرون اللعب.';

  @override
  String get matchResultsTitle => 'نتائج المباراة';

  @override
  String playersCountChip(int count) {
    return '$count لاعبين';
  }

  @override
  String get yourResult => 'نتيجتك';

  @override
  String rankOf(String rank, int total) {
    return 'المركز $rank من $total';
  }

  @override
  String correctOf(int correct, int total) {
    return '$correct / $total صحيحة';
  }

  @override
  String get rematch => 'مباراة أخرى';

  @override
  String get rematchWaiting => 'بانتظار أن يبدأ المضيف مباراة أخرى…';

  @override
  String get roomGoneTitle => 'الغرفة لم تعد متاحة';

  @override
  String get roomGoneBody =>
      'أُغلقت الغرفة. يمكنك الانضمام إلى غرفة أخرى أو اللعب وحدك.';

  @override
  String get backToHome => 'العودة إلى الرئيسية';

  @override
  String get chooseNameTitle => 'ما اسمك؟';

  @override
  String get chooseNameBody =>
      'يظهر اسمك في الغرف ولوحات المتصدرين، ويمكنك تغييره لاحقًا من صفحة حسابك.';

  @override
  String get later => 'لاحقًا';

  @override
  String get missionsTitle => 'المهام والمكافآت';

  @override
  String get dailyRewardTitle => 'المكافأة اليومية';

  @override
  String dailyRewardReady(int day, int coins) {
    return 'اليوم $day من 7 · ‎+$coins كوينز اليوم';
  }

  @override
  String dailyRewardClaimed(int day, int next) {
    return 'اليوم $day من 7 · ارجع بكرة لليوم $next';
  }

  @override
  String dailyRewardShort(int day, int coins) {
    return 'اليوم $day · ‎+$coins كوينز';
  }

  @override
  String dayNumber(int day) {
    return 'اليوم $day';
  }

  @override
  String get claim => 'استلم';

  @override
  String get claimed => 'تم الاستلام';

  @override
  String get dailyMissions => 'المهام اليومية';

  @override
  String resetsIn(String time) {
    return 'بتتجدد بعد $time';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$hس $mد';
  }

  @override
  String durationDaysHours(int d, int h) {
    return '$dي $hس';
  }

  @override
  String get missionCorrect15 => 'جاوب 15 سؤال صح';

  @override
  String get missionPlay3 => 'العب 3 جولات';

  @override
  String get missionStreak5 => 'جاوب 5 صح ورا بعض';

  @override
  String get missionRoomWin1 => 'اربح مباراة بغرفة خاصة';

  @override
  String xpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String get todayTitle => 'اليوم';

  @override
  String get allMissions => 'كل المهام';

  @override
  String get weeklyLeaderboard => 'ترتيب الأسبوع';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get missionComplete => 'خلصت المهمة!';

  @override
  String get xpLabel => 'XP';

  @override
  String get coinsLabel => 'كوينز';

  @override
  String get collect => 'تمام';

  @override
  String get periodWeekly => 'أسبوعي';

  @override
  String get periodAllTime => 'كل الأوقات';

  @override
  String get allTimeSubtitle => 'أعلى المجاميع من البداية';

  @override
  String get leaderboardEmptyWeekTitle => 'لسا ما في نقاط هالأسبوع';

  @override
  String get leaderboardEmptyWeekBody =>
      'الترتيب بلّش من جديد. العب جولة وخد المركز الأول.';

  @override
  String get leaderboardEmptyTitle => 'لسا ما في نقاط';

  @override
  String get leaderboardEmptyBody => 'العب جولة عشان تطلع بالترتيب.';

  @override
  String get loadFailed => 'ما قدرنا نحمّل. تأكد من النت.';

  @override
  String get rewardsTitle => 'المكافآت';

  @override
  String get rewardSaving => 'عم نحفظ مكافآتك…';

  @override
  String get rewardOffline => 'ما في نت، فمكافآت هالجولة ما انحفظت.';

  @override
  String get rewardFailed => 'ما قدرنا نحفظ المكافآت هالمرة.';

  @override
  String get dailyXpCapReached =>
      'وصلت حد الـ XP اليومي من الجولات. الكوينز لسا بتنحسب.';

  @override
  String levelUp(int level) {
    return 'طلعت مستوى! صرت بالمستوى $level';
  }

  @override
  String get claimFailed => 'ما زبط الاستلام. جرّب كمان مرة.';

  @override
  String get shopTitle => 'المتجر';

  @override
  String get shopTooltip => 'افتح المتجر';

  @override
  String get shopAvatars => 'أفاتارات';

  @override
  String get shopFrames => 'إطارات';

  @override
  String get shopYourLook => 'شكلك الحالي';

  @override
  String get shopPickHint => 'اضغط على أي قطعة عشان تشوفها عليك';

  @override
  String get shopEquipped => 'مفعّل';

  @override
  String get shopEquip => 'فعّله';

  @override
  String get shopOwned => 'عندك';

  @override
  String get shopFree => 'مجاني';

  @override
  String shopPrice(String price) {
    return '$price كوينز';
  }

  @override
  String shopBuyFor(String price) {
    return 'افتحه بـ $price';
  }

  @override
  String get shopBuy => 'افتح';

  @override
  String shopNeedMore(String missing) {
    return 'بدك $missing كوينز كمان';
  }

  @override
  String shopConfirmTitle(String name) {
    return 'تفتح $name؟';
  }

  @override
  String shopConfirmBody(String price) {
    return 'رح ينخصم $price كوينز من رصيدك.';
  }

  @override
  String shopUnlocked(String name) {
    return 'فتحت $name!';
  }

  @override
  String get shopOffline => 'ما في نت. اتصل عشان تشتري.';

  @override
  String get shopFailed => 'ما زبط الشراء، جرّب كمان مرة.';

  @override
  String avatarName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'slash': 'برق',
      'wave': 'موجة',
      'peak': 'قمة',
      'orbit': 'مدار',
      'grid': 'شبكة',
      'hex': 'سداسي',
      'nova': 'نوفا',
      'pulse': 'نبض',
      'comet': 'مذنّب',
      'prism': 'ماسة',
      'atom': 'ذرّة',
      'crown': 'تاج',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String frameName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'none': 'بدون إطار',
      'violet': 'بنفسجي',
      'cyan': 'سماوي',
      'ember': 'جمر',
      'gold': 'ذهبي',
      'aurora': 'شفق',
      'spectrum': 'طيف',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get linkFailed => 'ما قدرنا نفتح الرابط.';

  @override
  String emailUs(String email) {
    return 'راسلنا على $email';
  }
}
