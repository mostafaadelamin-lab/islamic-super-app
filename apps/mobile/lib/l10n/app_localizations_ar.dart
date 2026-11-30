// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get aboutFonts =>
      'الخطوط: خط المصحف — خط مجمع الملك فهد (حفص، الإصدار ١٨) دون أي تعديل وفق رخصة المجمع؛ خط الواجهة — IBM Plex Sans Arabic، وخط صفحات «الصحابة والقصص» — Amiri، وكلاهما برخصة SIL المفتوحة ١٫١.';

  @override
  String get aboutOpenSource => 'مفتوح المصدر ومجاني للأبد. بلا تتبع ولا إعلانات ولا مشتريات داخل التطبيق.';

  @override
  String get aboutPages =>
      'صفحات المصحف وأسطره: مصحف المدينة، طبعة مجمع الملك فهد الجديدة (١٤٤١هـ)، وتقسيم الأسطر عبر quran-madina-html (رخصة الوقف العامة ٢٫٠) مع مطابقته ببيانات المجمع للصفحات والأسطر.';

  @override
  String get aboutPrayerAlgo =>
      'تُحسب المواقيت على الجهاز بالمعادلات الفلكية المعيارية (ميوس / المرصد البحري الأمريكي) وتُقارن بمكتبة adhan-js المستقلة.';

  @override
  String get aboutProofBody =>
      'من أين أخذنا القرآن والتفسير والحديث وكل صوت في التطبيق، مع البصمات التي تثبت المطابقة مع المصدر، وكيف تتأكد بنفسك.';

  @override
  String get aboutProofOpen => 'افتح صفحة المصادر والإثبات';

  @override
  String get aboutProofTitle => 'المصادر والإثبات';

  @override
  String get aboutQuranText =>
      'نص القرآن: مجمع الملك فهد لطباعة المصحف الشريف، بيانات حفص العثمانية الإصدار ١٨ (hafsData_v18.json)، رواية حفص عن عاصم. مضمَّن كما نشره المجمع حرفيًا (حُذف رقم الآية الملحق فقط)، ويُتحقق منه ببصمة SHA-256.';

  @override
  String get aboutTranslation =>
      'الترجمة الإنجليزية: صحيح إنترناشونال عبر quran-json 3.1.2 (مراجعة الترخيص قيد الإجراء).';

  @override
  String get aboutTzdb => 'المناطق الزمنية: قاعدة بيانات IANA (ملكية عامة) عبر حزمة timezone.';

  @override
  String aboutVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get accountEmail => 'البريد الإلكتروني';

  @override
  String get accountErrAuth => 'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get accountErrEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get accountErrOffline => 'تعذّر الوصول إلى الخادم. تحقّق من اتصالك بالإنترنت ومن عنوان الخادم.';

  @override
  String get accountErrPassword => 'يجب ألا تقل كلمة المرور عن ١٠ أحرف';

  @override
  String get accountErrRateLimit => 'محاولات كثيرة. انتظر دقيقة ثم أعد المحاولة.';

  @override
  String accountErrServer(String code) {
    return 'خطأ في الخادم ($code)';
  }

  @override
  String get accountErrSession => 'انتهت الجلسة. سجّل الدخول مرة أخرى.';

  @override
  String get accountErrTaken => 'هذا البريد مسجّل مسبقًا';

  @override
  String accountLastSync(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get accountLogin => 'تسجيل الدخول';

  @override
  String get accountLogout => 'تسجيل الخروج';

  @override
  String get accountOptional => 'الحساب اختياري، وكل الميزات تعمل دون اتصال من غيره.';

  @override
  String get accountPassword => 'كلمة المرور';

  @override
  String get accountRegister => 'إنشاء حساب';

  @override
  String get accountRegistered => 'تم إنشاء الحساب. يمكنك تسجيل الدخول الآن.';

  @override
  String get accountSaveServer => 'حفظ العنوان';

  @override
  String get accountServerInvalid => 'أدخل عنوانًا يبدأ بـ http:// أو https://';

  @override
  String get accountServerSaved => 'تم حفظ عنوان الخادم';

  @override
  String get accountServerUrl => 'عنوان الخادم';

  @override
  String accountSignedInAs(String email) {
    return 'مسجّل الدخول باسم $email';
  }

  @override
  String accountSyncDone(String count) {
    return 'اكتملت المزامنة: $count علامة';
  }

  @override
  String get accountSyncNow => 'زامن الآن';

  @override
  String get adhanAlarmOfferBody =>
      'بعد إذنك مرة واحدة، يرن الأذان كاملاً في منبّه واحد حتى لو الآيفون على الصامت، بدل عدة إشعارات متتالية على شاشة القفل.';

  @override
  String get adhanAlarmOfferTitle => 'الأذان كامل على الآيفون';

  @override
  String get adhanAlertsHeader => 'تنبيهات الأذان';

  @override
  String get adhanBanner => 'تنبيه الأذان مقفول. فعّله عشان يوصلك تنبيه بصوت الأذان في كل صلاة.';

  @override
  String get adhanBannerAction => 'تفعيل';

  @override
  String adhanBellOff(String name) {
    return 'تنبيه $name مقفول';
  }

  @override
  String adhanBellOn(String name) {
    return 'تنبيه $name شغّال';
  }

  @override
  String adhanBody(String name, String city) {
    return 'دخل وقت صلاة $name حسب توقيت $city';
  }

  @override
  String get adhanContinued => 'تكملة الأذان. اضغط لتسمعه كاملاً في التطبيق.';

  @override
  String adhanContinuedTitle(String name, String k, String n) {
    return 'تكملة أذان $name ($k من $n)';
  }

  @override
  String get adhanCredit => 'تسجيلات الأذان:';

  @override
  String get adhanDenied => 'الإشعارات غير مسموح بها. فعّلها من إعدادات النظام.';

  @override
  String get adhanEnable => 'نبّهني عند دخول وقت الصلاة';

  @override
  String get adhanExtras => 'تنبيهات قبل الأذان والإقامة';

  @override
  String get adhanExtrasNote => 'يصدر تنبيه قبل الأذان وتنبيه الإقامة بنغمة الهاتف القصيرة، وليس بصوت الأذان.';

  @override
  String get adhanFajrVoice => 'أذان الفجر';

  @override
  String get adhanFajrVoiceNote =>
      'أذان الفجر فيه «الصلاة خير من النوم»، لذلك له اختيار مستقل ويعمل وحده في وقت الفجر.';

  @override
  String get adhanIosAlarm => 'الأذان كامل كمنبّه';

  @override
  String get adhanIosAlarmDenied => 'اسمح لرتّل وصلِّ بالمنبّهات من إعدادات الآيفون، ثم شغّل الخيار مرة أخرى.';

  @override
  String get adhanIosAlarmHint =>
      'يرن الأذان كامل مثل المنبّه حتى لو الآيفون على الصامت، ويظهر على شاشة القفل بزر إيقاف. لآيفون iOS 26 وأحدث.';

  @override
  String get adhanIosFullHint =>
      'على الآيفون يرن الأذان كاملاً على أجزاء متتالية. افتح التطبيق مرة كل يوم أو يومين ليبقى الأذان كاملاً، وإلا يرن أول ٣٠ ثانية فقط.';

  @override
  String get adhanIosNote =>
      'على الآيفون يُسمع التكبير الأول فقط في الإشعار (النظام يسمح بـ٣٠ ثانية بحد أقصى)، والأذان كاملًا بالصوت المختار داخل التطبيق.';

  @override
  String get adhanIqama => 'تنبيه الإقامة بعد الأذان';

  @override
  String adhanIqamaBody(String name, String minutes) {
    return 'إقامة صلاة $name بعد $minutes دقيقة من الأذان';
  }

  @override
  String adhanIqamaDecrease(String name) {
    return 'إنقاص دقيقة من إقامة $name';
  }

  @override
  String adhanIqamaIncrease(String name) {
    return 'زيادة دقيقة لإقامة $name';
  }

  @override
  String adhanIqamaMinutes(String n) {
    return '$n دقيقة بعد الأذان';
  }

  @override
  String adhanIqamaTitle(String name) {
    return 'حان موعد إقامة صلاة $name';
  }

  @override
  String get adhanNote =>
      'تُجدول على هذا الجهاز مسبقًا وتشتغل حتى لو التطبيق مقفول، ويجدّدها فتح التطبيق. لو التنبيه اتأخر، اسمح للتطبيق بـ«المنبّهات والتذكيرات» وأوقف توفير البطارية له.';

  @override
  String get adhanNowPlaying => 'الأذان';

  @override
  String get adhanOpenApp => 'أكمل في التطبيق';

  @override
  String get adhanOpenAppBody => 'افتح التطبيق مرة واحدة فقط، فتتجدد تنبيهات الأذان الكامل لليومين القادمين.';

  @override
  String get adhanOpenAppTitle => 'افتح رتّل وصلِّ ليستمر الأذان كاملاً';

  @override
  String get adhanPlayOnSilent => 'تشغيل الأذان والهاتف صامت';

  @override
  String get adhanPlayOnSilentHint =>
      'يعمل الأذان بصوت المنبّه حتى لو كان الهاتف على الصامت أو الاهتزاز، مثل ساعة المنبّه. يخص الأذان الكامل فقط.';

  @override
  String get adhanPre => 'تنبيه قبل الأذان';

  @override
  String adhanPreBody(String name) {
    return 'استعد لصلاة $name';
  }

  @override
  String adhanPreMinutes(String n) {
    return 'قبل $n دقيقة';
  }

  @override
  String get adhanPreOff => 'بدون';

  @override
  String adhanPreTitle(String minutes, String name) {
    return 'بقي $minutes دقيقة على أذان $name';
  }

  @override
  String get adhanPreview => 'اسمع الأذان';

  @override
  String get adhanPreviewStop => 'إيقاف';

  @override
  String get adhanSettings => 'تنبيهات الأذان';

  @override
  String get adhanSound => 'صوت التنبيه';

  @override
  String get adhanSoundAdhan => 'الأذان';

  @override
  String get adhanSoundGeneral => 'حسب الإعداد العام';

  @override
  String get adhanSoundPerPrayer => 'صوت التنبيه لكل صلاة';

  @override
  String get adhanSoundSilent => 'بدون صوت';

  @override
  String get adhanSoundTone => 'نغمة الإشعارات';

  @override
  String get adhanStop => 'إيقاف الأذان';

  @override
  String get adhanTabTitle => 'الأذان';

  @override
  String get adhanTapForFull => 'اضغط لتسمع الأذان كاملاً في التطبيق.';

  @override
  String get adhanTest => 'جرّب التنبيه (بعد ١٠ ثوانٍ)';

  @override
  String get adhanTestBody => 'لو سمعت الصوت، فالتنبيه شغّال على جهازك.';

  @override
  String get adhanTestScheduled => 'هيوصلك تنبيه تجريبي بعد ١٠ ثوانٍ، ممكن تقفل التطبيق.';

  @override
  String get adhanTestTitle => 'تجربة تنبيه الأذان';

  @override
  String adhanTitle(String name) {
    return 'حان وقت صلاة $name';
  }

  @override
  String get adhanVoice => 'مؤذن الصلوات';

  @override
  String get adhanVoiceBundled => 'موجود في التطبيق';

  @override
  String get adhanVoiceDownloadFailed => 'تعذّر تحميل الأذان. تأكد من الإنترنت وحاول مرة أخرى.';

  @override
  String get adhanVoiceDownloaded => 'محمّل على الموبايل';

  @override
  String adhanVoiceListen(String name) {
    return 'اسمع $name';
  }

  @override
  String get adhanVoiceNote =>
      'أذان الظهر والعصر والمغرب والعشاء. اختر المؤذن واضغط زر التشغيل لتسمعه؛ كل الأصوات محفوظة داخل التطبيق وتعمل بدون إنترنت.';

  @override
  String get adhanVoiceSearch => 'ابحث باسم المؤذن أو البلد';

  @override
  String get adhanVoiceTapToDownload => 'اضغط للتحميل';

  @override
  String get adhkarAfterPrayer => 'أذكار بعد الصلاة';

  @override
  String get adhkarAlafasy => 'بصوت الشيخ مشاري راشد العفاسي';

  @override
  String get adhkarArabicOnly => 'هذا المحتوى متاح بالعربية فقط.';

  @override
  String get adhkarAudioDownloadFailed => 'تعذّر تحميل التسجيل. تأكد من الإنترنت ثم أعد المحاولة.';

  @override
  String get adhkarAudioDownloading => 'جارٍ تحميل التسجيل لأول مرة (حوالي ٤ ميجا)، وبعدها يعمل بدون إنترنت.';

  @override
  String get adhkarAudioWatchOnline => 'استمع عبر الإنترنت';

  @override
  String get adhkarBarAdd => 'إضافة';

  @override
  String get adhkarBarAlarm => 'التنبيه';

  @override
  String get adhkarBarDrive => 'القيادة';

  @override
  String get adhkarBarReset => 'من جديد';

  @override
  String get adhkarBarView => 'العرض';

  @override
  String get adhkarBgApp => 'عادي';

  @override
  String get adhkarBgAzure => 'لازوردي';

  @override
  String get adhkarBgEmerald => 'زمردي';

  @override
  String get adhkarBgLavender => 'لافندر';

  @override
  String get adhkarBgNight => 'ليلي';

  @override
  String get adhkarBgSand => 'رملي';

  @override
  String get adhkarBgSky => 'سماوي';

  @override
  String get adhkarBgSunset => 'غروب';

  @override
  String get adhkarCards => 'بطاقة بطاقة';

  @override
  String get adhkarCopied => 'تم النسخ';

  @override
  String get adhkarCopy => 'نسخ';

  @override
  String get adhkarDaily => 'الأذكار اليومية';

  @override
  String get adhkarDone => 'تمّ';

  @override
  String get adhkarDoneAgain => 'من جديد';

  @override
  String get adhkarDoneAll => 'أتممت الأذكار كلها';

  @override
  String get adhkarDoneBack => 'رجوع';

  @override
  String get adhkarDoneEvening => 'أتممت أذكار المساء كلها';

  @override
  String get adhkarDoneMorning => 'أتممت أذكار الصباح كلها';

  @override
  String get adhkarDoneTitle => 'تقبّل الله منك';

  @override
  String get adhkarDuas => 'الأدعية';

  @override
  String get adhkarEvening => 'المساء';

  @override
  String get adhkarEveningTitle => 'أذكار المساء';

  @override
  String get adhkarHisn => 'حصن المسلم';

  @override
  String adhkarHisnCount(String n) {
    return 'عدد الأذكار: $n';
  }

  @override
  String get adhkarHisnSearch => 'ابحث في الأبواب';

  @override
  String get adhkarHubAllChapters => 'كل الأبواب';

  @override
  String get adhkarHubHisnSub => 'كل الأذكار والأدعية مرتبة حسب الأبواب';

  @override
  String get adhkarHubMorningEvening => 'أذكار الصباح والمساء';

  @override
  String get adhkarHubNow => 'الآن';

  @override
  String get adhkarHubRuqyahKidsSub => 'تحصين الأطفال بما كان النبي ﷺ يعوّذ به';

  @override
  String get adhkarHubRuqyahSub => 'آيات وأدعية الرقية مقروءة ومسموعة';

  @override
  String get adhkarHubSessionsSub => 'بتفتح على الوقت المناسب: الصباح من الفجر للعصر، والمساء بعد العصر';

  @override
  String get adhkarHubTasbihSub => 'عدّاد التسبيح';

  @override
  String adhkarItemOf(String n, String total) {
    return 'الذكر $n من $total';
  }

  @override
  String get adhkarList => 'عرض كقائمة';

  @override
  String get adhkarListen => 'استمع بصوت الشيخ مشاري العفاسي';

  @override
  String get adhkarListenAll => 'استمع للأذكار كاملة';

  @override
  String get adhkarListenAllSub => 'الشيخ مشاري العفاسي';

  @override
  String get adhkarListenClose => 'إغلاق المشغّل';

  @override
  String get adhkarListenHeader => 'استمع إلى الأذكار';

  @override
  String get adhkarListenSaved => 'محفوظ';

  @override
  String get adhkarMine => 'أذكاري';

  @override
  String get adhkarMineAdd => 'أضف ذكرًا';

  @override
  String get adhkarMineAddLong => 'أضف ذكرًا من عندك';

  @override
  String get adhkarMineBoth => 'الاثنين';

  @override
  String get adhkarMineCancel => 'إلغاء';

  @override
  String get adhkarMineCount => 'عدد المرات';

  @override
  String get adhkarMineDelete => 'حذف';

  @override
  String get adhkarMineDeleteAsk => 'حذف هذا الذكر من أذكارك؟';

  @override
  String get adhkarMineEdit => 'تعديل';

  @override
  String get adhkarMineEditTitle => 'تعديل الذكر';

  @override
  String get adhkarMineHint => 'اكتب الذكر الذي تحتاجه، ويُضاف إلى آخر القائمة بعدّاد مثل باقي الأذكار.';

  @override
  String get adhkarMineLess => 'أقل';

  @override
  String get adhkarMineMore => 'أكثر';

  @override
  String get adhkarMineSave => 'حفظ';

  @override
  String get adhkarMineShowIn => 'يظهر في';

  @override
  String get adhkarMineTag => 'أضفتها أنت';

  @override
  String get adhkarMineTextHint => 'اكتب الذكر هنا';

  @override
  String adhkarMineTimes(String n) {
    return '$n مرة';
  }

  @override
  String get adhkarMorning => 'الصباح';

  @override
  String get adhkarMorningTitle => 'أذكار الصباح';

  @override
  String get adhkarNextCard => 'التالي';

  @override
  String get adhkarOfflineNote => 'محفوظة على جهازك، تعمل بدون إنترنت.';

  @override
  String get adhkarOrnBlossom => 'لافندر وزهور';

  @override
  String get adhkarOrnCoral => 'مرجاني ناعم';

  @override
  String get adhkarOrnGold => 'ذهبي رملي';

  @override
  String get adhkarOrnIndigo => 'كحلي مزخرف';

  @override
  String get adhkarOrnOrnamented => 'مزخرفة';

  @override
  String get adhkarOrnPlain => 'ألوان سادة';

  @override
  String get adhkarOrnTeal => 'فيروزي هادئ';

  @override
  String adhkarPercentDone(String p) {
    return 'تم $p٪';
  }

  @override
  String get adhkarPrevCard => 'السابق';

  @override
  String adhkarProgress(String done, String total) {
    return 'أُنجز $done من $total';
  }

  @override
  String adhkarRemaining(String n) {
    return 'متبقٍّ $n';
  }

  @override
  String get adhkarReminderEvening => 'تذكير بأذكار المساء';

  @override
  String get adhkarReminderMorning => 'تذكير بأذكار الصباح';

  @override
  String get adhkarReminders => 'تذكير الأذكار';

  @override
  String adhkarRepeat(String n) {
    return 'التكرار $n';
  }

  @override
  String adhkarRepeatTimes(String n) {
    return 'التكرار: $n';
  }

  @override
  String get adhkarReport => 'الإبلاغ عن خطأ';

  @override
  String get adhkarReportIntro => 'أظن أن في هذا الذكر خطأ (اكتب التفاصيل بالأسفل):';

  @override
  String get adhkarReportTitle => 'خطأ في ذكر';

  @override
  String get adhkarReset => 'البدء من جديد';

  @override
  String get adhkarReviewNotice =>
      'بانتظار المراجعة الشرعية. النصوص من مجموعة أذكار Kazi Shariar (CC BY 4.0) ومن حصن المسلم، وأعداد التكرار وفق حصن المسلم.';

  @override
  String get adhkarSettingsBg => 'الخلفية';

  @override
  String get adhkarSettingsSize => 'حجم الخط';

  @override
  String get adhkarSettingsTashkeel => 'التشكيل';

  @override
  String get adhkarSettingsTashkeelHint => 'إخفاء التشكيل للعرض فقط، وآيات القرآن تبقى بتشكيلها.';

  @override
  String get adhkarSettingsTitle => 'إعدادات الأذكار';

  @override
  String get adhkarSettingsView => 'العرض';

  @override
  String get adhkarShare => 'مشاركة';

  @override
  String adhkarShareSourceChapter(String title, String n) {
    return 'حصن المسلم — $title (الباب $n)';
  }

  @override
  String adhkarShareSourceSession(String session) {
    return 'حصن المسلم — أذكار $session';
  }

  @override
  String get adhkarSleep => 'أذكار النوم';

  @override
  String get adhkarTapCounter => 'اضغط على الدائرة للعدّ، ولما يكمل العدد ينتقل للذكر اللي بعده';

  @override
  String get adhkarTapToCount => 'اضغط على البطاقة للعدّ';

  @override
  String get airportNoticeTitle => 'هل أنت مسافر؟';

  @override
  String get alertAdhkarEveningBody => 'حان وقت أذكار المساء';

  @override
  String get alertAdhkarEveningTitle => 'أذكار المساء';

  @override
  String get alertAdhkarMorningBody => 'حان وقت أذكار الصباح';

  @override
  String get alertAdhkarMorningTitle => 'أذكار الصباح';

  @override
  String get alertFriday => 'تذكير الجمعة (سورة الكهف)';

  @override
  String get alertFridayBody => 'تذكير بقراءة سورة الكهف والإكثار من الصلاة على النبي ﷺ';

  @override
  String get alertFridayTitle => 'يوم الجمعة';

  @override
  String get alertLastThird => 'تنبيه الثلث الأخير من الليل';

  @override
  String get alertLastThirdBody => 'بدأ الثلث الأخير من الليل';

  @override
  String get alertLastThirdTitle => 'الثلث الأخير من الليل';

  @override
  String get alertOthers => 'تنبيهات أخرى';

  @override
  String get alertSunrise => 'تنبيه عند الشروق';

  @override
  String alertSunriseBody(String city) {
    return 'أشرقت الشمس في $city، وانتهى وقت صلاة الفجر';
  }

  @override
  String get alertSunriseTitle => 'الشروق';

  @override
  String get appName => 'رتّل وصلِّ';

  @override
  String get asmaLess => 'أقل';

  @override
  String get asmaLessonBy => 'شرح الشيخ محمد راتب النابلسي';

  @override
  String get asmaListenLesson => 'استمع لشرح الاسم';

  @override
  String get asmaMore => 'المزيد';

  @override
  String asmaPart(String n) {
    return 'الدرس $n';
  }

  @override
  String get asmaSearch => 'ابحث عن اسم';

  @override
  String asmaSeeAlso(String name) {
    return 'يأتي شرحه مع: $name';
  }

  @override
  String get asmaSource => 'شرح مبسّط لأسماء الله الحسنى التسعة والتسعين، منقول بنصّه من مصدر منشور.';

  @override
  String get asmaStop => 'إيقاف';

  @override
  String get asmaTitle => 'أسماء الله الحسنى';

  @override
  String asmaLessonTitle(String name) {
    return 'شرح اسم «$name»';
  }

  @override
  String get audioBasmala => 'البسملة';

  @override
  String get audioClose => 'إغلاق المشغّل';

  @override
  String get audioLoading => 'جارٍ التحميل…';

  @override
  String get audioNext => 'الآية التالية';

  @override
  String get audioOffline => 'تعذّر تحميل التلاوة. تحقّق من اتصالك بالإنترنت ثم أعد المحاولة.';

  @override
  String get audioPause => 'إيقاف مؤقت';

  @override
  String get audioPlay => 'تشغيل';

  @override
  String get audioPrevious => 'الآية السابقة';

  @override
  String get audioReciter => 'القارئ';

  @override
  String get audioRepeat => 'تكرار كل آية';

  @override
  String audioRepeatN(String n) {
    return '$n×';
  }

  @override
  String audioSpeed(String speed) {
    return 'سرعة التلاوة: $speed×';
  }

  @override
  String get audioStop => 'إيقاف';

  @override
  String get audioStreamNote => 'تُبثّ التلاوات من موقع everyayah.com وتحتاج إلى اتصال بالإنترنت.';

  @override
  String get audioTafsirToggle => 'التفسير مع التلاوة';

  @override
  String get audioTitle => 'التلاوة';

  @override
  String get ayahCopy => 'نسخ الآية';

  @override
  String get ayahCopyShort => 'نسخ';

  @override
  String get ayahListen => 'استماع';

  @override
  String get ayahListenOne => 'استمع للآية المختارة فقط';

  @override
  String get ayahListenTafsir => 'استمع مع التفسير';

  @override
  String get ayahListenToPageEnd => 'استمع من هذه الآية إلى آخر الصفحة';

  @override
  String get ayahListenToSurahEnd => 'استمع من هذه الآية إلى آخر السورة';

  @override
  String get ayahMarkShort => 'علامة';

  @override
  String get ayahOnlyThis => 'الآية فقط';

  @override
  String get ayahSaveMark => 'حفظ علامة الآية';

  @override
  String get ayahShare => 'مشاركة';

  @override
  String get ayahShareImage => 'مشاركة كصورة';

  @override
  String get ayahTafsir => 'تفسير الآية';

  @override
  String get ayahToPageEnd => 'لآخر الصفحة';

  @override
  String get ayahToSurahEnd => 'لآخر السورة';

  @override
  String get ayahUnmarkShort => 'حذف العلامة';

  @override
  String get ayahWithTafsir => 'مع التفسير';

  @override
  String bookmarksDelete(String label) {
    return 'حذف علامة $label';
  }

  @override
  String get bookmarksEmpty => 'لا توجد علامات بعد';

  @override
  String get carAdhkarNowEvening => 'أذكار المساء الآن';

  @override
  String get carAdhkarNowMorning => 'أذكار الصباح الآن';

  @override
  String get carAdhkarNowSub => 'حسب الوقت: الصباح من الفجر للعصر، والمساء بعد العصر';

  @override
  String get carAdhkarSub => 'أذكار الصباح · أذكار المساء';

  @override
  String get carAdhkarTitle => 'الأذكار';

  @override
  String get carAfhamSub => 'كل المواضيع وسلاسل الدروس';

  @override
  String get carDuaPlaying => 'يُشغَّل تلقائيًّا لأن الموبايل اتوصل بالعربية';

  @override
  String get carDuaStop => 'إيقاف';

  @override
  String get carDuasSub => 'دعاء الركوب · دعاء السفر · دعاء الرجوع';

  @override
  String get carDuasTitle => 'أدعية الركوب والسفر';

  @override
  String carEpisodes(String n) {
    return '$n حلقة';
  }

  @override
  String get carKidsRuqyahSub => 'آيات الرقية بصوت القارئ';

  @override
  String get carKidsSub => 'المصحف المعلّم · قصص · الرقية';

  @override
  String get carLibrary => 'مكتبة التلاوة';

  @override
  String get carLibrarySub => 'القرّاء · سورة بسورة';

  @override
  String get carNasheeds => 'الأناشيد';

  @override
  String get carNasheedsSub => 'المنشدون';

  @override
  String get carPodcastSub => 'برامج صوتية دينية مختارة';

  @override
  String get carRadio => 'الإذاعة';

  @override
  String carRukhasFatwas(String count) {
    return '$count فتاوى صوتية';
  }

  @override
  String get carRukhasSub => 'فتاوى بصوت الشيخ ابن باز';

  @override
  String get carRuqyahSub => 'الرقية المختصرة والكاملة وكل الأنواع';

  @override
  String get carSahabaSub => 'العشرة وأشهر الصحابة والسيرة وقصص الأنبياء';

  @override
  String carSeriesCount(String n) {
    return '$n سلسلة';
  }

  @override
  String get carSharawiSub => 'تفسير القرآن · السيرة النبوية · قصص الأنبياء';

  @override
  String get carStories => 'قصص الأنبياء';

  @override
  String get carStoriesSub => 'الشيخ نبيل العوضي';

  @override
  String get carText => 'نص الذكر';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonError => 'حدث خطأ';

  @override
  String get commonOffline => 'أنت غير متصل — يُعرض المحتوى المحفوظ';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get contactFailed => 'تعذّر الإرسال. تأكد من الاتصال بالإنترنت وحاول مرة أخرى.';

  @override
  String get contactIntro =>
      'اكتب طلبك وهيوصل لفريق العمل. لو عايز نرد عليك، اكتب رقم تليفونك أو الواتساب. لو سنك أقل من 13 سنة، خلّي حد من أهلك هو اللي يبعت الرسالة.';

  @override
  String get contactMessage => 'المحتوى';

  @override
  String get contactMessageRequired => 'اكتب رسالتك أولًا';

  @override
  String get contactName => 'الاسم';

  @override
  String get contactPhone => 'رقم التليفون (اختياري)';

  @override
  String get contactSend => 'إرسال';

  @override
  String get contactThanks => 'وصلت رسالتك، جزاك الله خيرًا.';

  @override
  String get contactTitle => 'عنوان الطلب';

  @override
  String get contactTitleRequired => 'اكتب عنوان الطلب';

  @override
  String get contactWhatsapp => 'رقم الواتساب (اختياري)';

  @override
  String get dhikrDeleteSaved => 'احذف المحفوظ';

  @override
  String get dhikrDownload => 'حمّل هذا الذكر للاستماع بدون إنترنت';

  @override
  String get dhikrDownloadFailed => 'تعذّر التحميل، تأكد من الإنترنت';

  @override
  String get dhikrHadith => 'الحديث';

  @override
  String get dhikrHadithFadl => 'فضله';

  @override
  String get dhikrHadithSource => 'التخريج';

  @override
  String get dhikrHadithText => 'الحديث الوارد في هذا الذكر';

  @override
  String get dhikrListen => 'استمع لهذا الذكر';

  @override
  String get dhikrListenFailed => 'تعذّر التشغيل، تأكد من الإنترنت';

  @override
  String get dhikrListenStop => 'إيقاف الصوت';

  @override
  String get dhikrOfflineAll => 'حمّل الكل';

  @override
  String dhikrOfflineAllHisn(String n) {
    return 'حمّل كل الأذكار المسموعة ($n مقطع، حوالي ١٢٠ ميجا)';
  }

  @override
  String get dhikrOfflineCancel => 'إلغاء';

  @override
  String dhikrOfflineCount(String n) {
    return 'كل ذكر بصوته: $n مقطع';
  }

  @override
  String get dhikrOfflineDelete => 'حذف';

  @override
  String get dhikrOfflineDeleteAll => 'حذف كل المحفوظ';

  @override
  String get dhikrOfflineDone => 'محفوظة كلها للاستماع بدون إنترنت';

  @override
  String dhikrOfflineProgress(String done, String total) {
    return 'جارٍ التحميل: $done من $total';
  }

  @override
  String get dhikrOfflineRetry => 'توقف التحميل، حاول مرة أخرى';

  @override
  String dhikrOfflineSaved(String n, String size) {
    return 'محفوظ $n مقطع · $size ميجا';
  }

  @override
  String get dhikrOfflineSettings => 'الأذكار المسموعة بدون إنترنت';

  @override
  String get dhikrOfflineTitle => 'استماع بدون إنترنت';

  @override
  String get dhikrSaved => 'محفوظ';

  @override
  String get dhikrRemCancel => 'إلغاء';

  @override
  String get dhikrRemCustom => 'وقت تاني…';

  @override
  String get dhikrRemCustomTitle => 'كل كام دقيقة؟';

  @override
  String get dhikrRemEnable => 'تذكير بالذكر طول اليوم';

  @override
  String get dhikrRemEnableHint => 'يظهر على الشاشة، ولو الموبايل مش صامت يتقال بصوت الشيخ مشاري العفاسي';

  @override
  String get dhikrRemEvery => 'كل قد إيه؟';

  @override
  String get dhikrRemFrom => 'من';

  @override
  String get dhikrRemHour => 'ساعة';

  @override
  String dhikrRemHours(String n) {
    return '$n ساعات';
  }

  @override
  String dhikrRemIosCap(String n) {
    return 'آيفون بيسمح بعدد محدود من التنبيهات، فهتيجي كل $n دقيقة في الفترة دي';
  }

  @override
  String get dhikrRemIosFull =>
      'على الآيفون الأذان وتنبيهاته ليهم الأولوية، ودلوقتي واخدين كل الأماكن المتاحة، فمش هيطلع تنبيه أذكار. قلّل تنبيهات الأذان (زي قبل الأذان) لو عايز الأذكار.';

  @override
  String get dhikrRemListen => 'استمع';

  @override
  String dhikrRemMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String get dhikrRemNotifTitle => 'ذكر';

  @override
  String get dhikrRemOk => 'تم';

  @override
  String get dhikrRemPick => 'اختار الأذكار';

  @override
  String get dhikrRemPickHint => '(تتقال بالدور)';

  @override
  String get dhikrRemPickOne => 'اختار ذكر واحد على الأقل';

  @override
  String dhikrRemSummary(String count) {
    return '$count تذكير في اليوم';
  }

  @override
  String get dhikrRemTitle => 'تنبيهات الأذكار';

  @override
  String get dhikrRemTo => 'إلى';

  @override
  String get dhikrRemTwoHours => 'ساعتين';

  @override
  String get dhikrRemWindowHint => 'مفيش تنبيهات وقت النوم';

  @override
  String get downloadsCancel => 'إيقاف التحميل';

  @override
  String get downloadsDelete => 'حذف التحميل';

  @override
  String get downloadsDeleteAll => 'حذف الكل';

  @override
  String get downloadsDownload => 'تحميل السورة';

  @override
  String get downloadsFailed => 'تعذّر التحميل. تأكد من الاتصال وحاول مرة أخرى؛ الملفات اللي اتحمّلت محفوظة.';

  @override
  String get downloadsNote => 'السور المحمّلة تشتغل بدون إنترنت. التحميل للقارئ المختار حاليًا.';

  @override
  String downloadsReciter(String name) {
    return 'القارئ: $name';
  }

  @override
  String get downloadsTitle => 'تحميل التلاوات';

  @override
  String downloadsUsed(String mb) {
    return 'المساحة المستخدمة: $mb ميجابايت';
  }

  @override
  String get driveAgain => 'ابدأ من الأول';

  @override
  String get driveBarOpen => 'افتح وضع القيادة';

  @override
  String driveBarRep(String n, String count) {
    return 'المرة $n من $count';
  }

  @override
  String get driveCarHint =>
      'تتحكم فيه من شاشة العربية أو أزرار الدركسيون أو شاشة القفل: التالي = الذكر اللي بعده، السابق = إعادة الذكر الحالي، والإيقاف يكمّل من نفس العدّة.';

  @override
  String driveCountOf(String n, String count) {
    return '$n من $count';
  }

  @override
  String get driveCues => 'صوت خفيف بين كل مرة والتانية';

  @override
  String get driveCuesSub => 'وصوت مختلف لما الذكر يخلص';

  @override
  String driveDhikrOf(String n, String total) {
    return 'الذكر $n من $total';
  }

  @override
  String get driveFailed => 'تعذّر تنزيل التسجيل. تأكد من الإنترنت وحاول مرة أخرى.';

  @override
  String get driveFinished => 'انتهت الأذكار، تقبّل الله منك.';

  @override
  String get driveNext => 'الذكر التالي';

  @override
  String get driveOpen => 'استمع أثناء القيادة';

  @override
  String get driveOpenSub => 'يكرر كل ذكر بعدده ويعدّ عنك';

  @override
  String driveOutOf(String count) {
    return 'من $count';
  }

  @override
  String get drivePause => 'إيقاف مؤقت';

  @override
  String get drivePlay => 'تشغيل';

  @override
  String get drivePreparing => 'جارٍ تجهيز التسجيل…';

  @override
  String get drivePrevious => 'أعد الذكر';

  @override
  String get driveRetry => 'حاول مرة أخرى';

  @override
  String get driveSayEvery => 'قول العدد بالصوت';

  @override
  String driveSayEveryN(String n) {
    return 'كل $n';
  }

  @override
  String get driveSayOff => 'لا';

  @override
  String get driveSettings => 'إعدادات وضع القيادة';

  @override
  String get driveTitle => 'وضع القيادة';

  @override
  String get duaListen => 'استمع';

  @override
  String hadithAttribution(String name, String licence) {
    return 'ثمانية كتب منقولة من sunnah.com بترقيمه. مسند أحمد بترقيم العالمية، من مشروع $name ($licence).';
  }

  @override
  String get hadithBackToBook => 'العودة إلى الكتاب';

  @override
  String get hadithBenefits => 'من فوائد الحديث';

  @override
  String hadithCount(String n) {
    return '$n حديثًا';
  }

  @override
  String get hadithExplain => 'الشرح المبسّط';

  @override
  String get hadithExplainLess => 'إخفاء بقية الشرح';

  @override
  String get hadithExplainMore => 'اقرأ الشرح كاملًا';

  @override
  String get hadithExplainSource => 'الشرح منقول بنصّه من موسوعة حديثية منشورة، وليس من كتابة التطبيق.';

  @override
  String hadithExplainedCount(String count) {
    return '$count حديثًا في هذا الكتاب لها شرح مبسّط';
  }

  @override
  String get hadithExplainedOnly => 'الأحاديث المشروحة';

  @override
  String get hadithFavourites => 'الأحاديث المحفوظة';

  @override
  String get hadithGoMissing => 'لا يوجد حديث بهذا الرقم في هذا الكتاب.';

  @override
  String hadithGoTo(String max) {
    return 'اذهب إلى حديث رقم (١–$max)';
  }

  @override
  String get hadithGoToSunnah => 'اذهب إلى حديث رقم (بترقيم sunnah.com، مثل ١٢١٨)';

  @override
  String hadithGrade(String grade) {
    return 'الدرجة: $grade';
  }

  @override
  String get hadithLoadError => 'تعذّر فتح هذا الجزء من الكتاب.';

  @override
  String get hadithNext => 'التالي';

  @override
  String get hadithNoFavourites => 'لم تحفظ أحاديث بعد. اضغط على النجمة بجانب أي حديث.';

  @override
  String hadithNumber(String n) {
    return 'حديث $n';
  }

  @override
  String hadithPageOf(String n, String total) {
    return 'الحديث $n من $total';
  }

  @override
  String hadithPageSunnah(String n) {
    return 'حديث $n (ترقيم sunnah.com)';
  }

  @override
  String get hadithPrev => 'السابق';

  @override
  String hadithRange(String from, String to, String count) {
    return 'الأحاديث $from–$to من $count';
  }

  @override
  String hadithResults(String n) {
    return '$n نتيجة';
  }

  @override
  String hadithResultsMany(String n) {
    return 'أول $n نتيجة (ضيّق البحث بكلمات أكثر)';
  }

  @override
  String get hadithReview =>
      'قيد المراجعة الشرعية: نصوص الأحاديث منقولة كما هي من قاعدة Open-Hadith-Data المفتوحة، ولم تُقابَل بعد بطبعة مطبوعة. إن وجدت خطأ فأبلغنا.';

  @override
  String get hadithSave => 'احفظ الحديث';

  @override
  String hadithSearch(String book) {
    return 'ابحث في $book';
  }

  @override
  String hadithSearching(String done, String total) {
    return 'جارٍ البحث… الجزء $done من $total';
  }

  @override
  String hadithSource(String book, String n) {
    return '$book، حديث رقم $n (ترقيم العالمية)';
  }

  @override
  String hadithSourceSunnah(String book, String n) {
    return '$book، حديث رقم $n (ترقيم sunnah.com)';
  }

  @override
  String get hadithTitle => 'أشهر كتب السنة بشرح مبسّط';

  @override
  String get hadithUnsave => 'إلغاء الحفظ';

  @override
  String get hajjCounterAdd => 'أتممت شوطًا';

  @override
  String get hajjCounterDone => 'اكتمل العدد — تقبّل الله';

  @override
  String get hajjCounterJamarat => 'عدّاد حصى الجمرات';

  @override
  String hajjCounterProgress(String n, String total) {
    return '$n من $total';
  }

  @override
  String get hajjCounterReset => 'تصفير';

  @override
  String get hajjCounterSai => 'عدّاد أشواط السعي';

  @override
  String get hajjCounterTawaf => 'عدّاد أشواط الطواف';

  @override
  String get hajjCounterUndo => 'تراجع';

  @override
  String get hajjCrowdBody =>
      'الهيئة العامة للعناية بشؤون المسجد الحرام والمسجد النبوي تعرض نسب الزحام في المطاف والمسعى لحظة بلحظة، وكذلك تطبيق نُسك الرسمي. اضغط لفتح المصدر الرسمي.';

  @override
  String get hajjCrowdNote => 'تفتح خارج التطبيق. صفحة الهيئة قد لا تفتح إلا من داخل المملكة العربية السعودية.';

  @override
  String get hajjCrowdNusuk => 'تطبيق نُسك';

  @override
  String get hajjCrowdOfficial => 'صفحة الهيئة الرسمية';

  @override
  String get hajjCrowdTitle => 'حالة الزحام في المطاف والمسعى الآن';

  @override
  String get hajjGuideCorrections => 'تصحيحات أخطاء الرقمنة';

  @override
  String get hajjGuideHajj => 'صفة الحج';

  @override
  String get hajjGuideSource => 'المصدر';

  @override
  String get hajjGuideTypes => 'أنواع النسك';

  @override
  String get hajjGuideUmrah => 'صفة العمرة';

  @override
  String get hajjHajj => 'الحج';

  @override
  String get hajjHubDuas => 'أدعية الحج والعمرة';

  @override
  String get hajjHubHajj => 'مناسك الحج';

  @override
  String get hajjHubIhram => 'المواقيت ومحظورات الإحرام';

  @override
  String get hajjHubUmrah => 'خطوات العمرة وخريطة الطواف';

  @override
  String get hajjHubUmrahSub => 'خطوات العمرة خطوة خطوة';

  @override
  String get hajjIfrad => 'الإفراد';

  @override
  String get hajjIhram => 'الإحرام';

  @override
  String get hajjKindIfrad => 'حج الإفراد';

  @override
  String get hajjKindQiran => 'حج القِران';

  @override
  String get hajjKindSub => 'الخطوات بالترتيب، خطوة خطوة';

  @override
  String get hajjKindTamattu => 'حج التمتع';

  @override
  String get hajjLiveTitle => 'بث مباشر من الحرمين (صوت)';

  @override
  String get hajjMadinah => 'زيارة المدينة';

  @override
  String get hajjOfficialGuide => 'شرح الخطوات من الدليل الرسمي';

  @override
  String get hajjQiran => 'القِران';

  @override
  String get hajjRef => 'المرجع';

  @override
  String get hajjReviewNotice =>
      'بانتظار المراجعة الشرعية: لم يراجع هذا الدليلَ عالمٌ مختص بعد. تحقّق من عالم موثوق قبل الاعتماد عليه.';

  @override
  String get hajjSayTitle => 'ما يُقال في هذه الخطوة';

  @override
  String get hajjSources => 'مصادر الدليل';

  @override
  String hajjStage(String n) {
    return 'المرحلة $n';
  }

  @override
  String get hajjStepNext => 'التالي';

  @override
  String hajjStepOf(String n, String total) {
    return 'الخطوة $n من $total';
  }

  @override
  String get hajjStepPrev => 'السابق';

  @override
  String get hajjStepsInOrder => 'خطوات الحج بالترتيب';

  @override
  String get hajjTagFirst => 'في الطواف الأول فقط';

  @override
  String get hajjTagMen => 'للرجال';

  @override
  String get hajjTagWomen => 'للنساء';

  @override
  String get hajjTamattu => 'التمتع';

  @override
  String get hajjTapStep => 'اضغط على أي خطوة لقراءة شرحها';

  @override
  String get hajjTapStepOne => 'اضغط على رقم الخطوة لعرضها';

  @override
  String hajjTimes(String n) {
    return '$n مرات';
  }

  @override
  String get hajjTitle => 'الحج والعمرة';

  @override
  String get hajjTypeLabel => 'نوع النسك';

  @override
  String get hajjUmrah => 'العمرة';

  @override
  String get helpA1 => 'نعم. لا إعلانات ولا اشتراكات ولا مشتريات، وسيبقى كذلك.';

  @override
  String get helpA2 =>
      'نص القرآن والتفسير ومواقيت الصلاة والقبلة والأذكار والسبحة والعلامات كلها تعمل دون اتصال. التلاوات تُبثّ من الإنترنت إلا إذا حفظت السور أولًا (المزيد ← التنزيلات).';

  @override
  String get helpA3 =>
      'تختلف المساجد في طريقة الحساب وتضيف دقائق للاحتياط. اختر طريقة بلدك ومذهب العصر من إعدادات الصلاة، وعدّل كل صلاة بالدقائق إن احتجت.';

  @override
  String get helpA4 => 'من الإعدادات ← التلاوة، أو من المشغّل نفسه أثناء التلاوة.';

  @override
  String get helpA5 =>
      'على هذا الهاتف فقط: العلامات والختمة ومتابعة العبادات والإعدادات لا تغادره إلا إذا فعّلت مزامنة الحساب بنفسك.';

  @override
  String get helpA6 =>
      'اسمح لتطبيق «رتّل وصلِّ» بالإشعارات، وفي أندرويد بـ«المنبهات والتذكيرات». بعض الهواتف توقف التطبيقات في الخلفية لتوفير البطارية: استثنِ «رتّل وصلِّ» من تحسين البطارية.';

  @override
  String get helpA7 =>
      'استخدم «الإبلاغ عن خطأ» تحت الذكر، أو راسلنا بالأسفل. النصوص الدينية مأخوذة من مصادر منشورة وتمر بمراجعة.';

  @override
  String get helpContact => 'تواصل معنا';

  @override
  String get helpContactPending => 'سيُضاف عنوان التواصل قريبًا.';

  @override
  String get helpEmail => 'راسلنا بالبريد';

  @override
  String get helpFaq => 'الأسئلة الشائعة';

  @override
  String get helpNotNow => 'ليس الآن';

  @override
  String get helpPromptBody => 'تستخدم «رتّل وصلِّ» منذ أيام. إن نفعك فشاركه مع غيرك، فهو مجاني للجميع.';

  @override
  String get helpPromptTitle => 'تشارك «رتّل وصلِّ»؟';

  @override
  String get helpQ1 => 'هل «رتّل وصلِّ» مجاني فعلًا؟';

  @override
  String get helpQ2 => 'ما الذي يعمل دون إنترنت؟';

  @override
  String get helpQ3 => 'لماذا تختلف المواقيت عن مسجدي؟';

  @override
  String get helpQ4 => 'كيف أغيّر القارئ أو السرعة؟';

  @override
  String get helpQ5 => 'أين تُحفظ بياناتي؟';

  @override
  String get helpQ6 => 'لماذا لم يُرفع الأذان؟';

  @override
  String get helpQ7 => 'وجدت خطأ في نص، ماذا أفعل؟';

  @override
  String get helpRate => 'قيّم «رتّل وصلِّ»';

  @override
  String get helpRatePending => 'التقييم متاح بعد نشر التطبيق في المتاجر.';

  @override
  String get helpShareApp => 'شارك «رتّل وصلِّ»';

  @override
  String get helpShareText => '«رتّل وصلِّ»: القرآن ومواقيت الصلاة والأذكار، مجانًا بلا إعلانات.';

  @override
  String get helpSpread => 'شارك وقيّم';

  @override
  String get helpSpreadBody => 'إن نفعك «رتّل وصلِّ» فشاركه مع أهلك وأصدقائك.';

  @override
  String get helpTitle => 'المساعدة والتواصل';

  @override
  String get hisnSectionFood => 'الطعام والصيام';

  @override
  String get hisnSectionHajj => 'الحج والعمرة';

  @override
  String get hisnSectionHardship => 'الهم والشدائد';

  @override
  String get hisnSectionHome => 'البيت واللباس';

  @override
  String get hisnSectionIllness => 'المرض والموت';

  @override
  String get hisnSectionMorningEvening => 'الصباح والمساء';

  @override
  String get hisnSectionNature => 'المطر والريح والهلال';

  @override
  String get hisnSectionPeople => 'الأهل والناس';

  @override
  String get hisnSectionPrayer => 'الطهارة والمسجد والصلاة';

  @override
  String get hisnSectionRemembrance => 'الذكر وفضله';

  @override
  String get hisnSectionSleep => 'النوم والاستيقاظ';

  @override
  String get hisnSectionTravel => 'السفر';

  @override
  String get hisnSectionAll => 'الكل';

  @override
  String get homeBigAdhkar => 'الأذكار والدعاء';

  @override
  String get homeBigHajj => 'الحج والعمرة';

  @override
  String get homeBigLibrary => 'مكتبة التلاوات';

  @override
  String get homeBigNasheeds => 'الأناشيد';

  @override
  String get homeBigPrayer => 'الأذان';

  @override
  String get homeBigQibla => 'اتجاه القبلة';

  @override
  String get homeBigQuran => 'القرآن الكريم';

  @override
  String get homeBigReels => 'فيديوهات إسلامية مختصرة';

  @override
  String get homeBigStories => 'قصص الأنبياء';

  @override
  String get homeBigTasbih => 'التسبيح';

  @override
  String get homeCalendar => 'تقويم الصلاة';

  @override
  String homeElapsed(String time) {
    return 'مضى $time';
  }

  @override
  String homeHijriDate(String day, String month, String year) {
    return '$day $month $year هـ';
  }

  @override
  String homeLastPage(String page) {
    return 'آخر صفحة: $page';
  }

  @override
  String homeLeft(String time) {
    return 'متبقي $time';
  }

  @override
  String get homeMainSections => 'الأقسام الرئيسية';

  @override
  String get homeNextPrayer => 'الصلاة القادمة';

  @override
  String get homeOpenMushaf => 'افتح المصحف';

  @override
  String homePrayerOf(String name) {
    return 'صلاة $name';
  }

  @override
  String get homeQuickLinks => 'روابط سريعة';

  @override
  String get homeSections => 'الأقسام';

  @override
  String get homeSunrise => 'الشروق';

  @override
  String get homeSunset => 'الغروب';

  @override
  String get homeTimingFor => 'توقيت';

  @override
  String get homeTodayTimes => 'مواقيت اليوم';

  @override
  String get homeTomorrowTimes => 'مواقيت الغد';

  @override
  String get homeWelcome => 'السلام عليكم';

  @override
  String iqamaLeft(String time) {
    return 'الإقامة بعد $time';
  }

  @override
  String iqamaWait(String name, String time) {
    return 'إقامة صلاة $name بعد $time';
  }

  @override
  String khatmaAhead(String n) {
    return 'متقدم $n ورد على الخطة، بارك الله فيك.';
  }

  @override
  String khatmaBehind(String n) {
    return 'متأخر $n يوم عن الخطة.';
  }

  @override
  String get khatmaByDays => 'عدد الأيام';

  @override
  String get khatmaByPages => 'عدد الصفحات يوميًا';

  @override
  String khatmaCurrentWird(String n, String total) {
    return 'الورد الحالي ($n من $total)';
  }

  @override
  String get khatmaDays => 'أختم خلال (يوم)';

  @override
  String khatmaDaysN(String n) {
    return '$n يومًا';
  }

  @override
  String get khatmaDefaultName => 'ختمتي';

  @override
  String get khatmaDelete => 'حذف الختمة';

  @override
  String get khatmaDeleteConfirm => 'حذف هذه الختمة؟ لا يمكن التراجع.';

  @override
  String khatmaEndsOn(String date) {
    return 'تختم في: $date';
  }

  @override
  String khatmaFinishedOn(String date, String days) {
    return 'خُتمت في $date خلال $days يومًا';
  }

  @override
  String get khatmaHistory => 'سجل الختمات';

  @override
  String get khatmaHistoryEmpty => 'ليس لديك ختمة كاملة بعد.';

  @override
  String khatmaJuz(String n) {
    return 'الجزء $n';
  }

  @override
  String get khatmaMarkDone => 'أتممت القراءة';

  @override
  String get khatmaName => 'اسم الختمة';

  @override
  String get khatmaNew => 'ختمة جديدة';

  @override
  String get khatmaOpenPlanner => 'مخطط الختمة الكامل';

  @override
  String get khatmaOpenPlannerSub => 'ختمة بعدد أيام، ورد يومي، تذكير، وسجل الختمات';

  @override
  String get khatmaOpening => 'من قوله تعالى:';

  @override
  String get khatmaPagesPerDay => 'صفحات كل يوم';

  @override
  String khatmaPreview(String wirds, String pages, String end) {
    return '$wirds وردًا، نحو $pages صفحة يوميًا، وتختم يوم $end.';
  }

  @override
  String khatmaRange(String fromSurah, String fromAyah, String fromPage, String toSurah, String toAyah, String toPage) {
    return 'من سورة $fromSurah آية $fromAyah صفحة $fromPage إلى سورة $toSurah آية $toAyah صفحة $toPage';
  }

  @override
  String get khatmaRead => 'اقرأ الورد';

  @override
  String get khatmaRemainingDays => 'الأيام المتبقية';

  @override
  String get khatmaRemainingWirds => 'الأوراد المتبقية';

  @override
  String get khatmaReminder => 'تذكير يومي بالورد';

  @override
  String khatmaReminderBody(String name) {
    return 'حان وقت وردك اليومي من «$name»';
  }

  @override
  String get khatmaReminderTitle => 'ورد الختمة';

  @override
  String get khatmaRename => 'تعديل';

  @override
  String get khatmaReschedule => 'أعد توزيع الأوراد';

  @override
  String get khatmaShowAll => 'عرض الكل';

  @override
  String get khatmaStart => 'ابدأ الختمة';

  @override
  String get khatmaTileSub => 'خطة يومية لختم المصحف';

  @override
  String get khatmaTitle => 'ختمة القرآن';

  @override
  String get kidsHeroes => 'ركن الأبطال';

  @override
  String get kidsHeroesBooks => 'الكتب';

  @override
  String get kidsHeroesCards => 'البطاقات';

  @override
  String kidsHeroesCardsNote(String n, String total) {
    return 'فزت بـ$n من $total بطاقات. كل بطاقة تفوز بها لما تجيب أسئلة الصحابي الثلاثة صح.';
  }

  @override
  String get kidsHeroesLocked => 'أجب الأسئلة الثلاثة صح لتفوز بالبطاقة';

  @override
  String get kidsHeroesQuiz => 'الاختبار';

  @override
  String get kidsHeroesSoon => 'الأسئلة قيد المراجعة وتظهر قريبًا.';

  @override
  String kidsHeroesStars(String n, String total) {
    return 'جمعت $n نجمة من $total';
  }

  @override
  String get kidsHeroesSub => 'قصص الصحابة المصوّرة، واختبار بالنجوم، وبطاقات تجمعها';

  @override
  String get kidsListen => 'استمع';

  @override
  String kidsMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String get kidsNote =>
      'قسم للأطفال: المصحف المعلّم، وقصص الأنبياء، وقصص هادفة، وكتب وأحاديث وأذكار، وتعلّم الوضوء والصلاة، والرقية الشرعية للأطفال.';

  @override
  String get kidsOfflineNote => 'شاهد أو استمع لأي حلقة مباشرة، أو اضغط أيقونة التحميل لتعمل بدون إنترنت.';

  @override
  String get kidsOfflinePlaying => 'يعمل من النسخة المحفوظة على الجهاز';

  @override
  String get kidsProphets => 'قصص الأنبياء';

  @override
  String get kidsProphets3d => 'قصص الأنبياء: ثلاثي الأبعاد';

  @override
  String get kidsProphets3dSub => 'رسوم حديثة ثلاثية الأبعاد بالفصحى، بلا إظهار وجه النبي';

  @override
  String get kidsProphetsClassic => 'قصص الأنبياء: الحلقات الكاملة';

  @override
  String get kidsProphetsNew => 'قصص الأنبياء: رسوم حديثة';

  @override
  String get kidsProphetsNewSub => 'مُعلّمة تحكي القصة للأطفال، والنبي يظهر نورًا بلا ملامح';

  @override
  String get kidsProphetsPick => 'اختر المسلسل';

  @override
  String get kidsProphetsSub => 'حلقات كرتون، شاهد أو استمع، وحمّلها لتعمل بدون إنترنت';

  @override
  String get kidsRamadan => 'قصص قصيرة هادفة';

  @override
  String get kidsRamadanSub => 'كوميكس تعليمي قصير';

  @override
  String get kidsRasoul => 'قصص الرسول ﷺ للأطفال';

  @override
  String get kidsRasoulSub => 'مع الشيخ محمود المصري';

  @override
  String get kidsRuqyahSub => 'مقروءة ومسموعة';

  @override
  String kidsSize(String n) {
    return '$n ميجا';
  }

  @override
  String get kidsStories => 'قصص دينية وتعليمية';

  @override
  String get kidsStoriesSub => 'قصص من السيرة وقصص قصيرة هادفة';

  @override
  String get kidsTajweed => 'تعلّم التجويد';

  @override
  String get kidsTajweedCartoon => 'كرتون «حكاية التجويد»';

  @override
  String get kidsTajweedCartoonSub => '٣٠ حلقة: مخارج الحروف وصفاتها وأحكام التلاوة بأسلوب قصصي';

  @override
  String get kidsTajweedSub => 'كرتون «حكاية التجويد» ومتن «تحفة الأطفال» مسموعًا';

  @override
  String get kidsTeacher => 'المصحف المعلّم للأطفال';

  @override
  String kidsTeacherAyah(String n) {
    return 'الآية $n';
  }

  @override
  String get kidsTeacherBigger => 'تكبير الخط';

  @override
  String get kidsTeacherHint => 'اضغط على أي كلمة لتسمعها، أو على رقم الآية لتسمعها وحدها.';

  @override
  String get kidsTeacherHusary => 'الحصري (المصحف المعلّم)';

  @override
  String get kidsTeacherMinshawy => 'المنشاوي مع ترديد الأطفال';

  @override
  String get kidsTeacherNext => 'الآية التالية';

  @override
  String get kidsTeacherNote => 'اختر السورة ليفتح المصحف: الشيخ يقرأ والكلمة تضيء، والطفل يردد وراءه.';

  @override
  String get kidsTeacherOpen => 'افتح المصحف';

  @override
  String get kidsTeacherPause => 'إيقاف';

  @override
  String get kidsTeacherPlay => 'اسمع السورة';

  @override
  String get kidsTeacherPrev => 'الآية السابقة';

  @override
  String get kidsTeacherRepeat => 'كرّر الآية ٣ مرات';

  @override
  String get kidsTeacherSmaller => 'تصغير الخط';

  @override
  String kidsTeacherStars(String n) {
    return 'نجومك في هذه السورة: $n';
  }

  @override
  String get kidsTeacherSub => 'الشيخ يقرأ الآية والأطفال يرددون وراءه';

  @override
  String kidsTeacherSurah(String name) {
    return 'سورة $name';
  }

  @override
  String get kidsTeacherWell => 'أحسنت! ختمت السورة وكسبت نجمة';

  @override
  String get kidsTeacherWord => 'الكلمة';

  @override
  String get kidsTitle => 'علّم طفلك';

  @override
  String get kidsTuhfa => 'متن «تحفة الأطفال» مسموعًا';

  @override
  String get kidsTuhfaSub => 'بصوت الشيخ سعد الغامدي، مقسّم باب باب ليسهل حفظه';

  @override
  String get kidsVideoError => 'تعذّر تشغيل الفيديو. تأكد من الاتصال بالإنترنت أو حمّل الحلقة أولًا.';

  @override
  String get kidsWatch => 'شاهد';

  @override
  String get kidsYtNote => 'تُعرض من يوتيوب وتحتاج إنترنت';

  @override
  String get kidsLearnBooks => 'مكتبة كتب الأطفال';

  @override
  String get kidsLearnBooksNote => 'اختر كتابًا واقرأه صفحة صفحة. احفظ الكتاب على الجهاز ليُقرأ بدون إنترنت.';

  @override
  String get kidsLearnBooksSub => 'كتب مصورة: أذكار وعقيدة وأخلاق وقصص، تُقرأ صفحة صفحة';

  @override
  String get kidsLearnBoys => 'بنين';

  @override
  String get kidsLearnCardDone => 'قلته اليوم';

  @override
  String get kidsLearnCardMark => 'قلت هذا الذكر';

  @override
  String get kidsLearnCards => 'بطاقات الأذكار';

  @override
  String get kidsLearnCardsSub => 'أذكار الصباح والمساء مكتوبة، مع عدّاد لكل ذكر';

  @override
  String kidsLearnCardsToday(String n) {
    return 'نجومك اليوم: $n';
  }

  @override
  String kidsLearnCredit(String name) {
    return 'النص من $name';
  }

  @override
  String get kidsLearnDelete => 'احذف النسخة المحفوظة';

  @override
  String get kidsLearnGirls => 'بنات';

  @override
  String get kidsLearnHadith => 'احفظ حديث';

  @override
  String kidsLearnHadithNo(String n) {
    return 'الحديث $n';
  }

  @override
  String get kidsLearnHadithNote => 'احفظ حديثًا كل يوم. ابدأ بالمستوى الأول، وكرر الحديث حتى تحفظه ثم اضغط «حفظته».';

  @override
  String get kidsLearnHadithSub => '٦٠٠ حديث للحفظ في أربعة مستويات';

  @override
  String get kidsLearnIman => 'أركان الإيمان';

  @override
  String get kidsLearnImanSub => 'الأركان الستة بالصور';

  @override
  String get kidsLearnIslam => 'أركان الإسلام';

  @override
  String get kidsLearnIslamSub => 'الأركان الخمسة بالصور';

  @override
  String kidsLearnLevel(String n) {
    return 'المستوى $n';
  }

  @override
  String kidsLearnLevelSub(String from, String to) {
    return 'الأحاديث من $from إلى $to';
  }

  @override
  String get kidsLearnMarkMemorized => 'اضغط عندما تحفظه';

  @override
  String get kidsLearnMemorized => 'حفظته';

  @override
  String get kidsLearnNext => 'التالي';

  @override
  String get kidsLearnOffline => 'محفوظ على الجهاز';

  @override
  String kidsLearnPage(String n, String total) {
    return 'صفحة $n من $total';
  }

  @override
  String kidsLearnPages(String n) {
    return '$n صفحة';
  }

  @override
  String get kidsLearnPrev => 'السابق';

  @override
  String kidsLearnProgress(String n, String total) {
    return 'حفظت $n من $total';
  }

  @override
  String kidsLearnReads(String n) {
    return 'كررته $n مرة';
  }

  @override
  String get kidsLearnSalah => 'تعلّم الصلاة';

  @override
  String get kidsLearnSalahSub => 'خطوات الصلاة بالصور';

  @override
  String get kidsLearnSave => 'احفظ الكتاب على الجهاز';

  @override
  String get kidsLearnSaveFailed => 'تعذّر حفظ الكتاب. تأكد من الاتصال بالإنترنت وحاول مرة أخرى.';

  @override
  String get kidsLearnShelfAdhkar => 'الأذكار والأدعية';

  @override
  String get kidsLearnShelfAkhlaq => 'الأخلاق والآداب';

  @override
  String get kidsLearnShelfAqeedah => 'العقيدة والإيمان';

  @override
  String get kidsLearnShelfFiqh => 'الطهارة والصلاة';

  @override
  String get kidsLearnShelfParents => 'للآباء والأمهات';

  @override
  String get kidsLearnShelfQuran => 'القرآن الكريم';

  @override
  String get kidsLearnShelfRamadan => 'رمضان';

  @override
  String get kidsLearnShelfStories => 'قصص الأنبياء والسيرة';

  @override
  String kidsLearnStep(String n, String total) {
    return 'الخطوة $n من $total';
  }

  @override
  String get kidsLearnStepsDone => 'أحسنت! أتممت كل الخطوات';

  @override
  String get kidsLearnWudu => 'تعلّم الوضوء';

  @override
  String get kidsLearnWuduSub => 'خطوات الوضوء بالصور';

  @override
  String get lessonsAll => 'الكل';

  @override
  String get lessonsAllEpisodes => 'كل الدروس';

  @override
  String get lessonsAllTopics => 'كل المواضيع';

  @override
  String lessonsContinue(String series, String n) {
    return 'أكمل: $series · الدرس $n';
  }

  @override
  String lessonsContinueBtn(String n) {
    return 'أكمل الدرس $n';
  }

  @override
  String lessonsCount(String n) {
    return '$n درس';
  }

  @override
  String get lessonsDone => 'استمعت إليه';

  @override
  String get lessonsDoneHint => 'اضغط مطولًا على الدرس لوضع علامة ✓ أو إزالتها.';

  @override
  String get lessonsDownloadAll => 'تحميل السلسلة';

  @override
  String get lessonsDownloadFailed => 'توقف التحميل. تأكد من الاتصال بالإنترنت وحاول مرة أخرى.';

  @override
  String get lessonsDownloadStop => 'إيقاف';

  @override
  String get lessonsDownloadedAll => 'السلسلة كلها محمّلة';

  @override
  String lessonsDownloading(String done, String total) {
    return 'جارٍ التحميل $done من $total';
  }

  @override
  String lessonsHeard(String n) {
    return 'استمعت إلى $n';
  }

  @override
  String lessonsHours(String n) {
    return '$n ساعة';
  }

  @override
  String lessonsLesson(String n) {
    return 'الدرس $n';
  }

  @override
  String get lessonsLoadError => 'تعذّر تحميل قائمة السلاسل.';

  @override
  String lessonsMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String get lessonsNoMatch => 'لا توجد سلاسل بهذا الاسم.';

  @override
  String lessonsNote(String series, String lessons) {
    return 'سلاسل صوتية كاملة لكبار العلماء والمشايخ، مرتّبة بالمواضيع: $series سلسلة و$lessons درسًا. اختر الموضوع الذي يهمّك، واستمع مباشرة أو حمّل الدرس أو السلسلة كلها لتسمعها بدون إنترنت.';
  }

  @override
  String lessonsSaved(String n) {
    return 'محمّل $n';
  }

  @override
  String get lessonsSearch => 'ابحث باسم السلسلة أو الشيخ';

  @override
  String get lessonsStart => 'ابدأ من الدرس الأول';

  @override
  String get lessonsTitle => 'افهم دينك';

  @override
  String get lessonsVideo => 'فيديو';

  @override
  String lessonsVideoCount(String n) {
    return '$n فيديو';
  }

  @override
  String get lessonsVideoNote => 'دروس منشورة على يوتيوب: تُشاهد هنا وتحتاج إنترنت، وليس لها استماع أو تحميل.';

  @override
  String get lessonsWatch => 'شاهد الدرس بالفيديو';

  @override
  String get libraryAllRiwayat => 'كل الروايات';

  @override
  String get libraryEmpty => 'لا نتائج.';

  @override
  String get libraryLive => 'بث مباشر';

  @override
  String get libraryLoadError => 'تعذّر تحميل القائمة. تأكد من اتصالك بالإنترنت ثم أعد المحاولة.';

  @override
  String get libraryRadios => 'الإذاعات';

  @override
  String get libraryReciters => 'القرّاء';

  @override
  String get libraryRetry => 'إعادة المحاولة';

  @override
  String get libraryRewaya => 'الرواية';

  @override
  String get librarySearch => 'ابحث بالاسم';

  @override
  String get librarySource => 'التلاوات والإذاعات تُسمع عبر الإنترنت.';

  @override
  String librarySurahCount(String n) {
    return '$n سورة';
  }

  @override
  String librarySurahTitle(String reciter, String surah) {
    return '$reciter — سورة $surah';
  }

  @override
  String get libraryTitle => 'مكتبة التلاوات';

  @override
  String get lockNoticeHint => 'إشعار ثابت هادئ فيه الصلاة القادمة ومعادها والوقت الباقي عليها ومواقيت اليوم.';

  @override
  String lockNoticeIqamaTitle(String name, String time) {
    return 'إقامة صلاة $name: $time';
  }

  @override
  String get lockNoticeSetting => 'الصلاة القادمة على شاشة القفل';

  @override
  String lockNoticeTitle(String name, String time) {
    return 'الصلاة القادمة: $name $time';
  }

  @override
  String get meaningsError => 'تعذّر تحميل معاني الكلمات.';

  @override
  String get meaningsLoading => 'جارٍ تحميل معاني الكلمات…';

  @override
  String get meaningsNoneAyah => 'لا توجد كلمات غريبة مشروحة في هذه الآية.';

  @override
  String get meaningsNonePage => 'لا توجد كلمات غريبة مشروحة في هذه الصفحة.';

  @override
  String meaningsOfAyah(String ref) {
    return 'معاني كلمات $ref';
  }

  @override
  String meaningsOfPage(String page) {
    return 'معاني كلمات الصفحة $page';
  }

  @override
  String get meaningsShort => 'المعاني';

  @override
  String get meaningsSource => 'من كتاب «السراج في بيان غريب القرآن» — محمد بن عبد العزيز الخضيري';

  @override
  String get meaningsTitle => 'معاني الكلمات';

  @override
  String moreAppSub(String version) {
    return 'عن التطبيق والخصوصية والمصادر وتواصل معنا · الإصدار $version';
  }

  @override
  String get moreAsma => 'شرح أسماء الله الحسنى';

  @override
  String get moreHajjSub => 'العمرة وأنواع الحج الثلاثة';

  @override
  String get moreLessonsSub => 'سلاسل صوتية كاملة لكبار العلماء والمشايخ';

  @override
  String get morePodcastSub => 'برامج صوتية دينية مختارة';

  @override
  String get moreRukhasSub => 'رخص السفر والصلاة والصيام';

  @override
  String get moreRuqyahSub => 'المختصرة والكاملة وكل الأنواع، مقروءة ومسموعة';

  @override
  String get moreSharawiSub => 'تفسير القرآن، السيرة النبوية، قصص الأنبياء';

  @override
  String get moreTitle => 'الأقسام الرئيسية';

  @override
  String mosquesAround(String place) {
    return 'المساجد حول $place';
  }

  @override
  String get mosquesCompleting => 'جارٍ إكمال القائمة من باقي الخريطة…';

  @override
  String mosquesCount(String n) {
    return '$n مسجد، الأقرب أولًا. اضغط على المسجد لفتح الاتجاهات.';
  }

  @override
  String get mosquesError => 'تعذّر الوصول إلى خريطة OpenStreetMap. تأكد من الاتصال بالإنترنت.';

  @override
  String get mosquesGeoFallback =>
      'تعذّر معرفة موقعك (افتح الـ GPS واسمح للتطبيق بالموقع). نعرض المساجد حول مدينة المواقيت.';

  @override
  String get mosquesGoogleMapsShort => 'خرائط جوجل';

  @override
  String mosquesKm(String n) {
    return '$n كم';
  }

  @override
  String get mosquesLoading => 'جارٍ البحث عن المساجد…';

  @override
  String get mosquesLocate => 'حدّث موقعي';

  @override
  String get mosquesLocating => 'جارٍ تحديد موقعك…';

  @override
  String mosquesMeters(String n) {
    return '$n م';
  }

  @override
  String get mosquesMyLocation => 'موقعك الحالي';

  @override
  String get mosquesNone => 'لا توجد مساجد مسجلة على الخريطة في هذه المسافة. جرّب مسافة أكبر.';

  @override
  String get mosquesNote =>
      'المسافة في خط مستقيم. البيانات من خريطة OpenStreetMap المفتوحة وقد تكون ناقصة في بعض الأماكن.';

  @override
  String get mosquesOffline => '(آخر نتيجة محفوظة، أنت غير متصل)';

  @override
  String get mosquesOnGoogleMaps => 'افتح المساجد القريبة على خرائط جوجل';

  @override
  String get mosquesOpenApple => 'فتح في الخرائط';

  @override
  String get mosquesOpenGoogle => 'فتح في خرائط جوجل';

  @override
  String get mosquesOpenOther => 'فتح في تطبيق خرائط آخر';

  @override
  String get mosquesOpenWaze => 'فتح في Waze';

  @override
  String get mosquesRetry => 'إعادة المحاولة';

  @override
  String get mosquesTitle => 'المساجد القريبة';

  @override
  String get mosquesUnnamed => 'مسجد (بدون اسم على الخريطة)';

  @override
  String mosquesWidened(String from, String to) {
    return 'لا يوجد مسجد على الخريطة في حدود $from، فهذه أقرب المساجد في حدود $to.';
  }

  @override
  String get mushafCopied => 'نُسخت الآية';

  @override
  String get mushafCopy => 'نسخ الآية';

  @override
  String get mushafPlayFromHere => 'استمع من هنا';

  @override
  String get mushafPlayPage => 'استمع إلى الصفحة';

  @override
  String get mushafPlaySurah => 'استمع إلى السورة';

  @override
  String get mushafReadAsList => 'اقرأ السورة آيةً آية';

  @override
  String get mushafShareImage => 'مشاركة كصورة';

  @override
  String get mushafShareImageTitle => 'صورة الآية';

  @override
  String get mushafShareNow => 'مشاركة';

  @override
  String mushafSlider(String page) {
    return 'الصفحة $page من ٦٠٤';
  }

  @override
  String get mushafTapHint => 'اضغط على آية للاستماع أو الحفظ أو النسخ';

  @override
  String get mushafToggleControls => 'إظهار عناصر التحكم أو إخفاؤها';

  @override
  String get nasheedsArab => 'من العالم العربي';

  @override
  String nasheedsCount(String n) {
    return '$n نشيد';
  }

  @override
  String get nasheedsEgypt => 'من مصر';

  @override
  String get nasheedsLoadError => 'تعذّر تحميل قائمة الأناشيد.';

  @override
  String get nasheedsNext => 'النشيد التالي';

  @override
  String get nasheedsNote => 'استمع لأي نشيد مباشرة، أو اضغط أيقونة التحميل لتسمعه بدون إنترنت.';

  @override
  String get nasheedsPrev => 'النشيد السابق';

  @override
  String get nasheedsSearch => 'ابحث عن نشيد أو منشد';

  @override
  String get nasheedsTitle => 'أناشيد';

  @override
  String get navAdhkar => 'الأذكار';

  @override
  String get navBookmarks => 'العلامات';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navMore => 'المزيد';

  @override
  String get navPrayer => 'الصلاة';

  @override
  String get navQuran => 'القرآن';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get navVideos => 'فيديوهات';

  @override
  String get offlineDone => 'تم الحفظ، يمكنك الاستماع بدون إنترنت';

  @override
  String get offlineDownload => 'تحميل للاستماع بدون إنترنت';

  @override
  String get offlineFailed => 'تعذّر التحميل، تحقّق من الإنترنت وحاول مرة أخرى';

  @override
  String get offlineSavedDelete => 'محفوظة على الهاتف — اضغط للحذف';

  @override
  String get parentLockAge13plus => '13 أو أكثر';

  @override
  String get parentLockAgeAsk => 'اختر فئتك العمرية';

  @override
  String get parentLockAgeTitle => 'قبل ما تفتح الفيديوهات';

  @override
  String get parentLockAgeUnder13 => 'أقل من 13';

  @override
  String get parentLockAnswer => 'الإجابة';

  @override
  String get parentLockBack => 'رجوع لفيديوهات الأطفال';

  @override
  String parentLockChallenge(String a, String b) {
    return 'سؤال للكبار: كام حاصل ضرب $a × $b؟';
  }

  @override
  String get parentLockChallengeWrong => 'الإجابة غلط';

  @override
  String get parentLockConfirm => 'اكتب الرقم مرة تانية للتأكيد';

  @override
  String get parentLockEnter => 'اكتب الرقم السري لفتح الفيديوهات';

  @override
  String get parentLockForgot => 'نسيت الرقم؟';

  @override
  String get parentLockHandOver => 'ادّي الموبايل لولي الأمر عشان يختار الرقم السري.';

  @override
  String get parentLockIntro =>
      'الفيديوهات والمقاطع القصيرة جاية من YouTube و Instagram، فهي مقفولة للأطفال ويفتحها ولي الأمر برقم سري.';

  @override
  String get parentLockKidsNote => 'دي فيديوهات قسم الأطفال. باقي الفيديوهات بيفتحها ولي الأمر بالرقم السري.';

  @override
  String get parentLockKidsTitle => 'فيديوهات للأطفال';

  @override
  String get parentLockLockNow => 'اقفل الفيديوهات';

  @override
  String get parentLockMismatch => 'الرقمين مش زي بعض، ابدأ من الأول';

  @override
  String get parentLockNext => 'التالي';

  @override
  String get parentLockParentOpen => 'ولي الأمر: افتح كل الفيديوهات';

  @override
  String get parentLockPin => 'الرقم السري';

  @override
  String get parentLockReset => 'اختار رقم جديد';

  @override
  String get parentLockSave => 'حفظ الرقم';

  @override
  String get parentLockSetTitle => 'ولي الأمر: اختار رقم سري من 4 أرقام';

  @override
  String get parentLockTitle => 'قفل ولي الأمر';

  @override
  String get parentLockUnlock => 'فتح';

  @override
  String get parentLockWrong => 'الرقم غلط، حاول تاني';

  @override
  String get playerExpand => 'تكبير المشغّل';

  @override
  String get playerMinimize => 'تصغير المشغّل';

  @override
  String get playerNext => 'التالي';

  @override
  String get playerOpen => 'ارجع لشاشة اللي شغال';

  @override
  String get playerPrev => 'السابق';

  @override
  String get playerTitle => 'مشغّل الصوت';

  @override
  String podcastContinue(String series, String n) {
    return 'أكمل: $series · الحلقة $n';
  }

  @override
  String podcastContinueBtn(String n) {
    return 'أكمل الحلقة $n';
  }

  @override
  String podcastCount(String n) {
    return '$n حلقة';
  }

  @override
  String get podcastDownloadAll => 'تحميل البرنامج';

  @override
  String get podcastDownloadedAll => 'البرنامج كله محمّل';

  @override
  String podcastLesson(String n) {
    return 'الحلقة $n';
  }

  @override
  String podcastNote(String series, String episodes) {
    return 'برامج بودكاست إسلامية مختارة: $series برنامج و$episodes حلقة. استمع مباشرة أو حمّل الحلقة أو البرنامج كله لتسمعه بدون إنترنت.';
  }

  @override
  String get podcastStart => 'ابدأ من الحلقة الأولى';

  @override
  String get podcastTitle => 'بودكاست';

  @override
  String get prayerAdjust => 'تعديل يدوي (بالدقائق)';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerAsrHanafi => 'الحنفي';

  @override
  String get prayerAsrMethod => 'مذهب العصر';

  @override
  String get prayerAsrStandard => 'الجمهور (الشافعي والمالكي والحنبلي)';

  @override
  String get prayerAutoLocation => 'تحديد الموقع تلقائيًا';

  @override
  String get prayerAutoLocationNote => 'يُحدَّث موقعك عند فتح التطبيق لتبقى المواقيت صحيحة إذا سافرت.';

  @override
  String get prayerBackToToday => 'العودة إلى اليوم';

  @override
  String get prayerCalendarTitle => 'تقويم الصلاة الشهري';

  @override
  String get prayerCity => 'المدينة';

  @override
  String get prayerClock => 'صيغة الوقت';

  @override
  String get prayerClock12 => '١٢ ساعة (١:٠٥ م)';

  @override
  String get prayerClock24 => '٢٤ ساعة (١٣:٠٥)';

  @override
  String get prayerCompactNote => 'لتغيير المدينة أو طريقة الحساب أو تنبيهات الأذان اضغط تعديل أوقات الصلاة.';

  @override
  String prayerCompassLabel(String deg) {
    return 'البوصلة: القبلة على $deg° باتجاه عقارب الساعة من الشمال';
  }

  @override
  String prayerDate(String date) {
    return 'التاريخ: $date';
  }

  @override
  String get prayerDayCol => 'اليوم';

  @override
  String prayerDecrease(String name) {
    return 'إنقاص دقيقة من $name';
  }

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerEditTimes => 'تعديل أوقات الصلاة';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerGeoDenied => 'رُفض إذن الموقع. اختر مدينة من القائمة بدلًا من ذلك.';

  @override
  String get prayerGeoUnavailable => 'تعذّر تحديد الموقع. تأكد من تشغيل خدمة الموقع أو اختر مدينة.';

  @override
  String get prayerGregorian => 'ميلادي';

  @override
  String prayerHighLat(String list) {
    return 'طُبّقت قاعدة خطوط العرض العليا على: $list';
  }

  @override
  String get prayerHijri => 'هجري';

  @override
  String get prayerHijriCol => 'هجري';

  @override
  String prayerIn(String time) {
    return 'بعد $time';
  }

  @override
  String prayerIncrease(String name) {
    return 'زيادة دقيقة إلى $name';
  }

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get prayerLocating => 'جارٍ تحديد الموقع…';

  @override
  String get prayerLocationServices => 'خدمات الموقع';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerMethod => 'طريقة الحساب';

  @override
  String prayerMinutesValue(String n) {
    return '$n دقيقة';
  }

  @override
  String prayerNext(String name) {
    return 'الصلاة القادمة: $name';
  }

  @override
  String get prayerNextDay => 'اليوم التالي';

  @override
  String get prayerNextMonth => 'الشهر التالي';

  @override
  String get prayerNoPrayerToday => 'لا يمكن حساب المواقيت هنا اليوم (نهار أو ليل قطبي)';

  @override
  String get prayerNorth => 'ش';

  @override
  String get prayerOpenCalendar => 'التقويم الشهري';

  @override
  String get prayerPrevDay => 'اليوم السابق';

  @override
  String get prayerPrevMonth => 'الشهر السابق';

  @override
  String get prayerQibla => 'اتجاه القبلة';

  @override
  String prayerQiblaDeg(String deg) {
    return '$deg° من الشمال الجغرافي';
  }

  @override
  String get prayerQiblaNote => 'رسم ثابت: وجّه أعلى الهاتف نحو الشمال الجغرافي.';

  @override
  String get prayerResetAdjust => 'إعادة ضبط التعديلات';

  @override
  String get prayerSearchCity => 'ابحث عن مدينة';

  @override
  String get prayerSelectCity => 'اختر المدينة';

  @override
  String get prayerShareCalendar => 'مشاركة التقويم';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String prayerTimezone(String tz) {
    return 'المنطقة الزمنية: $tz';
  }

  @override
  String get prayerTitle => 'مواقيت الصلاة';

  @override
  String get prayerUseLocation => 'استخدم موقعي';

  @override
  String qiblaAccuracy(String n) {
    return 'دقة البوصلة الآن: ± $n°';
  }

  @override
  String get qiblaCalibrateBody =>
      'حرّك الهاتف في الهواء على شكل الرقم ٨ عدة مرات، وابتعد عن المعادن والأجهزة الكهربائية، وانزع الجراب إن كان فيه مغناطيس.';

  @override
  String get qiblaCalibrateTitle => 'البوصلة تحتاج معايرة';

  @override
  String qiblaDeclination(String deg) {
    return 'مع تصحيح فرق الشمال المغناطيسي عن الحقيقي: $deg°';
  }

  @override
  String get qiblaDirection => 'اتجاه القبلة';

  @override
  String get qiblaDistance => 'المسافة إلى الكعبة';

  @override
  String get qiblaEast => 'ق';

  @override
  String get qiblaFacing => 'أنت متجه نحو القبلة';

  @override
  String qiblaHeading(String deg) {
    return 'اتجاه الهاتف: $deg°';
  }

  @override
  String get qiblaLiveNote =>
      'أمسك الهاتف أفقيًا بعيدًا عن المعادن والمغناطيس، وإن اضطربت القراءة فحرّكه على شكل الرقم ٨. تشير بوصلة الهاتف إلى الشمال المغناطيسي، ويصحّحها التطبيق إلى الشمال الحقيقي لمدينتك.';

  @override
  String get qiblaLocateFailed => 'تعذّر تحديد موقعك. فعّل خدمات الموقع وحاول مرة أخرى.';

  @override
  String get qiblaMapCheck => 'تأكّد من الاتجاه على خريطة جوجل للقبلة';

  @override
  String get qiblaPlaceNote => 'اتجاه القبلة محسوب لهذا الموقع. اضغط زر الموقع إن كنت في مكان آخر.';

  @override
  String get qiblaSouth => 'ج';

  @override
  String get qiblaStatic =>
      'لا تتوفر قراءة للبوصلة على هذا الجهاز: يبيّن الرسم اتجاه القبلة بالنسبة إلى الشمال الحقيقي.';

  @override
  String get qiblaTipsTitle => 'لقراءة دقيقة';

  @override
  String get qiblaTitle => 'القبلة';

  @override
  String qiblaTurnLeft(String deg) {
    return 'استدر يسارًا $deg°';
  }

  @override
  String qiblaTurnRight(String deg) {
    return 'استدر يمينًا $deg°';
  }

  @override
  String get qiblaWaiting => 'جارٍ قراءة البوصلة…';

  @override
  String get qiblaWest => 'غ';

  @override
  String quranAyahCount(String count) {
    return '$count آية';
  }

  @override
  String quranAyahN(String n) {
    return 'الآية $n';
  }

  @override
  String get quranBookmark => 'حفظ علامة على الآية';

  @override
  String get quranBookmarkRemoved => 'تم حذف العلامة';

  @override
  String get quranBookmarked => 'تم حفظ العلامة';

  @override
  String get quranClearSearch => 'مسح البحث';

  @override
  String get quranContinueReading => 'متابعة القراءة';

  @override
  String get quranFilter => 'تصفية السور';

  @override
  String get quranFilterHint => 'الاسم أو الرقم';

  @override
  String get quranGo => 'اذهب';

  @override
  String get quranGoToPage => 'اذهب إلى صفحة';

  @override
  String quranHizbN(String n) {
    return 'الحزب $n';
  }

  @override
  String get quranIndex => 'فهرس السور';

  @override
  String get quranIndexSearch => 'البحث';

  @override
  String quranJuz(String juz) {
    return 'الجزء $juz';
  }

  @override
  String quranJuzInMushaf(String juz) {
    return 'افتح $juz في صفحات المصحف';
  }

  @override
  String quranJuzLine(String surah, String ayah, String page) {
    return 'يبدأ من $surah: $ayah - الصفحة $page';
  }

  @override
  String get quranJuzOrdinals =>
      'الأول|الثاني|الثالث|الرابع|الخامس|السادس|السابع|الثامن|التاسع|العاشر|الحادي عشر|الثاني عشر|الثالث عشر|الرابع عشر|الخامس عشر|السادس عشر|السابع عشر|الثامن عشر|التاسع عشر|العشرون|الحادي والعشرون|الثاني والعشرون|الثالث والعشرون|الرابع والعشرون|الخامس والعشرون|السادس والعشرون|السابع والعشرون|الثامن والعشرون|التاسع والعشرون|الثلاثون';

  @override
  String quranJuzTitle(String ordinal) {
    return 'الجزء $ordinal';
  }

  @override
  String get quranListView => 'عرض كقائمة';

  @override
  String get quranMeccan => 'مكية';

  @override
  String get quranMedinan => 'مدنية';

  @override
  String get quranNextPage => 'الصفحة التالية';

  @override
  String get quranNoResults => 'لا توجد نتائج';

  @override
  String get quranOpenMushaf => 'فتح صفحات المصحف';

  @override
  String quranPage(String page) {
    return 'صفحة $page';
  }

  @override
  String get quranPageInvalid => 'أدخل رقمًا صحيحًا من ١ إلى ٦٠٤';

  @override
  String get quranPageNumberHint => '١–٦٠٤';

  @override
  String get quranPages => 'صفحات المصحف';

  @override
  String get quranPrevPage => 'الصفحة السابقة';

  @override
  String quranQuarterLine(String surah, String ayah, String page) {
    return '$surah: $ayah - الصفحة $page';
  }

  @override
  String quranQuarterOfHizb(String q, String n) {
    return 'الربع $q من الحزب $n';
  }

  @override
  String get quranRemoveBookmark => 'حذف العلامة';

  @override
  String quranResultsCount(String count) {
    return '$count نتيجة';
  }

  @override
  String get quranSearch => 'البحث في القرآن';

  @override
  String get quranSearchAction => 'ابحث';

  @override
  String get quranSearchHint => 'اكتب كلمة';

  @override
  String get quranSearchPrompt => 'البحث يتجاهل التشكيل';

  @override
  String get quranSearchTooShort => 'اكتب حرفين عربيين على الأقل';

  @override
  String get quranShowTranslation => 'إظهار الترجمة الإنجليزية';

  @override
  String get quranStartReading => 'ابدأ القراءة';

  @override
  String quranSurahAyah(String surah, String ayah) {
    return '$surah : $ayah';
  }

  @override
  String quranSurahLine(String page, String count, String kind) {
    return 'الصفحة $page - آياتها $count - $kind';
  }

  @override
  String quranSurahN(String n) {
    return 'سورة $n';
  }

  @override
  String quranSurahTitle(String name) {
    return 'سورة $name';
  }

  @override
  String get quranSurahs => 'السور';

  @override
  String get quranTabJuz => 'الأجزاء';

  @override
  String get quranTabQuarters => 'الأرباع';

  @override
  String get quranTabSurahs => 'السور';

  @override
  String get quranTajweed => 'أحكام التلاوة والتجويد';

  @override
  String get quranTajweedSub => 'دروس صوتية ومرئية في «افهم دينك»';

  @override
  String get radioAll => 'كل الإذاعات';

  @override
  String get radioAudio => 'صوتي';

  @override
  String get radioDuration => 'مدة التشغيل';

  @override
  String get radioListen => 'استماع';

  @override
  String get radioLiveNote => 'بث مباشر. اختار إذاعة تانية من القائمة أو من \"كل الإذاعات\".';

  @override
  String get radioLiveVideo => 'مباشر الآن فيديو';

  @override
  String get radioLonger => 'زيادة المدة';

  @override
  String get radioMadinah => 'المسجد النبوي';

  @override
  String get radioMadinahSub => 'المدينة المنورة';

  @override
  String get radioMakkah => 'المسجد الحرام';

  @override
  String get radioMakkahSub => 'مكة المكرمة';

  @override
  String radioMin(String n) {
    return '$n دقيقة';
  }

  @override
  String get radioMushaf => 'إذاعة المصحف كاملًا بصوت القارئ';

  @override
  String get radioNote => 'تلاوة متصلة للمصحف كاملًا تبدأ من سورة عشوائية.';

  @override
  String radioNowPlaying(String surah) {
    return 'سورة $surah';
  }

  @override
  String get radioPause => 'إيقاف مؤقت';

  @override
  String get radioShorter => 'تقليل المدة';

  @override
  String get radioTitle => 'إذاعة القرآن الكريم';

  @override
  String get radioUnlimited => 'غير محدود';

  @override
  String get radioVideoClose => 'إغلاق الفيديو';

  @override
  String get radioVideoFull => 'ملء الشاشة';

  @override
  String get radiosFeatured => 'بث مباشر';

  @override
  String get radiosMore => 'إذاعات أخرى';

  @override
  String get radiosTitle => 'إذاعات متنوعة';

  @override
  String get readerBack => 'رجوع إلى الفهرس';

  @override
  String get readerBasmalaNow => 'تُتلى البسملة الآن';

  @override
  String get readerBookmarks => 'إشارات مرجعية';

  @override
  String get readerExitFull => 'إظهار الأدوات';

  @override
  String get readerFont => 'حجم الخط';

  @override
  String get readerFontBigger => 'تكبير الخط';

  @override
  String get readerFontBiggerShort => 'تكبير';

  @override
  String get readerFontMadina => 'خط المدينة';

  @override
  String get readerFontMenuTitle => 'خط المصحف';

  @override
  String readerFontNow(String font) {
    return 'الخط الآن: $font';
  }

  @override
  String get readerFontOptAll => 'تحميل المصحف كامل مرة واحدة';

  @override
  String get readerFontOptHint => 'خط المدينة للقراءة بدون إنترنت، ولا يتحمّل مرة أخرى';

  @override
  String readerFontOptSurah(String name) {
    return 'تحميل سورة $name كاملة';
  }

  @override
  String readerFontOptSwitch(String font) {
    return 'التبديل إلى $font';
  }

  @override
  String get readerFontOptTajweed => 'المصحف المجوّد (ملوّن بأحكام التجويد)';

  @override
  String get readerFontOptTajweedHint => 'خط المدينة نفسه، كل حرف بلون حكمه. يتحمّل مرة واحدة';

  @override
  String get readerFontSaved => 'محفوظ على الجهاز';

  @override
  String readerFontSize(String size) {
    return 'حجم الخط: $size — اضغط للتكبير';
  }

  @override
  String get readerFontSmaller => 'تصغير الخط';

  @override
  String get readerFontSmallerShort => 'تصغير';

  @override
  String get readerFontSwitchShort => 'تغيير الخط';

  @override
  String get readerFontTajweed => 'المصحف المجوّد';

  @override
  String get readerFontTajweedSub => 'المستخدم الآن: المصحف المجوّد';

  @override
  String get readerFontUthmani => 'الخط العثماني';

  @override
  String get readerFullHint => 'للتقليب: اسحب الصفحة أو اضغط السهمين. لإظهار الأدوات اضغط «إظهار الأدوات».';

  @override
  String get readerFullScreen => 'ملء الشاشة';

  @override
  String get readerGuide1 => 'اضغط على أي آية لتظهر خياراتها تحت الصفحة: استماع، تفسير الآية، علامة، نسخ، مشاركة.';

  @override
  String get readerGuide2 => 'للتقليب: اسحب الصفحة، أو استخدم شريط الصفحات تحتها.';

  @override
  String get readerGuide3 => 'زر «ملء الشاشة» في الشريط السفلي يخفي الأدوات، وزر «إظهار الأدوات» أعلى الصفحة يرجعها.';

  @override
  String get readerGuide4 => '«استماع مع التفسير» يعرض الصفحة وتفسيرها معًا أثناء التلاوة.';

  @override
  String get readerGuideTitle => 'طريقة استخدام المصحف';

  @override
  String get readerHelp => 'مساعدة';

  @override
  String get readerHelp1 => 'اسحب الصفحة يمينًا للتالية ويسارًا للسابقة، أو استخدم شريط الصفحات.';

  @override
  String get readerHelp2 => 'المس أي آية لتستمع إليها وترى تفسيرها.';

  @override
  String get readerHelp3 => 'زر «استماع مع التفسير» يقسم الشاشة نصفين: الآية التي تُتلى الآن، وتحتها تفسيرها المختصر.';

  @override
  String get readerHelpTitle => 'طريقة الاستخدام';

  @override
  String get readerHideTafsir => 'إخفاء التفسير';

  @override
  String get readerHintClose => 'فهمت';

  @override
  String get readerIndex => 'الفهرس';

  @override
  String get readerKhatma => 'الختمة';

  @override
  String readerKhatmaContinue(String page) {
    return 'تابع من الصفحة $page';
  }

  @override
  String get readerKhatmaDone => 'أتممت الختمة، تقبّل الله منك.';

  @override
  String readerKhatmaLeft(String left) {
    return 'بقي $left صفحة';
  }

  @override
  String get readerKhatmaNone => 'لم تبدأ ختمة بعد. ابدأ ختمة جديدة وسيُحسب تقدمك من آخر صفحة تقرؤها.';

  @override
  String readerKhatmaProgress(String done, String pct) {
    return 'قرأت $done من ٦٠٤ صفحة ($pct٪)';
  }

  @override
  String get readerKhatmaReset => 'إلغاء الختمة';

  @override
  String readerKhatmaSince(String date) {
    return 'بدأت في $date';
  }

  @override
  String get readerKhatmaStart => 'ابدأ ختمة جديدة من الفاتحة';

  @override
  String get readerKhatmaTitle => 'الختمة';

  @override
  String get readerListenWithTafsir => 'استماع مع التفسير';

  @override
  String get readerNextJuz => 'الجزء التالي';

  @override
  String get readerNextPage => 'الصفحة التالية';

  @override
  String get readerNextSurah => 'السورة التالية';

  @override
  String get readerPickAyah => 'اضغط على أي آية لتظهر خياراتها هنا';

  @override
  String get readerPickJuz => 'اختر الجزء';

  @override
  String get readerPlayAyah => 'استمع للآية';

  @override
  String get readerPlayWithTafsir => 'استماع مع التفسير';

  @override
  String get readerPlayerHide => 'إخفاء المشغّل';

  @override
  String get readerPlayerShow => 'إظهار المشغّل';

  @override
  String get readerPrevJuz => 'الجزء السابق';

  @override
  String get readerPrevPage => 'الصفحة السابقة';

  @override
  String get readerPrevSurah => 'السورة السابقة';

  @override
  String get readerPrintedDownload => 'تحميل المصحف كامل';

  @override
  String get readerPrintedLater => 'لاحقًا';

  @override
  String get readerPrintedLook => 'تبديل بين الخط العثماني وخط المدينة (خط المدينة اختياري ويتحمّل من الإنترنت)';

  @override
  String get readerPrintedLookShort => 'خط المدينة';

  @override
  String get readerPrintedOffer => 'خط المدينة: حمّله للمصحف كامل مرة واحدة واقرأ بدون إنترنت (حوالي ١٤٠ ميجا)';

  @override
  String get readerPrintedResume => 'أكمل التحميل';

  @override
  String get readerPrintedSavedAll => 'خط المدينة محفوظ على الجهاز للمصحف كله، ولن يُحمَّل مرة أخرى';

  @override
  String readerRepeatN(String n) {
    return 'التكرار: $n';
  }

  @override
  String get readerSearch => 'البحث';

  @override
  String get readerShowPage => 'عرض الصفحة';

  @override
  String get readerSplitTafsir => 'تفسير مختصر';

  @override
  String get readerSplitTitle => 'الآية التي تُتلى الآن';

  @override
  String get readerTabAyat => 'الآيات';

  @override
  String get readerTabJuz => 'الجزء كاملاً';

  @override
  String get readerTabMushaf => 'المصحف';

  @override
  String get readerTabSurah => 'السورة كاملة';

  @override
  String get readerTabTafsir => 'التفسير';

  @override
  String get readerTafsirBeside => 'التفسير بجانب الصفحة';

  @override
  String get readerTafsirBesideJuz => 'التفسير بجانب الجزء';

  @override
  String get readerTafsirBesideShort => 'التفسير';

  @override
  String get readerTafsirBesideSurah => 'التفسير بجانب السورة';

  @override
  String get readerTjBox => 'إطار: آخر الكلمة قبل علامة الوقف، يتغيّر نطقه إذا وقفت';

  @override
  String get readerTjGhunna => 'غُنّة وإخفاء';

  @override
  String get readerTjLegendNote =>
      'الألوان على الحروف حسب حكم التجويد فقط، والنص نص مجمع الملك فهد كما هو. التلوين من Quran.com.';

  @override
  String get readerTjLegendTitle => 'معاني الألوان';

  @override
  String get readerTjMaddJaiz => 'مدّ جائز ٢ أو ٤ أو ٦ (عند الوقف)';

  @override
  String get readerTjMaddLazim => 'مدّ لازم ٦ حركات';

  @override
  String get readerTjMaddTabii => 'مدّ طبيعي حركتان';

  @override
  String get readerTjMaddWajib => 'مدّ واجب ٤ أو ٥ حركات';

  @override
  String get readerTjQalqala => 'قلقلة';

  @override
  String get readerTjSilent => 'إدغام، وحروف لا تُنطق';

  @override
  String get readerTjTafkhim => 'تفخيم';

  @override
  String readerZoomReset(String pct) {
    return '$pct٪ · الحجم العادي';
  }

  @override
  String get reelsAddChannel => 'أضف القناة';

  @override
  String get reelsBack => 'رجوع';

  @override
  String get reelsCatAdmonition => 'نصائح ومواعظ';

  @override
  String get reelsCatLesson => 'درس ديني';

  @override
  String get reelsCatRecitation => 'تلاوة قرآنية';

  @override
  String get reelsEmpty => 'لا توجد مقاطع لعرضها الآن.';

  @override
  String get reelsFeed => 'مقاطع';

  @override
  String get reelsGroupAll => 'الكل';

  @override
  String get reelsGroupFamous => 'أشهر القرّاء';

  @override
  String get reelsGroupGolden => 'الجيل الذهبي المصري';

  @override
  String get reelsGroupHaramain => 'أئمة الحرمين';

  @override
  String get reelsGroupMadinah => 'أئمة المسجد النبوي';

  @override
  String get reelsGroupMakkah => 'أئمة الحرم المكي';

  @override
  String get reelsGroupLoading => 'جارٍ جلب تلاوات هذه المجموعة…';

  @override
  String reelsHidden(String name) {
    return 'تم إخفاء $name';
  }

  @override
  String get reelsHiddenLabel => 'مخفي';

  @override
  String get reelsHide => 'إخفاء هذا القارئ';

  @override
  String get reelsLiveBadge => 'مباشر';

  @override
  String get reelsLiveMadinah => 'المسجد النبوي · المدينة المنورة';

  @override
  String get reelsLiveMakkah => 'المسجد الحرام · مكة المكرمة';

  @override
  String get reelsLiveTitle => 'بث مباشر من الحرمين';

  @override
  String get reelsLoading => 'جارٍ جلب أحدث المقاطع…';

  @override
  String get reelsMyChannels => 'قنواتك';

  @override
  String get reelsNext => 'المقطع التالي';

  @override
  String get reelsNote =>
      'التلاوات معروضة من يوتيوب بمشغّله الرسمي، وتأتي تلقائيًا من قنوات قرّاء موثوقة اعتمدها التطبيق. القسم للتلاوات فقط.';

  @override
  String get reelsOffline => 'تعذّر الوصول إلى يوتيوب. تحقّق من الاتصال بالإنترنت ثم أعد المحاولة.';

  @override
  String get reelsOpenInstagram => 'افتح على إنستجرام';

  @override
  String get reelsOpenYoutube => 'افتح على يوتيوب';

  @override
  String get reelsPending => 'لم تتم مراجعة هذا المقطع شرعياً بعد — يظهر لك لأن وضع المراجعة مفعّل';

  @override
  String get reelsPlatformInstagram => 'إنستجرام';

  @override
  String get reelsPlatformYoutube => 'يوتيوب';

  @override
  String reelsPosition(String n, String total) {
    return 'المقطع $n من $total';
  }

  @override
  String get reelsPrev => 'المقطع السابق';

  @override
  String get reelsReciters => 'القرّاء';

  @override
  String get reelsRecitersHint => 'اختر القرّاء الذين تظهر تلاواتهم لك';

  @override
  String get reelsRemoveChannel => 'احذف القناة';

  @override
  String get reelsRetry => 'إعادة المحاولة';

  @override
  String reelsReviewedBy(String name) {
    return 'راجعه: $name';
  }

  @override
  String get reelsReviewerHint => 'لعرض المقاطع التي لم تُراجع بعد';

  @override
  String get reelsReviewerMode => 'وضع المراجعة';

  @override
  String get reelsSave => 'حفظ';

  @override
  String get reelsSaved => 'المحفوظة';

  @override
  String get reelsSavedEmpty => 'لم تحفظ أي تلاوة بعد. اضغط «حفظ» على أي تلاوة لتجدها هنا.';

  @override
  String get reelsSearch => 'ابحث عن قناة';

  @override
  String get reelsSearchHint => 'اكتب اسم القناة أو الشيخ';

  @override
  String get reelsSearchNone => 'لا توجد نتائج، أو لا يوجد اتصال بالإنترنت.';

  @override
  String get reelsSeeAll => 'الكل';

  @override
  String get reelsShare => 'مشاركة';

  @override
  String get reelsShareCopied => 'تم نسخ الرابط';

  @override
  String get reelsShowHidden => 'إظهار القرّاء المخفيين';

  @override
  String get reelsShown => 'ظاهر';

  @override
  String get reelsSub => 'تلاوات قرّاء مصر الكبار وأئمة الحرمين وأشهر القرّاء';

  @override
  String get reelsSuggested => 'قنوات إسلامية مقترحة لك';

  @override
  String get reelsSuggestedHint => 'التطبيق بيضيف من القنوات دي تلقائيًا حسب اللي بتتفرج عليه أكتر.';

  @override
  String get reelsTapToPlay => 'اضغط للتشغيل';

  @override
  String get reelsTitle => 'فيديوهات تلاوات متنوعة وبث الحرمين مباشر';

  @override
  String get reelsTrusted => 'قارئ موثوق';

  @override
  String get reelsUndo => 'تراجع';

  @override
  String get reelsUnsave => 'محفوظة';

  @override
  String get reportAction => 'بلّغ عن خطأ';

  @override
  String get reportPrompt => 'لاحظت خطأ في هذه الصفحة؟';

  @override
  String reportTitle(String page) {
    return 'خطأ في: $page';
  }

  @override
  String get rukhasAnswer => 'الجواب';

  @override
  String get rukhasIntroBody => 'فتاوى سماحة الشيخ ابن باز رحمه الله في الأخذ بالرخص، منقولة بنصها من موقعه الرسمي.';

  @override
  String get rukhasIntroOpen => 'اقرأ المقدمة';

  @override
  String get rukhasIntroTitle => 'ما هي الرخصة؟';

  @override
  String get rukhasListen => 'استمع للفتوى بصوت الشيخ';

  @override
  String rukhasNext(String title) {
    return 'التالي: $title';
  }

  @override
  String get rukhasQuestion => 'السؤال';

  @override
  String get rukhasRecent => 'آخر ما قرأت';

  @override
  String get rukhasShare => 'مشاركة';

  @override
  String get rukhasSource => 'المصدر';

  @override
  String get rukhasSourceName => 'فتاوى ابن باز';

  @override
  String get rukhasTitle => 'الرُّخَص الشرعية';

  @override
  String rukhasTopicsCount(String count) {
    return '$count موضوعات';
  }

  @override
  String get rukhasVerbatim =>
      'نصوص الفتاوى منقولة حرفيًّا من الموقع الرسمي لسماحة الشيخ عبد العزيز بن باز رحمه الله (binbaz.org.sa).';

  @override
  String get ruqyahAllTypes => 'كل الأنواع';

  @override
  String ruqyahAllTypesSub(String n) {
    return '$n نوعًا مسموعًا';
  }

  @override
  String get ruqyahAudioOnly => 'هذا النوع مسموع فقط.';

  @override
  String get ruqyahAudioOnlyTag => 'مسموعة';

  @override
  String ruqyahAyah(String surah, String n) {
    return '$surah: الآية $n';
  }

  @override
  String get ruqyahBooks => 'من كتب أهل العلم';

  @override
  String get ruqyahDua => 'من السنة';

  @override
  String get ruqyahEvidence => 'دليل الرقية بالقرآن والسنة';

  @override
  String ruqyahFrom(String surah, String from, String to) {
    return '$surah: الآيات $from–$to';
  }

  @override
  String get ruqyahFull => 'الرقية كاملة بصوت الشيخ مشاري العفاسي';

  @override
  String ruqyahFullSub(String n) {
    return '$n دقيقة · اضغط أيقونة التحميل لتسمعها بدون إنترنت';
  }

  @override
  String get ruqyahHabashiPage => 'اختيار الآيات وتلاوتها: الشيخ خالد بن إبراهيم الحبشي.';

  @override
  String get ruqyahHabashiText =>
      'الآيات من نص مصحف المدينة، والأدعية كما يقرؤها الشيخ؛ وما لم نجد له حديثًا كُتب بجانبه «من دعاء الشيخ».';

  @override
  String get ruqyahHeader => 'الرقية الشرعية';

  @override
  String get ruqyahIbnBazSub => 'آيات وأدعية من السنة · مقروءة ومسموعة';

  @override
  String get ruqyahJamiaSub => 'آيات و١١ دعاءً من السنة · بعدّاد';

  @override
  String get ruqyahKids => 'رقية الأطفال';

  @override
  String get ruqyahKidsFullSub => 'الفاتحة وآية الكرسي وخواتيم البقرة والمعوذات ورقية جبريل';

  @override
  String get ruqyahKidsNote =>
      'ما كان النبي ﷺ يعوّذ به الحسن والحسين، ثم الفاتحة وآية الكرسي وخواتيم البقرة والإخلاص والمعوذتين، ثم رقية جبريل للنبي ﷺ. اقرأها على طفلك أو استمع لها.';

  @override
  String get ruqyahKidsShortSub => 'ما كان النبي ﷺ يعوّذ به الحسن والحسين والمعوذات';

  @override
  String get ruqyahKidsTitle => 'الرقية الشرعية للأطفال';

  @override
  String get ruqyahListenQuran => 'استمع للآيات';

  @override
  String ruqyahListenSub(String n) {
    return '$n دقيقة · اضغط أيقونة التحميل لتسمعها بدون إنترنت';
  }

  @override
  String ruqyahListenTo(String title) {
    return 'استمع: $title';
  }

  @override
  String get ruqyahMadeAudio => 'التسجيل: الآيات بصوت الشيخ مشاري العفاسي، والأدعية من تسجيلات حصن المسلم.';

  @override
  String get ruqyahMainSub => 'مقروءة ومسموعة بصوت الشيخ خالد الحبشي';

  @override
  String ruqyahMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String get ruqyahNote =>
      'آيات القرآن وأدعية السنة التي يُرقى بها، كما ذكرها أهل العلم. اقرأها أو استمع لها، واضغط على أي آية لترى تفسيرها.';

  @override
  String get ruqyahRead => 'اقرأ';

  @override
  String ruqyahRepeat(String n) {
    return 'تُقال $n مرات';
  }

  @override
  String ruqyahRepeatTimes(String n) {
    return 'تُقرأ $n مرات';
  }

  @override
  String get ruqyahSihrSub => 'خطوة بخطوة من فتوى سماحة الشيخ ابن باز';

  @override
  String ruqyahSource(String src) {
    return 'المصدر: $src';
  }

  @override
  String get ruqyahTextOnly => 'مقروءة فقط';

  @override
  String get ruqyahTextToo => 'مقروءة ومسموعة';

  @override
  String get ruqyahTitle => 'الرقية الشرعية';

  @override
  String get ruqyahTypes => 'أنواع الرقية';

  @override
  String sahabaAudioCount(String n) {
    return '$n مسموعة';
  }

  @override
  String get sahabaBadgeAudio => 'مسموعة';

  @override
  String get sahabaBadgeDone => 'قرأتها';

  @override
  String get sahabaBadgeRead => 'مقروءة';

  @override
  String get sahabaContents => 'الفهرس';

  @override
  String get sahabaContinue => 'أكمل القراءة';

  @override
  String get sahabaEntrySub =>
      'العشرة المبشرون بالجنة · أشهر الصحابة · أمهات المؤمنين · التابعون · الأنبياء · السيرة · قصص من السنة — تُقرأ وتُسمع';

  @override
  String get sahabaExplain => 'الشرح الميسّر';

  @override
  String get sahabaIntro => 'قصص قصيرة منقولة حرفيًا من كتب منشورة، وفوق كثير منها حلقة صوتية من سلاسل «افهم دينك».';

  @override
  String get sahabaLibrary => 'المكتبة';

  @override
  String sahabaLibraryCount(String books, String stories) {
    return '$books كتب · $stories قصة';
  }

  @override
  String get sahabaListen => 'استمع';

  @override
  String sahabaListenFrom(String series, String title) {
    return 'من سلسلة «$series» · $title';
  }

  @override
  String get sahabaLoadError => 'تعذّر تحميل القصص.';

  @override
  String get sahabaMarkRead => 'علّمها مقروءة';

  @override
  String get sahabaMarkedRead => 'سُجّلت «قرأتها»';

  @override
  String get sahabaMarks => 'العلامات:';

  @override
  String get sahabaMeaningsHint => 'الكلمة التي تحتها نقاط: المسها لترى معناها من حواشي الكتاب.';

  @override
  String sahabaMinutes(String n) {
    return 'قراءة $n دقائق';
  }

  @override
  String get sahabaNew => 'جديد';

  @override
  String sahabaNext(String title) {
    return 'التالي: $title';
  }

  @override
  String get sahabaNextInBook => 'القصة التالية في الكتاب';

  @override
  String get sahabaNextPage => 'الصفحة التالية';

  @override
  String get sahabaNoResults => 'لا توجد قصة بهذا الاسم.';

  @override
  String get sahabaNoteProphets =>
      'قصة كل نبي من آيات القرآن الكريم، ومعها حلقات «قصص الأنبياء» للشيخ محمد متولي الشعراوي.';

  @override
  String get sahabaNoteSeerah => 'السيرة النبوية مختصرة بالترتيب، من كتاب «جوامع السيرة» لابن حزم الأندلسي.';

  @override
  String get sahabaNoteSunnah =>
      'قصص صحيحة من السنة النبوية: نص الحديث كما في الصحيح، ثم شرحه الميسّر من موسوعة الأحاديث النبوية.';

  @override
  String get sahabaNoteTabiin => 'من كتاب «صفة الصفوة» لابن الجوزي.';

  @override
  String get sahabaOfDay => 'قصة اليوم';

  @override
  String sahabaPage(String n) {
    return 'ص$n';
  }

  @override
  String sahabaPageNofM(String n, String m) {
    return '$n من $m';
  }

  @override
  String sahabaPageOf(String n) {
    return 'صفحة $n';
  }

  @override
  String get sahabaPrevPage => 'الصفحة السابقة';

  @override
  String get sahabaQuiz => 'اختبر نفسك';

  @override
  String sahabaQuizCount(String n) {
    return '$n أسئلة';
  }

  @override
  String get sahabaQuizFinish => 'النتيجة';

  @override
  String get sahabaQuizNext => 'السؤال التالي';

  @override
  String get sahabaQuizNote => 'كل إجابة صحيحة تظهر معها الجملة من نص القصة نفسها.';

  @override
  String sahabaQuizOf(String i, String n) {
    return 'السؤال $i من $n';
  }

  @override
  String get sahabaQuizPending => 'هذه الأسئلة قيد المراجعة ولم تُنشر بعد.';

  @override
  String get sahabaQuizProof => 'من نص القصة:';

  @override
  String get sahabaQuizRetry => 'أعد المحاولة';

  @override
  String sahabaQuizScore(String score, String total) {
    return 'درجتك $score من $total';
  }

  @override
  String get sahabaQuizStart => 'ابدأ الاختبار';

  @override
  String get sahabaRead => 'اقرأ';

  @override
  String sahabaReadCount(String n) {
    return 'قرأت $n';
  }

  @override
  String sahabaReadOfTotal(String read, String total) {
    return 'قرأت $read من $total';
  }

  @override
  String get sahabaSave => 'حفظ القصة';

  @override
  String get sahabaSaved => 'المحفوظة';

  @override
  String get sahabaSearch => 'ابحث في القصص';

  @override
  String get sahabaSearchHint => 'ابحث بالاسم';

  @override
  String get sahabaShare => 'مشاركة';

  @override
  String get sahabaShareFooter => 'من تطبيق «رتّل وصلِّ» — rattilwasalli.com';

  @override
  String get sahabaShelfNotStarted => 'لم تبدأ';

  @override
  String sahabaShelfRead(String n) {
    return 'قرأت $n';
  }

  @override
  String get sahabaSource => 'المصدر';

  @override
  String get sahabaSourcesNote =>
      'النصوص من: «صور من حياة الصحابة» و«صور من حياة الصحابيات» لعبد الرحمن رأفت الباشا، و«صفة الصفوة» لابن الجوزي، و«جوامع السيرة» لابن حزم، وموسوعة الأحاديث النبوية. القائمة كاملة في صفحة المصادر.';

  @override
  String get sahabaStartReading => 'ابدأ القراءة';

  @override
  String sahabaStoriesCount(String n) {
    return '$n قصة';
  }

  @override
  String get sahabaSunnahSource => 'نص الحديث وشرحه من موسوعة الأحاديث النبوية (HadeethEnc)';

  @override
  String get sahabaTabStory => 'القصة';

  @override
  String get sahabaTextSize => 'حجم الخط';

  @override
  String get sahabaTheEnd => 'تمت القصة';

  @override
  String get sahabaTitle => 'الصحابة والقصص';

  @override
  String get sahabaVerses => 'اقرأ القصة من آيات القرآن';

  @override
  String sahabaVersesSub(String n) {
    return '$n آية بخط المصحف، تُتلى بالقارئ الذي تختاره';
  }

  @override
  String sahabaVol(String n) {
    return 'ج$n';
  }

  @override
  String get sahabaWordMeaning => 'معنى الكلمة (من حواشي الكتاب)';

  @override
  String get settingsAbout => 'عن التطبيق';

  @override
  String get settingsAccount => 'الحساب والمزامنة';

  @override
  String get settingsAccountHint => 'اختياري — مزامنة العلامات بين الأجهزة';

  @override
  String get settingsAppSection => 'التطبيق';

  @override
  String get settingsAuto => 'تلقائي';

  @override
  String get settingsFontPreview => 'معاينة';

  @override
  String get settingsFontSize => 'حجم خط المصحف';

  @override
  String get settingsFree => 'تطبيق مجاني تم إنشاؤه لوجه الله تعالى، بدون مقابل وبدون إعلانات.';

  @override
  String get settingsHijriOffset => 'تعديل التاريخ الهجري';

  @override
  String get settingsHijriOffsetHint => 'أم القرى. عدّله بيوم أو يومين ليطابق الرؤية المعلنة في بلدك.';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageAr => 'العربية';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsManual => 'يدوي';

  @override
  String get settingsMushafPrinted => 'شكل المصحف المطبوع';

  @override
  String get settingsMushafPrintedDownload => 'حمّل خطوط كل الصفحات للقراءة بدون إنترنت';

  @override
  String get settingsMushafPrintedFailed => 'تعذّر التحميل، حاول مرة أخرى';

  @override
  String get settingsMushafPrintedHint =>
      'اختياري، يتحمّل من الإنترنت: صفحات بشكل المصحف الورقي (خطوط صفحات المجمع عن طريق quran.com). الشكل العادي هو نص مجمع الملك فهد وخطه (الإصدار 2.2) المثبت بالبصمة.';

  @override
  String settingsMushafPrintedProgress(String done, String total) {
    return 'جارٍ التحميل: $done من $total';
  }

  @override
  String get settingsMushafPrintedSaved => 'خطوط كل الصفحات محفوظة على الجهاز ولن تُحمَّل مرة أخرى';

  @override
  String get settingsMushafSection => 'المصحف';

  @override
  String get settingsOurApps => 'تطبيقاتنا';

  @override
  String get settingsOurAppsSoon => 'تطبيقات أخرى قريبًا إن شاء الله';

  @override
  String get settingsPalette => 'لون التصميم';

  @override
  String get settingsPaletteEmerald => 'زمردي وذهبي';

  @override
  String get settingsPaletteMadinah => 'ليل المدينة';

  @override
  String get settingsPermissions => 'الصلاحيات والعمل في الخلفية';

  @override
  String get settingsPermissionsHeader => 'الصلاحيات التي يحتاجها التطبيق';

  @override
  String get settingsPermissionsHint => 'الموقع، الإشعارات، البطارية، والأذان والهاتف صامت';

  @override
  String get settingsPrayerAutoHint => 'حسب موقعك وطريقة الحساب المعتمدة في بلدك';

  @override
  String get settingsPrayerManualHint => 'أنت تختار طريقة الحساب وتعدّل الدقائق بنفسك';

  @override
  String get settingsPrayerTimes => 'أوقات الصلاة';

  @override
  String get settingsPrivacy => 'سياسة الخصوصية';

  @override
  String get settingsSources => 'مصادر المحتوى';

  @override
  String get settingsSuggest => 'اطلب تطوير أو اقترح فكرة';

  @override
  String get settingsSuggestTitle => 'اقتراح فكرة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get settingsThemeDark => 'داكن';

  @override
  String get settingsThemeLight => 'فاتح';

  @override
  String get settingsThemeSystem => 'حسب الجهاز';

  @override
  String get settingsTour => 'جولة تعريفية بالتطبيق';

  @override
  String get setupAlarmAction => 'اسمح بالمنبّه';

  @override
  String get setupAlarmBody => 'على iOS 26 وأحدث يرن الأذان كاملاً مثل المنبّه حتى لو الآيفون على الصامت.';

  @override
  String get setupAlarmTitle => 'الأذان كامل كمنبّه';

  @override
  String get setupAppPage => 'صفحة التطبيق';

  @override
  String get setupBatteryAction => 'فتح إعداد البطارية';

  @override
  String get setupBatteryBody =>
      'حتى لا يوقف توفير البطارية الأذان والتطبيق مغلق: من القائمة اختر «رتّل وصلِّ» ثم «عدم التحسين» أو «غير مقيّد».';

  @override
  String get setupBatteryOem =>
      'في بعض الهواتف (شاومي، أوبو، ريلمي، هواوي، فيفو) فعّل كذلك «التشغيل التلقائي» أو «النشاط في الخلفية» من صفحة التطبيق.';

  @override
  String get setupBatteryTitle => 'العمل في الخلفية';

  @override
  String get setupDone => 'تم';

  @override
  String get setupExactBody => 'فعّل «المنبّهات والتذكيرات» لهذا التطبيق، وإلا قد يؤخر أندرويد الأذان بضع دقائق.';

  @override
  String get setupExactTitle => 'الأذان في الدقيقة نفسها';

  @override
  String get setupIntro =>
      'خطوات قليلة حتى تكون المواقيت صحيحة ويصلك الأذان في وقته حتى والتطبيق مغلق. يمكنك تغيير كل ذلك لاحقًا من الإعدادات.';

  @override
  String get setupLocationBody => 'لحساب مواقيت الصلاة واتجاه القبلة لمكانك. يُستخدم أثناء فتح التطبيق فقط.';

  @override
  String get setupLocationCity => 'اختيار مدينة';

  @override
  String get setupLocationDenied => 'لم يُسمح بالموقع. يمكنك اختيار مدينتك بدلًا منه.';

  @override
  String get setupLocationTitle => 'الموقع';

  @override
  String get setupLocationUnavailable => 'تعذّر تحديد الموقع الآن. تأكد من تشغيل الموقع في الهاتف أو اختر مدينتك.';

  @override
  String get setupLocationUse => 'استخدم موقعي';

  @override
  String get setupLockIos =>
      'ولشاشة القفل: اضغط مطوّلاً على شاشة القفل ← «تخصيص» ← «شاشة القفل» ← «إضافة أدوات» ← «رتّل وصلِّ»، فتظهر الصلاة القادمة والوقت الباقي.';

  @override
  String get setupNotifAction => 'تفعيل الأذان';

  @override
  String get setupNotifBody => 'اسمح بالإشعارات حتى يصلك الأذان والتذكيرات.';

  @override
  String get setupNotifDenied => 'الإشعارات غير مسموح بها. افتح إعدادات التطبيق وفعّلها.';

  @override
  String get setupNotifTitle => 'تنبيه الأذان';

  @override
  String get setupOpenSettings => 'فتح الإعدادات';

  @override
  String get setupSilentIos =>
      'على الآيفون لا يسمح النظام لأي تطبيق بتشغيل صوت الإشعار وزر الصامت مفعّل (تسمح Apple بذلك لتطبيقات الطوارئ والصحة فقط). يظهر تنبيه الأذان بلا صوت؛ اترك زر الصامت مغلقًا لتسمع الأذان.';

  @override
  String get setupSilentTitle => 'الأذان والهاتف صامت';

  @override
  String get setupStart => 'ابدأ';

  @override
  String get setupTitle => 'تجهيز التطبيق';

  @override
  String get setupWidgetAction => 'أضف الودجيت';

  @override
  String get setupWidgetAndroidManual =>
      'لو ما ظهرتش رسالة الإضافة: اضغط مطوّلاً على مكان فاضي في الشاشة الرئيسية ← «الأدوات» أو «Widgets» ← «رتّل وصلِّ».';

  @override
  String get setupWidgetBody => 'مواعيد الصلاة والصلاة الجاية والتاريخ الهجري على شاشتك من غير ما تفتح التطبيق.';

  @override
  String get setupWidgetIos =>
      'أبل لا تسمح للتطبيق بإضافته بنفسه: اضغط مطوّلاً على مكان فاضي في الشاشة الرئيسية ← زر «تعديل» أو «+» ← ابحث عن «رتّل وصلِّ» ← اختر الحجم ← «إضافة الودجيت».';

  @override
  String get setupWidgetTitle => 'ودجيت الصلاة على الشاشة الرئيسية';

  @override
  String shabibFromSurah(String name) {
    return 'ما تيسّر من سورة $name';
  }

  @override
  String get shabibLoadError => 'تعذّر تحميل قائمة التلاوات.';

  @override
  String get shabibMoshafs => 'حفص عن عاصم - مرتل (ما تيسّر) · تلاوات مجودة';

  @override
  String get shabibMujawwad => 'تلاوات مجودة';

  @override
  String get shabibMujawwadNote => 'تسجيلات حية من قرآن الفجر والإذاعة والأمسيات، مرتبة حسب السور.';

  @override
  String get shabibMurattal => 'مرتل';

  @override
  String get shabibMurattalNote => 'برواية حفص عن عاصم. بعضها مقطع من السورة وليس السورة كاملة.';

  @override
  String get shabibName => 'محمد أحمد شبيب';

  @override
  String get shabibNoMatch => 'لا توجد تلاوات لهذه السورة.';

  @override
  String shabibNote(String m, String j) {
    return 'لا يوجد للشيخ محمد أحمد شبيب رحمه الله تسجيل كامل للمصحف، فجمعنا هنا ما تيسّر من تلاواته: $m تلاوة مرتلة و$j تلاوة مجودة. استمع مباشرة أو اضغط أيقونة التحميل لتسمع بدون إنترنت.';
  }

  @override
  String get shabibReciter => 'الشيخ محمد أحمد شبيب';

  @override
  String get shabibShortSurahs => 'قصار السور';

  @override
  String shabibSurah(String name) {
    return 'سورة $name';
  }

  @override
  String shabibSurahs(String names) {
    return 'سور $names';
  }

  @override
  String get shabibTagFajr => 'قرآن الفجر';

  @override
  String get shabibTagOct73 => 'فجر ٦ أكتوبر ١٩٧٣';

  @override
  String get shabibTagRadio => 'تسجيل إذاعي';

  @override
  String sharawiAyah(String n) {
    return 'الآية $n';
  }

  @override
  String sharawiAyahs(String from, String to) {
    return 'الآيات $from–$to';
  }

  @override
  String get sharawiChooseSurah => 'اختر السورة';

  @override
  String get sharawiIntro => 'المقدمة';

  @override
  String sharawiLesson(String n) {
    return 'الدرس $n';
  }

  @override
  String sharawiLessons(String n) {
    return '$n درس';
  }

  @override
  String get sharawiLoadError => 'تعذّر تحميل قائمة دروس التفسير.';

  @override
  String sharawiMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String get sharawiNoMatch => 'لا توجد دروس لهذه السورة.';

  @override
  String sharawiNote(String n) {
    return 'خواطر الشيخ محمد متولي الشعراوي في تفسير القرآن الكريم بصوته، $n درسًا مرتبة حسب السور. استمع لأي درس مباشرة، أو اضغط أيقونة التحميل لتسمعه بدون إنترنت.';
  }

  @override
  String get sharawiPartAnbiya => 'قصص الأنبياء';

  @override
  String get sharawiPartSeerah => 'السيرة النبوية';

  @override
  String get sharawiPartTafsir => 'تفسير القرآن';

  @override
  String get sharawiSearch => 'ابحث باسم السورة أو رقمها';

  @override
  String get sharawiSection => 'مكتبة دروس الشيخ الشعراوي';

  @override
  String get sharawiTitle => 'تفسير الشعراوي';

  @override
  String get shortcutAdhkar => 'الأذكار';

  @override
  String get shortcutPrayer => 'مواقيت الصلاة';

  @override
  String get shortcutQuran => 'المصحف';

  @override
  String get shortcutTasbih => 'السبحة';

  @override
  String storiesAyahs(String count) {
    return '$count آية';
  }

  @override
  String get storiesBack => 'كل القصص';

  @override
  String get storiesCatOthers => 'قصص وعِبَر من القرآن';

  @override
  String get storiesCatProphets => 'قصص الأنبياء في القرآن';

  @override
  String get storiesEpisodeError => 'تعذّر تشغيل الحلقة. تأكد من اتصالك بالإنترنت.';

  @override
  String get storiesEpisodePending => 'لم تتم مراجعة هذه الحلقة شرعياً بعد — تظهر لك لأن وضع المراجعة مفعّل';

  @override
  String storiesEpisodes(String count) {
    return '$count حلقة';
  }

  @override
  String get storiesForward => 'تقديم ٣٠ ثانية';

  @override
  String storiesFrom(String surah, String from, String to) {
    return 'سورة $surah، الآيات $from–$to';
  }

  @override
  String get storiesHowTo =>
      'لكل حلقة: اضغط للاستماع، أو أيقونة الفيديو للمشاهدة، أو أيقونة التحميل للسماع بدون إنترنت.';

  @override
  String get storiesIntro =>
      'استمع إلى قصص الأنبياء بصوت هادئ قبل النوم، أو اقرأ آيات كل قصة من المصحف مع التفسير الميسّر.';

  @override
  String get storiesListen => 'استمع إلى آيات القصة';

  @override
  String storiesMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String get storiesNowPlaying => 'تُسمع الآن';

  @override
  String get storiesOnlineOnly => 'الحلقات تُسمع عبر الإنترنت';

  @override
  String get storiesPause => 'إيقاف مؤقت';

  @override
  String get storiesPlay => 'استمع';

  @override
  String get storiesReadVerses => 'اقرأ آيات القصة';

  @override
  String get storiesReciter => 'القارئ';

  @override
  String storiesReviewedBy(String name) {
    return 'راجعها: $name';
  }

  @override
  String get storiesReviewerMode => 'وضع المراجعة (عرض الحلقات غير المراجَعة)';

  @override
  String get storiesRewind => 'رجوع ٣٠ ثانية';

  @override
  String storiesSeriesHidden(String title, String narrator) {
    return 'حلقات «$title» للشيخ $narrator تظهر هنا بعد مراجعتها شرعياً.';
  }

  @override
  String storiesSeriesSource(String source, String licence) {
    return 'المصدر: $source. $licence';
  }

  @override
  String get storiesSleep => 'مؤقت النوم';

  @override
  String storiesSleepLeft(String time) {
    return 'يتوقف الصوت بعد $time دقيقة';
  }

  @override
  String storiesSleepMin(String n) {
    return 'بعد $n دقيقة';
  }

  @override
  String get storiesSleepOff => 'بدون';

  @override
  String get storiesSource => 'المصدر: نص مصحف المدينة، والتفسير الميسّر (مجمع الملك فهد لطباعة المصحف الشريف).';

  @override
  String get storiesStop => 'إيقاف';

  @override
  String get storiesSub => 'قصص الأنبياء صوتياً وآياتها';

  @override
  String get storiesTafsirHint => 'اضغط على أي آية لعرض تفسيرها الميسّر.';

  @override
  String get storiesTitle => 'قصص قرآنية مسموعة';

  @override
  String get storiesVersesIntro =>
      'كل قصة هنا هي آياتها من القرآن الكريم (مصحف المدينة)، تُتلى بصوت القارئ الذي تختاره، مع التفسير الميسّر لكل آية.';

  @override
  String get storiesVersesTitle => 'آيات القصص من المصحف';

  @override
  String get storiesVideoBy => 'الشيخ نبيل العوضي';

  @override
  String get storiesWatchVideo => 'مشاهدة فيديو';

  @override
  String get studyBalagha => 'البلاغة';

  @override
  String get studyFawaid => 'الفوائد';

  @override
  String get studyGharib => 'غريب القرآن';

  @override
  String get studyGharibBook => 'من كتاب «السراج في بيان غريب القرآن»';

  @override
  String get studyIrab => 'الإعراب';

  @override
  String get studyIrabBook => 'من كتاب «الجدول في إعراب القرآن وصرفه وبيانه» لمحمود صافي';

  @override
  String get studyNoGharib => 'لم يذكر الكتاب كلمات غريبة في هذه الآية.';

  @override
  String studyNoPart(String part) {
    return 'لم يذكر الكتاب $part في هذه الآية.';
  }

  @override
  String get studyNotes => 'حواشي المحقق';

  @override
  String studyRange(String from, String to, String surah) {
    return 'الكتاب يشرح الآيات $from–$to من سورة $surah معًا.';
  }

  @override
  String get studyRetry => 'أعد المحاولة';

  @override
  String get studySarf => 'الصرف';

  @override
  String get studyTafsir => 'التفسير';

  @override
  String get surahInfoAbout => 'نبذة عن السورة';

  @override
  String get surahInfoAsbab => 'أسباب النزول';

  @override
  String get surahInfoAyahs => 'عدد الآيات';

  @override
  String get surahInfoMissing => 'المعلومات غير متاحة الآن.';

  @override
  String get surahInfoNoAsbab => 'لم يُذكر للسورة سبب نزول خاص في المصدر.';

  @override
  String get surahInfoOrder => 'ترتيب النزول';

  @override
  String get surahInfoPlace => 'مكان النزول';

  @override
  String get surahInfoShort => 'عن السورة';

  @override
  String get surahInfoTitle => 'عن السورة وأسباب نزولها';

  @override
  String get surahInfoWahidi => 'من كتاب «أسباب نزول القرآن» للواحدي';

  @override
  String get tafsirArabicOnly => 'هذا التفسير متاح بالعربية فقط.';

  @override
  String get tafsirError => 'تعذّر تحميل التفسير.';

  @override
  String get tafsirLoading => 'جارٍ تحميل التفسير…';

  @override
  String get tafsirNext => 'الآية التالية';

  @override
  String get tafsirPrev => 'الآية السابقة';

  @override
  String get tafsirSource => 'مجمع الملك فهد لطباعة المصحف الشريف';

  @override
  String get tafsirTitle => 'التفسير الميسر';

  @override
  String get tafsirLibAyah => 'الآية';

  @override
  String get tafsirLibBooks => 'كتب التفسير';

  @override
  String get tafsirLibCompare => 'مقارنة التفاسير';

  @override
  String get tafsirLibCompareSub => 'كل التفاسير للآية نفسها تحت بعضها';

  @override
  String get tafsirLibDownload => 'تنزيل للقراءة بدون نت';

  @override
  String tafsirLibDownloading(String done) {
    return 'جارٍ التنزيل… $done من ١١٤ سورة';
  }

  @override
  String get tafsirLibDownloadsNote =>
      'كل كتاب يتنزّل مرة واحدة، وبعدها يفتح بدون إنترنت. وبدون تنزيل، تتنزّل كل سورة لما تفتحها.';

  @override
  String get tafsirLibDownloadsTitle => 'التنزيل للقراءة بدون نت';

  @override
  String get tafsirLibFailed => 'تعذّر التنزيل، حاول مرة أخرى.';

  @override
  String get tafsirLibInApp => 'موجود في التطبيق';

  @override
  String get tafsirLibIrabName => 'الجدول في إعراب القرآن وصرفه وبيانه';

  @override
  String get tafsirLibIrabSub => 'الإعراب والصرف والبلاغة والفوائد لكل آية';

  @override
  String get tafsirLibLenLong => 'مطوّل';

  @override
  String get tafsirLibLenMedium => 'متوسط';

  @override
  String get tafsirLibLenShort => 'مختصر';

  @override
  String get tafsirLibLess => 'اختصر';

  @override
  String get tafsirLibMore => 'اقرأ الكل';

  @override
  String get tafsirLibReadBook => 'افتح في الكتاب';

  @override
  String get tafsirLibRemove => 'حذف من الجهاز';

  @override
  String tafsirLibResults(String n) {
    return 'عدد النتائج: $n';
  }

  @override
  String get tafsirLibSaved => 'منزّل على جهازك';

  @override
  String get tafsirLibSearch => 'البحث في التفسير';

  @override
  String get tafsirLibSearchHint => 'اكتب كلمة أو جملة';

  @override
  String get tafsirLibSearchNeedsDownload => 'البحث في هذا الكتاب يحتاج تنزيله على جهازك أولًا.';

  @override
  String get tafsirLibSearchSub => 'ابحث عن كلمة داخل أي كتاب تفسير';

  @override
  String get tafsirLibSurah => 'السورة';

  @override
  String get tafsirLibTitle => 'كتب التفسير بشرح مبسّط';

  @override
  String get tagline => 'القرآن والصلاة والذكر — مجاني بلا إعلانات';

  @override
  String get tasbihAdd => 'إضافة';

  @override
  String get tasbihCancel => 'إلغاء';

  @override
  String get tasbihChangeDhikr => 'تغيير التسبيحة';

  @override
  String get tasbihChangeLook => 'شكل الخرز';

  @override
  String get tasbihClear => 'مسح';

  @override
  String get tasbihClearConfirm => 'مسح سجل التسبيح كله؟';

  @override
  String get tasbihClearHistory => 'مسح السجل';

  @override
  String get tasbihColor => 'اللون';

  @override
  String get tasbihCount => 'عدد التسبيحات';

  @override
  String tasbihCounter(String count, String target) {
    return 'العدد $count من $target';
  }

  @override
  String get tasbihHistory => 'السجل';

  @override
  String get tasbihHistoryEmpty => 'لا يوجد تسبيح مسجل بعد.';

  @override
  String get tasbihHistoryOpen => 'سجل التسبيحات';

  @override
  String get tasbihMine => 'أذكاري';

  @override
  String get tasbihMode => 'شكل العداد';

  @override
  String get tasbihModeBeads => 'خرز السبحة';

  @override
  String get tasbihModeButton => 'زر كبير';

  @override
  String get tasbihNewDhikr => 'اكتب ذكرًا تريد عدّه';

  @override
  String tasbihOfTarget(String n) {
    return 'من $n';
  }

  @override
  String get tasbihPhrase => 'الذكر';

  @override
  String get tasbihPickDhikr => 'اختر التسبيحة';

  @override
  String tasbihRemove(String name) {
    return 'حذف «$name»';
  }

  @override
  String get tasbihReset => 'تصفير';

  @override
  String tasbihRounds(String n) {
    return 'الدورات: $n';
  }

  @override
  String get tasbihSound => 'صوت مع كل تسبيحة';

  @override
  String get tasbihStyle => 'شكل الخرز';

  @override
  String get tasbihStyleCrystal => 'كريستال';

  @override
  String get tasbihStyleGlossy => 'لامع';

  @override
  String get tasbihStyleMarble => 'رخام';

  @override
  String get tasbihStylePearl => 'لؤلؤ';

  @override
  String get tasbihStyleWood => 'خشب';

  @override
  String get tasbihTap => 'اضغط للتسبيح';

  @override
  String get tasbihTarget => 'العدد المستهدف';

  @override
  String tasbihTimes(String n) {
    return '$n مرة';
  }

  @override
  String get tasbihTitle => 'المسبحة';

  @override
  String tasbihToday(String n) {
    return 'اليوم لهذا الذكر: $n';
  }

  @override
  String tasbihTotal(String n) {
    return 'الإجمالي: $n';
  }

  @override
  String get tasbihUndo => 'تراجع';

  @override
  String get tasbihVibrate => 'اهتزاز';

  @override
  String get tasbihVirtueSource => 'حصن المسلم';

  @override
  String get tourAdhkarBody => 'أذكار الصباح والمساء وحصن المسلم مسموعة، والمسبحة، وكتب الحديث، وأسماء الله الحسنى.';

  @override
  String get tourAdhkarTitle => 'الأذكار والحديث';

  @override
  String get tourBack => 'السابق';

  @override
  String get tourListenBody =>
      'إذاعات القرآن الكريم، وتفسير الشعراوي الصوتي، وقصص القرآن، ودروس ومقاطع من قنوات موثوقة.';

  @override
  String get tourListenTitle => 'استمع وتعلّم';

  @override
  String get tourNext => 'التالي';

  @override
  String tourPage(String n, String total) {
    return 'الصفحة $n من $total';
  }

  @override
  String get tourPrayerBody =>
      'مواقيت الصلاة حسب موقعك، وتنبيه بالأذان بصوت المؤذن الذي تختاره، واتجاه القبلة والمساجد القريبة.';

  @override
  String get tourPrayerTitle => 'مواقيت الصلاة والأذان';

  @override
  String get tourPrivacyBody =>
      'لا نجمع ولا نحتفظ بأي بيانات خاصة بك، ولا يحتاج التطبيق إلى تسجيل دخول. نطلب الموقع فقط ليأتي الأذان في وقته الصحيح وليكون اتجاه القبلة دقيقًا، ويُحسب ذلك على هاتفك ولا نحتفظ بموقعك عندنا.';

  @override
  String get tourPrivacyTitle => 'بياناتك ملكك';

  @override
  String get tourQuranBody =>
      'مصحف مجمع الملك فهد بصفحاته كاملة، والاستماع بأصوات عدد من القرّاء، والتفسير الميسر، وخطة لختم القرآن.';

  @override
  String get tourQuranTitle => 'المصحف الشريف';

  @override
  String get tourSkip => 'تخطي';

  @override
  String get tourWelcomeBody =>
      'تطبيق مجاني لوجه الله تعالى، بلا إعلانات ولا اشتراكات: القرآن الكريم والصلاة والأذكار في مكان واحد.';

  @override
  String get tourWelcomeTitle => 'أهلًا بك في «رتّل وصلِّ»';

  @override
  String travelNoticeBody(String km, String city) {
    return 'تبعد نحو $km كم عن $city. اضغط لتقرأ رخص المسافر في القصر والجمع: الحديث وشرحه من فتاوى ابن باز.';
  }

  @override
  String get travelNoticeChannel => 'تنبيه المسافر';

  @override
  String get travelNoticeTitle => 'أنت الآن مسافر';

  @override
  String get travelAskAirport => 'المطار';

  @override
  String travelAskBody(String place) {
    return 'يبدو أنك في $place. هل أنت مسافر؟ اضغط «نعم» ليشتغل دعاء السفر.';
  }

  @override
  String get travelAskDuaTitle => 'دعاء السفر';

  @override
  String get travelAskNo => 'لا';

  @override
  String get travelAskPort => 'الميناء';

  @override
  String get travelAskPrecise => 'لكي يعرف التطبيق أنك في موقف أو ميناء، اسمح بالموقع «الدقيق».';

  @override
  String get travelAskStation => 'موقف سفر';

  @override
  String get travelAskYes => 'نعم';

  @override
  String get travelCarAirport => '«هل أنت مسافر؟» في المطار والموقف والميناء';

  @override
  String get travelCarAirportHint =>
      'لما تكون في مطار أو موقف سفر (أتوبيسات أو ميكروباصات بين المحافظات) أو ميناء، يظهر لك تنبيه «هل أنت مسافر؟». لو ضغطت «نعم» يشتغل دعاء السفر ويظهر نصه، ولو «لا» لا يحدث شيء. مرة واحدة لكل مكان في اليوم.';

  @override
  String get travelCarAlways => 'لكي يصل التنبيه والتطبيق مغلق، اسمح بالموقع «طوال الوقت».';

  @override
  String get travelCarBt => 'بلوتوث العربية';

  @override
  String get travelCarBtDenied => 'اسمح بإذن «الأجهزة القريبة» ليظهر بلوتوث العربية.';

  @override
  String get travelCarBtDone => 'تم';

  @override
  String get travelCarBtEmpty => 'لا توجد أجهزة بلوتوث مقترنة.';

  @override
  String get travelCarBtHint =>
      'اختر بلوتوث العربية حتى لا تشغّله السماعات. ويشتغل أيضًا مع Android Auto عند فتح التطبيق على شاشة العربية.';

  @override
  String get travelCarBtNone => 'لم تختر بعد';

  @override
  String get travelCarBtPick => 'اختر من الأجهزة المقترنة';

  @override
  String get travelCarCarDua => 'دعاء الركوب عند ركوب العربية';

  @override
  String get travelCarCarDuaHint =>
      'يشتغل تلقائيًّا أول ما الموبايل يتوصل بالعربية، مرة واحدة لكل ركوب (لا يتكرر لو فصل ورجع خلال ٣٠ دقيقة).';

  @override
  String get travelCarCarHeader => 'في العربية';

  @override
  String get travelCarClip => 'ماذا يُشغَّل';

  @override
  String get travelCarDenied => 'لم يُسمح بالموقع، فلا يمكن التنبيه.';

  @override
  String get travelCarHome => 'مدينتي الأساسية';

  @override
  String get travelCarHomeHere => 'اجعل موقعي الحالي هو مدينتي';

  @override
  String get travelCarHomeHereFail => 'تعذّر معرفة موقعك الآن.';

  @override
  String get travelCarHomeHint => 'المسافة تُحسب منها';

  @override
  String travelCarHomeSet(String city) {
    return 'صارت مدينتك الأساسية: $city';
  }

  @override
  String get travelCarIosAuto => 'إعداد التشغيل التلقائي';

  @override
  String get travelCarIosAutoHint =>
      'آيفون لا يسمح لأي تطبيق بمعرفة اتصال العربية وهو مغلق. الدعاء يشتغل تلقائيًّا عند فتح التطبيق على CarPlay، وللتشغيل الكامل أضف أمرًا في تطبيق «الاختصارات» مرة واحدة:';

  @override
  String get travelCarIosSteps =>
      '١. افتح «الاختصارات» ← «التشغيل التلقائي» ← «+»\n٢. اختر «CarPlay» ← «يتصل» (أو «Bluetooth» واختر العربية)\n٣. اختر «تشغيل فورًا»، ثم أضف إجراء «دعاء الركوب» من «رتّل وصلِّ»';

  @override
  String travelCarNow(String km, String city) {
    return 'أنت الآن على بُعد نحو $km كم من $city';
  }

  @override
  String get travelCarOpenSettings => 'فتح الإعدادات';

  @override
  String get travelCarOpenShortcuts => 'افتح الاختصارات';

  @override
  String get travelCarPrivacy => 'الموقع يُحسب على الموبايل فقط ولا يُرسل لأي مكان. الإعدادان مقفولان حتى تفعّلهما.';

  @override
  String get travelCarSub => 'دعاء الركوب تلقائيًّا في العربية، وتنبيه رخص المسافر';

  @override
  String get travelCarThenAdhkar => 'بعده أذكار الوقت في وضع القيادة';

  @override
  String get travelCarThenAdhkarHint => 'الصباح من الفجر للعصر، والمساء بعد العصر';

  @override
  String get travelCarTitle => 'السفر والعربية';

  @override
  String get travelCarTravelAlert => 'تنبيه رخص المسافر';

  @override
  String travelCarTravelAlertHint(String km) {
    return 'إشعار مرة واحدة في كل سفرة لما تبعد عن مدينتك نحو $km كم (فتوى الشيخ ابن باز).';
  }

  @override
  String get travelCarTravelHeader => 'في السفر';

  @override
  String get travelDuasSettingsSub =>
      'دعاء الركوب في العربية، ودعاء السفر في المطار والموقف والميناء، وتنبيه رخص المسافر';

  @override
  String get travelerDuas => 'أدعية السفر';

  @override
  String get travelerEntry => 'رخص المسافر وأدعية السفر';

  @override
  String get travelerEntrySub => 'الحديث وشرحه، ودعاء الركوب والسفر والرجوع';

  @override
  String get travelerExplain => 'شرح مبسّط — الشيخ ابن باز';

  @override
  String get travelerHadith => 'نص الحديث';

  @override
  String get travelerHero => 'أنت مسافر الآن';

  @override
  String travelerHeroAway(String km, String city) {
    return 'تبعد نحو $km كم عن مدينتك ($city)';
  }

  @override
  String get travelerHeroIntro => 'الحديث وشرحه من فتاوى الشيخ ابن باز، ثم موضوعات رخص السفر وأدعيته.';

  @override
  String get travelerTitle => 'رخص المسافر';

  @override
  String get travelerTopics => 'رخص السفر';

  @override
  String get videosClearHistory => 'مسح السجل';

  @override
  String get videosHistory => 'عمليات البحث السابقة';

  @override
  String get videosLiveMadinahShort => 'المدينة';

  @override
  String get videosLiveMakkahShort => 'مكة';

  @override
  String get videosNoResults => 'لا توجد فيديوهات إسلامية مطابقة. جرّب كلمات أخرى.';

  @override
  String videosRemoveHistory(String q) {
    return 'حذف «$q» من السجل';
  }

  @override
  String get videosSearch => 'بحث';

  @override
  String get videosSearchFailed => 'تعذّر البحث الآن. تحقّق من الاتصال بالإنترنت ثم أعد المحاولة.';

  @override
  String get videosSearchHint => 'ابحث عن قارئ أو سورة';

  @override
  String get videosSearchNote =>
      'نتائج البحث فيديوهات إسلامية فقط (تلاوات ودروس ومواعظ)، والقنوات الموثوقة أولًا. اضغط على الفيديو لتشغيله، أو اضغط مطولًا لفتحه في يوتيوب.';

  @override
  String get widgetAllTimes => 'المواقيت كاملة';

  @override
  String get widgetAyah => 'آية';

  @override
  String get widgetAyahBookmarks => 'آية الويدجت من علاماتي';

  @override
  String get widgetAyahBookmarksHint => 'بدل الآيات المختارة، تتغير كل ساعة بين الآيات اللي عليها علامة في المصحف.';

  @override
  String get widgetDhikr => 'ذِكر';

  @override
  String get widgetHijri => 'التاريخ الهجري';

  @override
  String get widgetMushaf => 'المصحف والختمة';

  @override
  String get widgetSeasons => 'رمضان والعيد';

  @override
  String get widgetTimeDhikr => 'ذِكر الوقت';

  @override
  String get widgetsMoreBody => 'ضيفها من قائمة الويدجت في الشاشة الرئيسية، أو من الأزرار دي.';

  @override
  String get widgetsMoreTitle => 'ويدجت أخرى';

  @override
  String worshipFasted(String n) {
    return 'أيام صيام: $n';
  }

  @override
  String get worshipFasting => 'صائم';

  @override
  String worshipFullDays(String n) {
    return 'أيام كاملة: $n';
  }

  @override
  String get worshipMonth => 'الشهر';

  @override
  String get worshipNote => 'ملاحظة';

  @override
  String worshipPrayedOf(String n, String total) {
    return '$n من $total صلاة';
  }

  @override
  String get worshipPrayers => 'الصلوات';

  @override
  String get worshipPrivate => 'البيانات محفوظة على جهازك فقط.';

  @override
  String worshipStreak(String n) {
    return 'أيام متتالية بالصلوات الخمس: $n';
  }

  @override
  String get worshipTitle => 'متابعة العبادات';

  @override
  String get worshipToday => 'اليوم';

  @override
  String get worshipWeek => 'آخر ٧ أيام';

  @override
  String get ytOfficialNote => 'يُشغَّل من القناة الرسمية على يوتيوب، ويحتاج إلى اتصال بالإنترنت.';

  @override
  String get zakatAdornment => 'ذهب الزينة';

  @override
  String get zakatAnimalCount => 'عدد الرؤوس';

  @override
  String get zakatBasis => 'احسب النصاب على';

  @override
  String get zakatBasisGold => 'الذهب (85 جرام)';

  @override
  String get zakatBasisSilver => 'الفضة (595 جرام)';

  @override
  String get zakatBelowNisab => 'لم يبلغ النصاب، فلا زكاة عليه';

  @override
  String get zakatCamels => 'إبل';

  @override
  String get zakatCattle => 'بقر';

  @override
  String get zakatCropsKg => 'وزن المحصول بعد الحصاد';

  @override
  String get zakatCropsNote => 'تُخرج يوم الحصاد.';

  @override
  String get zakatCropsRule => 'نصاب الزروع والثمار نحو 612 كيلو، وتُخرج عند الحصاد بلا انتظار عام.';

  @override
  String zakatDue(String zakat) {
    return 'الزكاة الواجبة: $zakat';
  }

  @override
  String zakatDueAnimals(String v) {
    return 'الزكاة الواجبة: $v';
  }

  @override
  String zakatDueCrops(String kg) {
    return 'الزكاة الواجبة: $kg كيلو من المحصول';
  }

  @override
  String zakatDueDetail(String net, String nisab) {
    return 'ربع العشر (٢٫٥٪) من $net، والنصاب $nisab.';
  }

  @override
  String get zakatDueEmpty => '—';

  @override
  String zakatDueGold(String g, String k) {
    return 'الزكاة الواجبة: $g جرام ذهب عيار $k';
  }

  @override
  String zakatDueMoney(String v) {
    return 'الزكاة الواجبة: $v جنيه';
  }

  @override
  String get zakatDueNone => 'لا زكاة';

  @override
  String zakatDueShortGrams(String g) {
    return '$g جرام';
  }

  @override
  String zakatDueShortKg(String kg) {
    return '$kg كيلو';
  }

  @override
  String zakatDueShortMoney(String v) {
    return '$v جنيه';
  }

  @override
  String zakatDueSilver(String g) {
    return 'الزكاة الواجبة: $g جرام فضة';
  }

  @override
  String zakatFatwa(String n) {
    return 'الفتوى رقم $n على موقع دار الإفتاء';
  }

  @override
  String get zakatFieldCash => 'النقود والأرصدة في البنك';

  @override
  String get zakatFieldCertificateReturns => 'عائد الشهادات الذي تضمه لرأس المال آخر العام';

  @override
  String get zakatFieldCertificates => 'الشهادات والودائع البنكية (أصل المبلغ)';

  @override
  String get zakatFieldDebts => 'ديون حالّة عليك (تُطرح)';

  @override
  String get zakatFieldGold18 => 'ذهب للادخار أو الاستثمار عيار ١٨ (جرام)';

  @override
  String get zakatFieldGold21 => 'ذهب للادخار أو الاستثمار عيار ٢١ (جرام)';

  @override
  String get zakatFieldGold24 => 'ذهب للادخار أو الاستثمار عيار ٢٤ (جرام)';

  @override
  String get zakatFieldShares => 'الأسهم المدخرة (قيمتها اليوم مع أرباحها)';

  @override
  String get zakatFieldTrade => 'بضاعة التجارة (بسعر السوق)';

  @override
  String get zakatGoldGrams => 'وزن الذهب المدّخر';

  @override
  String get zakatGoldPrice => 'سعر جرام الذهب عيار 24 بالجنيه (اختياري)';

  @override
  String get zakatGoldRule => 'نصاب الذهب 85 جرامًا من الذهب الخالص (عيار 24).';

  @override
  String get zakatGram => 'جرام';

  @override
  String get zakatGroupDebts => 'الديون عليك';

  @override
  String get zakatGroupGold => 'الذهب (بالجرام)';

  @override
  String get zakatGroupMoney => 'النقود والمدخرات';

  @override
  String get zakatIrrigated => 'تُروى بالآلات 5٪';

  @override
  String get zakatKarat => 'العيار';

  @override
  String get zakatKg => 'كيلو';

  @override
  String get zakatLivestockNote => 'للأنعام السائمة بعد مرور عام.';

  @override
  String get zakatLivestockRule =>
      'الأنعام السائمة (التي ترعى أكثر العام) إذا مرّ عليها عام. الإبل والغنم: كتاب الصدقة في صحيح البخاري (1454)، والبقر: حديث معاذ في سنن الترمذي (623).';

  @override
  String get zakatMoney => 'المال المدّخر (نقدًا وفي البنك)';

  @override
  String get zakatMoneyRule => 'النقود تُقاس على نصاب الذهب أو نصاب الفضة، واختار أي الطريقتين.';

  @override
  String get zakatNeedGoldPrice => 'اكتب سعر جرام الذهب عيار 24 عشان نحسب النصاب';

  @override
  String get zakatNeedPrice => 'اكتب سعر جرام الذهب عيار ٢١ ليُحسب النصاب.';

  @override
  String get zakatNeedSilverPrice => 'اكتب سعر جرام الفضة عشان نحسب النصاب';

  @override
  String zakatNisabIs(String v) {
    return 'النصاب الآن: $v جنيه';
  }

  @override
  String zakatNisabRule(String grams, String karat) {
    return 'النصاب قيمة $grams جرامًا من الذهب عيار $karat، فاكتب سعر الجرام من السوق يوم الحساب.';
  }

  @override
  String get zakatPrice => 'سعر جرام الذهب عيار ٢١ اليوم (بعملتك)';

  @override
  String get zakatPriceTitle => 'سعر الذهب اليوم';

  @override
  String get zakatRain => 'تُروى بلا تكلفة (مطر/نهر) 10٪';

  @override
  String get zakatResult => 'النتيجة';

  @override
  String get zakatReview =>
      'قيد المراجعة الشرعية: الحاسبة تتبع فتاوى دار الإفتاء المصرية المنشورة (روابطها بالأسفل)، ولم تراجعها جهة شرعية بعد. إن كانت حالتك غير واضحة فاسأل دار الإفتاء.';

  @override
  String get zakatSheep => 'غنم';

  @override
  String get zakatSilverGrams => 'وزن الفضة المدّخرة';

  @override
  String get zakatSilverPrice => 'سعر جرام الفضة الخالصة بالجنيه (اختياري)';

  @override
  String get zakatSilverRule => 'نصاب الفضة 595 جرامًا من الفضة الخالصة.';

  @override
  String zakatSources(String ref) {
    return 'المصادر: فتاوى $ref';
  }

  @override
  String get zakatTabCrops => 'زكاة المحاصيل';

  @override
  String get zakatTabGold => 'زكاة الذهب';

  @override
  String get zakatTabLivestock => 'زكاة الأنعام';

  @override
  String get zakatTabMoney => 'زكاة المال';

  @override
  String get zakatTabSilver => 'زكاة الفضة';

  @override
  String get zakatTileSub => 'زكاة المال على فتاوى دار الإفتاء المصرية';

  @override
  String get zakatTitle => 'احسب زكاتك';

  @override
  String zakatTotalAlso(String v) {
    return 'وأيضًا: $v';
  }

  @override
  String get zakatTotalEmpty => 'اكتب ما عندك في الأقسام فوق ليظهر الإجمالي هنا.';

  @override
  String get zakatTotalNone => 'لا زكاة عليك فيما كتبته';

  @override
  String get zakatTotalTitle => 'إجمالي الزكاة المطلوبة';

  @override
  String get zakatUnitBintLabun => 'بنت لبون';

  @override
  String get zakatUnitBintMakhad => 'بنت مخاض';

  @override
  String get zakatUnitHiqqa => 'حِقّة';

  @override
  String get zakatUnitJadhaa => 'جَذَعة';

  @override
  String get zakatUnitMusinna => 'مُسِنّة';

  @override
  String get zakatUnitSheep => 'شاة';

  @override
  String get zakatUnitTabi => 'تبيع';

  @override
  String get zakatWealth => 'مالك (بعملتك، والذهب بالجرام)';

  @override
  String zakatYearNotPassed(String net, String nisab) {
    return 'مالك ($net) بلغ النصاب ($nisab)، وتجب زكاته حين يمرّ عليه عام هجري كامل.';
  }

  @override
  String get zakatYearNote => 'تجب الزكاة إذا مرّ على المال عام هجري كامل وهو بالغ النصاب، ومقدارها ربع العشر (2.5٪).';

  @override
  String get zakatYearPassed => 'مرّ عام هجري كامل منذ بلغ مالي النصاب';
}
