// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'درب';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get navMap => 'الخريطة';

  @override
  String get navTrip => 'الرحلة';

  @override
  String get navReports => 'البلاغات';

  @override
  String get navProfile => 'حسابي';

  @override
  String get mainNavigation => 'التنقل الرئيسي';

  @override
  String get back => 'رجوع';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get saveFailed =>
      'تعذّر حفظ هذا على جهازك، وسيعود كما كان عند إغلاق درب.';

  @override
  String get searchOpen => 'إلى أين؟';

  @override
  String get mapPendingTitle => 'الخريطة غير متصلة بعد';

  @override
  String get mapPendingBody =>
      'في المرحلة 02 تظهر هنا خريطة العراق الحية من بيانات OpenStreetMap.';

  @override
  String get homeNoDestination => 'لم تحدد وجهة بعد';

  @override
  String get homeDestination => 'الوجهة';

  @override
  String get homePlanTrip => 'خطط لرحلة';

  @override
  String get homeOpenTrip => 'افتح الرحلة';

  @override
  String get searchTitleDestination => 'الوجهة';

  @override
  String get searchTitleOrigin => 'نقطة الانطلاق';

  @override
  String get searchHint => 'مكان أو شارع أو معلم';

  @override
  String get searchClear => 'مسح النص';

  @override
  String searchUseAsDestination(String query) {
    return 'اجعل «$query» وجهتك';
  }

  @override
  String searchUseAsOrigin(String query) {
    return 'انطلق من «$query»';
  }

  @override
  String get searchPending =>
      'البحث عن الأماكن يصل في المرحلة 03. حتى ذلك الحين يحفظ درب الاسم كما تكتبه ولا يستطيع تحديد موقعه.';

  @override
  String get searchRecent => 'الأخيرة';

  @override
  String get searchRecentEmpty => 'ستظهر هنا الأسماء التي تدخلها.';

  @override
  String searchRemoveRecent(String query) {
    return 'حذف «$query» من الأخيرة';
  }

  @override
  String get tripTitle => 'الرحلة';

  @override
  String get tripFrom => 'من';

  @override
  String get tripTo => 'إلى';

  @override
  String get tripSetOrigin => 'حدد نقطة الانطلاق';

  @override
  String get tripSetDestination => 'حدد الوجهة';

  @override
  String get tripSwap => 'تبديل الانطلاق والوجهة';

  @override
  String get tripClear => 'مسح الرحلة';

  @override
  String get tripPendingTitle => 'حساب الطرق غير متاح بعد';

  @override
  String get tripPendingBody =>
      'تضيف المرحلة 04 حساب الطريق والإرشاد خطوة بخطوة للرحلة التي تحددها هنا.';

  @override
  String get reportsTitle => 'البلاغات';

  @override
  String get reportsPendingTitle => 'الإبلاغ غير متاح بعد';

  @override
  String get reportsPendingBody =>
      'تتيح المرحلة 07 للسائقين إرسال البلاغات وتأكيدها. لا توجد بلاغات لعرضها حتى ذلك الحين.';

  @override
  String get reportsPlanned => 'ما سيبلّغ عنه السائقون';

  @override
  String get reportTraffic => 'ازدحام';

  @override
  String get reportTrafficBody => 'سير بطيء أو متوقف';

  @override
  String get reportAccident => 'حادث';

  @override
  String get reportAccidentBody => 'تصادم أو مركبة متوقفة على الطريق';

  @override
  String get reportHazard => 'خطر';

  @override
  String get reportHazardBody => 'حفر أو مياه أو عوائق';

  @override
  String get reportClosure => 'إغلاق طريق';

  @override
  String get reportClosureBody => 'طريق أو جسر أو مسار لا يمكن عبوره';

  @override
  String get profileTitle => 'حسابي';

  @override
  String get profileAccount => 'الحساب';

  @override
  String get profileAccountTitle => 'تستخدم درب من دون حساب';

  @override
  String get profileAccountBody =>
      'تبقى إعداداتك على هذا الجهاز. تصل الحسابات في المرحلة 06.';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get settingsSystem => 'النظام';

  @override
  String get settingsLight => 'فاتح';

  @override
  String get settingsDark => 'داكن';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsData => 'المحفوظ على هذا الجهاز';

  @override
  String get settingsClearRecent => 'مسح عمليات البحث الأخيرة';

  @override
  String settingsRecentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اسم محفوظ',
      many: '$count اسمًا محفوظًا',
      few: '$count أسماء محفوظة',
      two: 'اسمان محفوظان',
      one: 'اسم واحد محفوظ',
      zero: 'لا شيء محفوظ',
    );
    return '$_temp0';
  }

  @override
  String get clearRecentTitle => 'مسح عمليات البحث الأخيرة؟';

  @override
  String get clearRecentBody =>
      'سيُحذف ما حُفظ من أسماء على هذا الجهاز، ولا يمكن التراجع.';

  @override
  String get clearRecentConfirm => 'مسح';

  @override
  String get settingsAbout => 'حول التطبيق';

  @override
  String get aboutVersion => 'الإصدار';

  @override
  String get aboutEnvironment => 'بيئة التشغيل';

  @override
  String get aboutLicences => 'تراخيص المصادر المفتوحة';

  @override
  String get aboutGallery => 'نظام التصميم';

  @override
  String get startupErrorTitle => 'تعذّر تشغيل درب';

  @override
  String get startupErrorStorage =>
      'تعذّرت قراءة الإعدادات المحفوظة على هذا الجهاز.';

  @override
  String get startupErrorConfiguration =>
      'هذه النسخة غير مهيأة بشكل صحيح. ثبّت نسخة أخرى.';

  @override
  String get startupErrorUnknown => 'حدث خطأ غير متوقع.';

  @override
  String get notFoundTitle => 'هذه الصفحة غير موجودة';

  @override
  String get notFoundBody => 'ربما يكون الرابط قديمًا أو مكتوبًا بشكل خاطئ.';

  @override
  String get notFoundAction => 'اذهب إلى الخريطة';

  @override
  String get galleryColours => 'الألوان';

  @override
  String get galleryType => 'الخطوط';

  @override
  String get galleryActions => 'الأزرار';

  @override
  String get galleryInputs => 'الإدخال';

  @override
  String get gallerySurfaces => 'الأسطح';

  @override
  String get gallerySample => 'كل درب يبدأ من البيت';
}
