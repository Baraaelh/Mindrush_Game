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
}
