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
  String get practiceNote =>
      'نقاط الخبرة والعملات تأتي مع الحسابات في تحديث لاحق.';

  @override
  String questionShort(int number) {
    return 'س$number';
  }
}
