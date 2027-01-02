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
  String get mapStatus => 'تصل في المرحلة 02';

  @override
  String get mapOptions => 'خيارات الخريطة';

  @override
  String get mapDataBody =>
      'تعرض المرحلة 02 هنا خريطة العراق من OpenStreetMap. الطريق الذي تراه الآن رسم توضيحي وليس خريطة.';

  @override
  String get mapExpand => 'إظهار مساحة أكبر من الخريطة';

  @override
  String get mapCollapse => 'إظهار مساحة أقل من الخريطة';

  @override
  String get myLocation => 'موقعي';

  @override
  String get locationOffTitle => 'الموقع غير متاح بعد';

  @override
  String get locationOffBody =>
      'سيطلب درب إذن استخدام موقعك عند وصول الخريطة الحية في المرحلة 02. اكتب الآن المكان الذي تنطلق منه.';

  @override
  String get searchHintDestination => 'ابحث عن وجهة';

  @override
  String get searchHintOrigin => 'ابحث عن نقطة انطلاق';

  @override
  String get searchClear => 'مسح النص';

  @override
  String get searchUseAsDestination => 'اجعله الوجهة';

  @override
  String get searchUseAsOrigin => 'اجعله نقطة الانطلاق';

  @override
  String get searchPending =>
      'يصل البحث عن الأماكن في المرحلة 03. الآن يحفظ درب الاسم الذي تكتبه، من دون موقعه.';

  @override
  String get recentTitle => 'الأخيرة';

  @override
  String get recentEmptyTitle => 'لا توجد أماكن أخيرة';

  @override
  String get recentEmptyBody => 'ستظهر هنا الأماكن التي تدخلها.';

  @override
  String get recentOffBody => 'أوقفت حفظ الأماكن الأخيرة من صفحة حسابي.';

  @override
  String recentRemove(String name) {
    return 'حذف $name من الأخيرة';
  }

  @override
  String get tripTitle => 'رحلتك';

  @override
  String get tripFrom => 'من';

  @override
  String get tripTo => 'إلى';

  @override
  String get tripOriginEmpty => 'اختر نقطة الانطلاق';

  @override
  String get tripDestinationEmpty => 'اختر الوجهة';

  @override
  String get tripSwap => 'تبديل الانطلاق والوجهة';

  @override
  String get tripClear => 'مسح';

  @override
  String get tripClearLabel => 'مسح الرحلة';

  @override
  String get tripPlanRoute => 'خطط الطريق';

  @override
  String get tripReadyTitle => 'رحلتك جاهزة';

  @override
  String get tripReadyBody =>
      'لا يستطيع درب حساب الطريق بعد. تضيف المرحلة 04 الطرق وبدائلها والإرشاد خطوة بخطوة.';

  @override
  String get reportsTitle => 'بلاغات الطريق';

  @override
  String get reportsPendingTitle => 'الإبلاغ غير متاح بعد';

  @override
  String get reportsPendingBody => 'يصل إرسال البلاغات وعرضها في المرحلة 07.';

  @override
  String get reportsPlanned => 'ما ستتمكن من الإبلاغ عنه';

  @override
  String get reportTraffic => 'ازدحام';

  @override
  String get reportTrafficBody => 'سير بطيء أو متوقف';

  @override
  String get reportAccident => 'حادث';

  @override
  String get reportAccidentBody => 'تصادم أو مركبة متوقفة';

  @override
  String get reportHazard => 'خطر';

  @override
  String get reportHazardBody => 'حفر أو مياه أو عوائق';

  @override
  String get reportClosure => 'إغلاق';

  @override
  String get reportClosureBody => 'طريق أو جسر أو مسار لا يمكن عبوره';

  @override
  String get profileTitle => 'حسابي';

  @override
  String get profileGuest => 'زائر';

  @override
  String get profileGuestBody =>
      'تستخدم درب من دون حساب. تصل الحسابات في المرحلة 06.';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get settingsSystem => 'تلقائي';

  @override
  String get settingsLight => 'فاتح';

  @override
  String get settingsDark => 'داكن';

  @override
  String get settingsPrivacy => 'الخصوصية';

  @override
  String get settingsKeepRecent => 'حفظ الأماكن الأخيرة';

  @override
  String get settingsKeepRecentBody => 'لتختارها بسرعة لاحقًا';

  @override
  String get settingsClearRecent => 'مسح الأماكن الأخيرة';

  @override
  String settingsRecentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مكان محفوظ',
      many: '$count مكانًا محفوظًا',
      few: '$count أماكن محفوظة',
      two: 'مكانان محفوظان',
      one: 'مكان واحد محفوظ',
      zero: 'لا شيء محفوظ',
    );
    return '$_temp0';
  }

  @override
  String get privacyNoCollection => 'لا يجمع درب بياناتك';

  @override
  String get privacyNoCollectionBody =>
      'لا تستخدم هذه النسخة موقعك ولا تتصل بأي خادم.';

  @override
  String get clearRecentTitle => 'مسح الأماكن الأخيرة؟';

  @override
  String get clearRecentBody =>
      'ستُحذف الأماكن المحفوظة على هذا الجهاز، ولا يمكن التراجع.';

  @override
  String get clearRecentConfirm => 'مسح';

  @override
  String get settingsAbout => 'حول درب';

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

  @override
  String get mapTitle => 'الخريطة الحية';

  @override
  String get startTitle => 'نقطة الانطلاق';

  @override
  String get startUnknown => 'موقعك غير متاح بعد';

  @override
  String get startUnset => 'لم تحدد نقطة الانطلاق';

  @override
  String get startSet => 'حدد';

  @override
  String get startChange => 'تغيير';

  @override
  String get destinationTitle => 'الوجهة';

  @override
  String get roadTitle => 'على الطريق';

  @override
  String get roadEmptyTitle => 'لا توجد بلاغات';

  @override
  String get roadEmptyBody => 'تصل بلاغات السائقين في المرحلة 07.';

  @override
  String get tripOpen => 'افتح الرحلة';

  @override
  String get tripRoutes => 'الطرق';

  @override
  String get tripRoutesEmpty => 'لا توجد طرق بعد';

  @override
  String get tripRoutesBody => 'تعرضها المرحلة 04 هنا بالوقت والمسافة.';

  @override
  String get tripRecentDestination => 'اضغط مكانًا ليصبح وجهتك.';

  @override
  String get tripRecentOrigin => 'اضغط مكانًا لتنطلق منه.';

  @override
  String get tripRecentChange => 'اضغط مكانًا لتغيير وجهتك.';

  @override
  String get reportsHow => 'كيف سيعمل الإبلاغ';

  @override
  String get reportsStepChoose => 'اختر ما تراه على الطريق';

  @override
  String get reportsStepPlace => 'أكد مكانه';

  @override
  String get reportsStepConfirm => 'يؤكده السائقون الآخرون أو ينفونه';

  @override
  String get reportsCovers => 'ما يشمله';

  @override
  String get reportTrafficSlow => 'سير بطيء';

  @override
  String get reportTrafficStanding => 'سير متوقف تمامًا';

  @override
  String get reportTrafficQueue => 'طابور عند جسر أو تقاطع';

  @override
  String get reportAccidentCrash => 'تصادم';

  @override
  String get reportAccidentStopped => 'مركبة متوقفة على الطريق';

  @override
  String get reportAccidentEmergency => 'فرق الطوارئ في المكان';

  @override
  String get reportHazardSurface => 'حفر أو طريق متضرر';

  @override
  String get reportHazardWater => 'مياه على الطريق';

  @override
  String get reportHazardObstacle => 'عوائق أو حيوان';

  @override
  String get reportClosureRoad => 'طريق مغلق';

  @override
  String get reportClosureBridge => 'جسر مغلق';

  @override
  String get reportClosureLane => 'مسار مغلق أو تحويلة';

  @override
  String get galleryLogo => 'الشعار';
}
