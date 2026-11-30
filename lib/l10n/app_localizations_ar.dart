// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'الخدمة الميدانية';

  @override
  String get ok => 'حسنًا';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get close => 'إغلاق';

  @override
  String get done => 'تم';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get discard => 'تجاهل';

  @override
  String get delete => 'حذف';

  @override
  String get add => 'إضافة';

  @override
  String get edit => 'تعديل';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get back => 'رجوع';

  @override
  String get next => 'التالي';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get confirm => 'تأكيد';

  @override
  String get search => 'بحث';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get none => 'لا شيء';

  @override
  String get optional => 'اختياري';

  @override
  String get required => 'مطلوب';

  @override
  String get settings => 'الإعدادات';

  @override
  String get somethingWentWrong => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get trackingNotificationTitle => 'الخدمة الميدانية تشارك موقعك';

  @override
  String get trackingNotificationText =>
      'تتم مشاركة موقعك مع المنسّق أثناء عملك.';

  @override
  String get channelJobs => 'المهام';

  @override
  String get channelArrival => 'الوصول';

  @override
  String get arrivalNotificationTitle => 'لقد وصلت';

  @override
  String arrivalNotificationBody(String job) {
    return 'أنت الآن عند $job. اضغط لتسجيل الوصول.';
  }

  @override
  String get arrivalDialogTitle => 'لقد وصلت';

  @override
  String arrivalDialogBody(String job) {
    return 'أنت في موقع $job. ماذا تريد أن تفعل؟';
  }

  @override
  String get markArrived => 'تسجيل الوصول';

  @override
  String get startWork => 'بدء العمل';

  @override
  String get later => 'لاحقًا';

  @override
  String get sessionExpiredNotice =>
      'انتهت جلستك. سجّل الدخول مرة أخرى؛ تغييراتك المعلّقة محفوظة.';

  @override
  String get stateDraft => 'جديد';

  @override
  String get stateAssigned => 'مُسنَد';

  @override
  String get stateEnRoute => 'في الطريق';

  @override
  String get stateArrived => 'وصلت';

  @override
  String get stateInProgress => 'قيد التنفيذ';

  @override
  String get stateOnHold => 'متوقفة مؤقتًا';

  @override
  String get stateCompleted => 'مكتملة';

  @override
  String get stateCancelled => 'ملغاة';

  @override
  String get priorityHigh => 'مرتفعة';

  @override
  String get priorityUrgent => 'عاجلة';

  @override
  String get myJobs => 'مهامي';

  @override
  String get tabToday => 'اليوم';

  @override
  String get tabUpcoming => 'القادمة';

  @override
  String get tabOffers => 'العروض';

  @override
  String get tabHistory => 'السجل';

  @override
  String get searchJobs => 'ابحث في المهام والعملاء والعناوين';

  @override
  String get newJob => 'مهمة جديدة';

  @override
  String get newJobPlaceholder => 'مهمة جديدة (لم تُزامَن بعد)';

  @override
  String get notSyncedYet => 'لم تُزامَن بعد';

  @override
  String get noLongerAssigned => 'لم تعد مسندة إليك';

  @override
  String get noLongerAssignedMessage =>
      'سحب المنسّق هذه المهمة منك. تبقى تغييراتك المعلّقة إلى أن تتجاهلها أو تُرسلها.';

  @override
  String get emptyTodayTitle => 'لا مهام مخطّطة اليوم';

  @override
  String get emptyTodayMessage =>
      'اسحب للأسفل للتحديث. تظهر هنا المهام الجديدة من المنسّق.';

  @override
  String get emptyUpcomingTitle => 'لا مهام قادمة';

  @override
  String get emptyUpcomingMessage => 'ستُعرض هنا المهام المجدولة لأيام لاحقة.';

  @override
  String get emptyOffersTitle => 'لا عروض متاحة';

  @override
  String get emptyOffersMessage =>
      'تظهر هنا المهام التي يمكنك قبولها من المجموعة أو القريبة منك.';

  @override
  String get emptyHistoryTitle => 'لا مهام مكتملة بعد';

  @override
  String get emptyHistoryMessage =>
      'تبقى هنا المهام المكتملة في الأيام الأخيرة للرجوع إليها.';

  @override
  String get offerNearby => 'قريبة منك';

  @override
  String get offerPool => 'متاحة للفريق';

  @override
  String offerEndsAt(String time) {
    return 'العرض حتى $time';
  }

  @override
  String get acceptJob => 'قبول المهمة';

  @override
  String get waitingForServer => 'بانتظار الخادم…';

  @override
  String get offlineRefreshHint =>
      'أنت غير متصل. التغييرات محفوظة وسيتم إرسالها عند عودة الاتصال.';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غدًا';

  @override
  String get yesterday => 'أمس';

  @override
  String distanceMeters(String value) {
    return '$value متر';
  }

  @override
  String distanceKilometers(String value) {
    return '$value كم';
  }

  @override
  String durationMinutes(int count) {
    return '$count د';
  }

  @override
  String durationHours(int count) {
    return '$count س';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get justNow => 'الآن';

  @override
  String minutesAgo(int count) {
    return 'منذ $count د';
  }

  @override
  String hoursAgo(int count) {
    return 'منذ $count س';
  }

  @override
  String daysAgo(int count) {
    return 'منذ $count ي';
  }

  @override
  String get online => 'متصل';

  @override
  String get offline => 'غير متصل';

  @override
  String offlinePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر معلّق',
      many: '$count عنصرًا معلّقًا',
      few: '$count عناصر معلّقة',
      two: 'عنصران معلّقان',
      one: 'عنصر معلّق',
      zero: 'لا شيء معلّق',
    );
    return 'غير متصل · $_temp0';
  }

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر للإرسال',
      many: '$count عنصرًا للإرسال',
      few: '$count عناصر للإرسال',
      two: 'عنصران للإرسال',
      one: 'عنصر للإرسال',
      zero: 'لا شيء للإرسال',
    );
    return '$_temp0';
  }

  @override
  String get syncing => 'جارٍ المزامنة…';

  @override
  String get syncFailed => 'فشلت المزامنة';

  @override
  String get syncDone => 'تمت المزامنة';

  @override
  String syncIssuesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مشكلة مزامنة',
      many: '$count مشكلة مزامنة',
      few: '$count مشاكل مزامنة',
      two: 'مشكلتا مزامنة',
      one: 'مشكلة مزامنة واحدة',
      zero: 'لا مشاكل مزامنة',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusTitle => 'المزامنة';

  @override
  String get connection => 'الاتصال';

  @override
  String get waitingToSend => 'بانتظار الإرسال';

  @override
  String get lastSync => 'آخر مزامنة';

  @override
  String get never => 'أبدًا';

  @override
  String get lastError => 'آخر خطأ';

  @override
  String get syncNow => 'زامِن الآن';

  @override
  String get timerRunning => 'وقت العمل · قيد التشغيل';

  @override
  String get timerPaused => 'متوقف مؤقتًا';

  @override
  String get timerWorked => 'المُنجَز';

  @override
  String get timerPlanned => 'المخطّط';

  @override
  String get timerPausedFor => 'مدة التوقف';

  @override
  String get timerKeepsRunning => 'يستمر العدّاد في العمل';

  @override
  String get runningEstimate => 'التقدير الحالي';

  @override
  String get customer => 'العميل';

  @override
  String contactPerson(String name) {
    return 'جهة الاتصال: $name';
  }

  @override
  String get call => 'اتصال';

  @override
  String get whatsapp => 'واتساب';

  @override
  String get sms => 'رسالة';

  @override
  String get email => 'البريد';

  @override
  String get cannotOpenLink => 'تعذّر فتح التطبيق لهذا الإجراء.';

  @override
  String get location => 'الموقع';

  @override
  String get navigate => 'ابدأ الملاحة';

  @override
  String get navigateWith => 'الملاحة عبر';

  @override
  String get noCoordinates => 'لا يوجد موقع على الخريطة لهذه المهمة.';

  @override
  String get instructions => 'الوصف والتعليمات';

  @override
  String get checklist => 'قائمة التحقق';

  @override
  String get requiredItem => 'مطلوب';

  @override
  String get notes => 'الملاحظات';

  @override
  String get technicianNotes => 'ملاحظات الفني';

  @override
  String get customerFeedback => 'ملاحظات العميل';

  @override
  String get materials => 'المواد';

  @override
  String get noMaterials => 'لم تُستخدم قطع بعد';

  @override
  String get noMaterialsHint =>
      'امسح الباركود أو ابحث في الكتالوج لإضافة القطع.';

  @override
  String get manage => 'إدارة';

  @override
  String get view => 'عرض';

  @override
  String andMore(int count) {
    return 'و$count أخرى';
  }

  @override
  String get materialsTotal => 'إجمالي القطع';

  @override
  String get photos => 'الصور';

  @override
  String get noPhotos => 'لا صور بعد';

  @override
  String get noPhotosHint => 'التقط صور قبل وبعد العمل كإثبات.';

  @override
  String get signature => 'التوقيع';

  @override
  String get noSignature => 'لم يتم التوقيع بعد';

  @override
  String get signatureRequiredHint => 'توقيع العميل مطلوب لإكمال هذه المهمة.';

  @override
  String get collect => 'اجمع التوقيع';

  @override
  String get redo => 'إعادة';

  @override
  String get history => 'السجل';

  @override
  String plannedTime(String time) {
    return 'المخطّط: $time';
  }

  @override
  String get statusWillSync =>
      'حُفظت الحالة على هذا الهاتف وسيتم إرسالها عند توفر الاتصال.';

  @override
  String get jobNotFound => 'المهمة غير موجودة';

  @override
  String get jobNotFoundMessage => 'ربما أُعيد إسنادها أو حُذفت.';

  @override
  String get backToJobs => 'العودة إلى مهامي';

  @override
  String get invalidTransition => 'لا يمكن تغيير الحالة الآن.';

  @override
  String get completeBlocked => 'أكمل العناصر الناقصة أولًا.';

  @override
  String get pauseReasonMissing => 'اختر السبب (واكتب ملاحظة عند الطلب).';

  @override
  String get actionStartTravel => 'ابدأ التنقل';

  @override
  String get actionArrived => 'لقد وصلت';

  @override
  String get actionStartWork => 'ابدأ العمل';

  @override
  String get actionPause => 'إيقاف مؤقت';

  @override
  String get actionResume => 'استئناف';

  @override
  String get actionComplete => 'إكمال';

  @override
  String get actionRelease => 'إعادة المهمة';

  @override
  String get releaseTitle => 'إعادة هذه المهمة؟';

  @override
  String get releaseMessage => 'ستعود المهمة إلى المنسّق وتختفي من قائمتك.';

  @override
  String get releaseConfirm => 'إعادة';

  @override
  String get pauseTitle => 'إيقاف العمل مؤقتًا';

  @override
  String get pauseSubtitle => 'ما سبب الإيقاف؟';

  @override
  String get pauseWork => 'أوقف العمل';

  @override
  String get noteRequired => 'ملاحظة (مطلوبة)';

  @override
  String get noteOptional => 'ملاحظة (اختيارية)';

  @override
  String get invoiceAndReport => 'الفاتورة والتقرير';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get scan => 'مسح';

  @override
  String get scanPart => 'امسح قطعة';

  @override
  String get searchParts => 'بحث عن قطع';

  @override
  String get searchPartsHint => 'الاسم أو الرمز أو الباركود';

  @override
  String get noPartsFound => 'لم يتم العثور على قطع';

  @override
  String get noPartsFoundHint =>
      'جرّب كلمة أخرى أو امسح الباركود. يُحدَّث الكتالوج عند كل مزامنة.';

  @override
  String partAdded(String name) {
    return 'تمت إضافة: $name';
  }

  @override
  String partAddedQty(String name, String qty) {
    return '$name · الكمية $qty';
  }

  @override
  String unknownBarcode(String code) {
    return 'لا توجد قطعة بالرمز $code.';
  }

  @override
  String unknownBarcodeOffline(String code) {
    return 'قطعة غير معروفة $code. أنت غير متصل ولا يمكن البحث عن الرمز في الخادم. ابحث بالاسم بدلًا من ذلك.';
  }

  @override
  String get enterCodeManually => 'أدخل الرمز يدويًا';

  @override
  String get torch => 'المصباح';

  @override
  String get cameraUnavailable =>
      'الكاميرا غير متاحة. اكتب الرمز أدناه أو ابحث في الكتالوج.';

  @override
  String get billable => 'قابل للفوترة';

  @override
  String get consumed => 'مُستهلَكة';

  @override
  String get quantity => 'الكمية';

  @override
  String get unitPrice => 'سعر الوحدة';

  @override
  String get unit => 'وحدة';

  @override
  String vanStock(String qty) {
    return 'في السيارة: $qty';
  }

  @override
  String vanStockNegative(String qty) {
    return 'سيصبح مخزون السيارة سالبًا (المتوفر: $qty)';
  }

  @override
  String stockBlocked(String qty) {
    return 'لا يكفي المخزون في السيارة (المتوفر: $qty).';
  }

  @override
  String get photoBefore => 'قبل';

  @override
  String get photoAfter => 'بعد';

  @override
  String get photoOther => 'أخرى';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'المعرض';

  @override
  String get addCaption => 'أضف تعليقًا';

  @override
  String get captionOptional => 'تعليق (اختياري)';

  @override
  String get photoSaved => 'حُفظت الصورة وسيتم رفعها في الخلفية.';

  @override
  String get photoFailed => 'تعذّر حفظ الصورة.';

  @override
  String get uploadWaiting => 'بانتظار الرفع';

  @override
  String get uploadSending => 'جارٍ الرفع';

  @override
  String get uploadDone => 'تم الرفع';

  @override
  String get uploadFailed => 'فشل الرفع';

  @override
  String get signHere => 'وقّع هنا';

  @override
  String get signatureInstruction => 'اطلب من العميل التوقيع بإصبعه.';

  @override
  String get signerName => 'اسم الموقّع';

  @override
  String get signerNameRequired => 'أدخل اسم الموقّع.';

  @override
  String get signatureEmpty => 'يرجى التوقيع أولًا.';

  @override
  String get signatureSaved => 'تم حفظ التوقيع.';

  @override
  String get saveSignature => 'حفظ التوقيع';

  @override
  String get clear => 'مسح';

  @override
  String get completeJob => 'إكمال المهمة';

  @override
  String get completeBlockedTitle => 'ما زال ناقصًا قبل الإكمال';

  @override
  String get completeOnlyInProgress =>
      'ابدأ العمل أولًا: لا يمكن إكمال المهمة إلا وهي قيد التنفيذ.';

  @override
  String get readyToComplete => 'تم إنجاز كل المطلوب. يمكنك إكمال المهمة.';

  @override
  String get reqSignature => 'توقيع العميل';

  @override
  String get reqPhotosBefore => 'صور قبل العمل';

  @override
  String get reqPhotosAfter => 'صور بعد العمل';

  @override
  String get reqChecklist => 'عناصر قائمة التحقق المطلوبة';

  @override
  String get summary => 'الملخّص';

  @override
  String photosBeforeAfter(int before, int after) {
    return '$before قبل · $after بعد';
  }

  @override
  String get missing => 'ناقص';

  @override
  String get collected => 'تم';

  @override
  String get estimate => 'التقدير';

  @override
  String get estimateLabor => 'العمل';

  @override
  String get estimateFees => 'الرسوم';

  @override
  String get estimateTotal => 'الإجمالي';

  @override
  String get jobCompleted => 'اكتملت المهمة';

  @override
  String get willBeSentWhenOnline => 'سيتم الإرسال عند توفر الاتصال.';

  @override
  String get invoice => 'الفاتورة';

  @override
  String get noInvoiceYet => 'لا توجد فاتورة بعد.';

  @override
  String get invoiceNotCreatedYet => 'ستُنشأ الفاتورة عند توفر الاتصال.';

  @override
  String get createInvoice => 'إنشاء فاتورة';

  @override
  String get postInvoice => 'ترحيل الفاتورة';

  @override
  String get sendToCustomer => 'إرسال إلى العميل';

  @override
  String get sendToEmail => 'بريد العميل';

  @override
  String get viewPdf => 'عرض PDF';

  @override
  String get share => 'مشاركة';

  @override
  String get serviceReport => 'تقرير الخدمة';

  @override
  String get viewServiceReport => 'عرض تقرير الخدمة';

  @override
  String get invoiceDraft => 'مسودة';

  @override
  String get invoicePosted => 'مُرحَّلة';

  @override
  String get invoicePaid => 'مدفوعة';

  @override
  String get invoiceCancelled => 'ملغاة';

  @override
  String invoiceSentAt(String date) {
    return 'أُرسلت $date';
  }

  @override
  String get invoiceActionCreate => 'إنشاء الفاتورة';

  @override
  String get invoiceActionPost => 'ترحيل الفاتورة';

  @override
  String get invoiceActionSend => 'الإرسال إلى العميل';

  @override
  String invoiceQueuedList(String list) {
    return 'سيتم عند توفر الاتصال: $list';
  }

  @override
  String get invoiceQueued => 'أُضيف الطلب إلى قائمة الإرسال.';

  @override
  String get invoiceQueuedOffline =>
      'أنت غير متصل. سيتم التنفيذ فور عودة الاتصال.';

  @override
  String get pdfNeedsConnection => 'تنزيل ملف PDF يحتاج إلى اتصال بالإنترنت.';

  @override
  String get pdfDownloadFailed => 'تعذّر تنزيل ملف PDF.';

  @override
  String get cannotOpenPdf =>
      'لا يوجد تطبيق لفتح PDF. استخدم المشاركة بدلًا من ذلك.';

  @override
  String get newCustomer => 'عميل جديد';

  @override
  String get existingCustomer => 'موجود';

  @override
  String get searchCustomer => 'ابحث عن عميل';

  @override
  String get customerSearchOffline =>
      'أنت غير متصل: أضف عميلًا جديدًا بدلًا من ذلك.';

  @override
  String get customerRequired => 'اختر عميلًا أو أضف عميلًا جديدًا.';

  @override
  String get customerName => 'اسم العميل';

  @override
  String get phone => 'الهاتف';

  @override
  String get street => 'الشارع';

  @override
  String get city => 'المدينة';

  @override
  String get serviceType => 'نوع الخدمة';

  @override
  String get serviceTypeRequired => 'اختر نوع الخدمة.';

  @override
  String get description => 'الوصف';

  @override
  String get useMyLocation => 'استخدم موقعي';

  @override
  String get locationUnavailable => 'موقعك غير متاح.';

  @override
  String get createJob => 'إنشاء المهمة';

  @override
  String get jobCreatedLocally =>
      'حُفظت المهمة وستُنشأ في الخادم عند توفر الاتصال.';

  @override
  String get invoiceDraftName => 'فاتورة مسودة';

  @override
  String get loginSubtitle => 'سجّل الدخول بحساب الفني الخاص بك';

  @override
  String get serverAddress => 'عنوان الخادم';

  @override
  String get serverAddressInvalid =>
      'أدخل عنوانًا صحيحًا، مثل https://odoo.example.com';

  @override
  String get loginField => 'البريد أو اسم الدخول';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get loginInvalid => 'اسم الدخول أو كلمة المرور غير صحيحة.';

  @override
  String get loginNotTechnician => 'هذا الحساب ليس لفني خدمة ميدانية.';

  @override
  String get loginNetworkError =>
      'تعذّر الوصول إلى الخادم. تحقق من العنوان ومن اتصالك.';

  @override
  String get loginTimeout => 'لم يستجب الخادم في الوقت المناسب. حاول مرة أخرى.';

  @override
  String get loginServerNotFound => 'هذا العنوان ليس خادم خدمة ميدانية.';

  @override
  String get settingsGeneral => 'عام';

  @override
  String get settingsSync => 'المزامنة';

  @override
  String get settingsData => 'البيانات';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'مثل الهاتف';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get neverSynced => 'لم تتم المزامنة بعد';

  @override
  String lastSyncAt(String date) {
    return 'آخر مزامنة: $date';
  }

  @override
  String get syncIssues => 'مشاكل المزامنة';

  @override
  String waitingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغيير بانتظار الإرسال',
      many: '$count تغييرًا بانتظار الإرسال',
      few: '$count تغييرات بانتظار الإرسال',
      two: 'تغييران بانتظار الإرسال',
      one: 'تغيير واحد بانتظار الإرسال',
      zero: 'لا شيء بانتظار الإرسال',
    );
    return '$_temp0';
  }

  @override
  String get tracking => 'تتبّع الموقع';

  @override
  String get trackingDiagnostics => 'تشخيص التتبّع';

  @override
  String get trackingModeOff => 'متوقف';

  @override
  String get trackingModeOnJob => 'أثناء المهمة فقط';

  @override
  String get trackingModeOnShift => 'خلال ساعات العمل';

  @override
  String get clearLocalData => 'مسح البيانات المحلية';

  @override
  String get clearLocalDataHint =>
      'يحذف المهام والصور والكتالوج المخزّنة على هذا الهاتف';

  @override
  String get clearLocalDataConfirm =>
      'ستُحذف كل البيانات المخزّنة على هذا الهاتف وتُنزَّل من جديد. هل تريد المتابعة؟';

  @override
  String clearLocalDataBlocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'هناك $count تغيير لم يُرسل إلى الخادم بعد.',
      many: 'هناك $count تغييرًا لم يُرسل إلى الخادم بعد.',
      few: 'هناك $count تغييرات لم تُرسل إلى الخادم بعد.',
      two: 'هناك تغييران لم يُرسلا إلى الخادم بعد.',
      one: 'هناك تغيير واحد لم يُرسل إلى الخادم بعد.',
    );
    return '$_temp0 المسح الآن يحذفها نهائيًا.';
  }

  @override
  String get clearAnyway => 'احذف على أي حال';

  @override
  String get localDataCleared => 'تم مسح البيانات المحلية.';

  @override
  String get debugSection => 'المطوّر';

  @override
  String get simulateOffline => 'محاكاة عدم الاتصال';

  @override
  String get simulateOfflineHint =>
      'في نسخ التطوير فقط: تفشل كل الطلبات كأن الاتصال مفقود';

  @override
  String get about => 'حول التطبيق';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get server => 'الخادم';

  @override
  String get openSourceLicenses => 'تراخيص المصادر المفتوحة';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutConfirm =>
      'هل تريد تسجيل الخروج وحذف البيانات المخزّنة على هذا الهاتف؟';

  @override
  String signOutPendingWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'هناك $count تغيير لم يُرسل بعد.',
      many: 'هناك $count تغييرًا لم يُرسل بعد.',
      few: 'هناك $count تغييرات لم تُرسل بعد.',
      two: 'هناك تغييران لم يُرسلا بعد.',
      one: 'هناك تغيير واحد لم يُرسل بعد.',
    );
    return '$_temp0 تسجيل الخروج يحذفها. زامِن أولًا إن أمكن.';
  }

  @override
  String get signOutAnyway => 'سجّل الخروج على أي حال';

  @override
  String get noSyncIssues => 'لا توجد مشاكل مزامنة';

  @override
  String get noSyncIssuesMessage => 'قبل الخادم كل ما فعلته على هذا الهاتف.';

  @override
  String get syncIssuesIntro =>
      'لم يقبل الخادم هذه التغييرات. أعد المحاولة أو تجاهلها لاستعادة نسخة الخادم.';

  @override
  String get statusRejected => 'مرفوض';

  @override
  String get statusConflict => 'تعارض';

  @override
  String issueRecorded(String date) {
    return 'تم على الهاتف في $date';
  }

  @override
  String get opTransition => 'تغيير الحالة';

  @override
  String get opClaim => 'قبول المهمة';

  @override
  String get opDecline => 'رفض المهمة';

  @override
  String get opMaterial => 'قطعة';

  @override
  String get opPhoto => 'صورة';

  @override
  String get opSignature => 'توقيع';

  @override
  String get opNotes => 'ملاحظات';

  @override
  String get opChecklist => 'عنصر قائمة التحقق';

  @override
  String get opOrderCreate => 'مهمة جديدة';

  @override
  String get opInvoice => 'فاتورة';

  @override
  String get codeNotAssigned => 'لم تعد المهمة مسندة إليك.';

  @override
  String get codeOrderClosed => 'المهمة مغلقة بالفعل.';

  @override
  String get codeInvalidTransition =>
      'هذا التغيير غير مسموح من الحالة الحالية.';

  @override
  String get codeMissingRequirement => 'هناك عناصر مطلوبة ناقصة.';

  @override
  String get codeAlreadyTaken => 'قبل فني آخر هذه المهمة.';

  @override
  String get codeNotAllowed => 'غير مسموح.';

  @override
  String get codeNotFound => 'غير موجود في الخادم.';

  @override
  String get codeInsufficientStock => 'المخزون غير كافٍ.';

  @override
  String get codeInvalidPayload => 'تعذّر على الخادم قراءة هذا التغيير.';

  @override
  String get codeTooManyAttempts => 'فشلت المحاولة مرات كثيرة.';

  @override
  String get noticeAlreadyTaken => 'قبل فني آخر هذه المهمة بالفعل.';

  @override
  String get noticeOrderCreated => 'تم إنشاء مهمتك الجديدة في الخادم.';

  @override
  String get noticeOrderRemoved => 'أزال المنسّق مهمة من قائمتك.';

  @override
  String get noticeSyncIssue =>
      'لم يقبل الخادم تغييرًا. راجع الإعدادات > مشاكل المزامنة.';

  @override
  String get trackingStatus => 'التتبّع';

  @override
  String get trackingRunning => 'التتبّع يعمل';

  @override
  String get trackingStopped => 'التتبّع متوقف';

  @override
  String get trackingRecording => 'تُخزَّن النقاط وتُرسل إلى المنسّق';

  @override
  String get trackingGeofenceOnly => 'يُستخدم فقط لاكتشاف وصولك إلى المهمة';

  @override
  String get trackingIdleOff => 'شركتك أوقفت التتبّع.';

  @override
  String get trackingIdleOutsideHours => 'خارج ساعات العمل.';

  @override
  String get trackingIdleNoJob => 'يبدأ عندما تبدأ التنقل إلى مهمة.';

  @override
  String get trackingIdleNoPermission => 'إذن الموقع غير ممنوح.';

  @override
  String get trackingIdleServiceOff => 'خدمات الموقع متوقفة على الهاتف.';

  @override
  String get trackingIdleSignedOut => 'سجّل الدخول للبدء.';

  @override
  String get trackingMode => 'النمط';

  @override
  String get workHours => 'ساعات العمل';

  @override
  String get trackingIntervals => 'الفاصل (متحرك / ثابت)';

  @override
  String trackingIntervalsValue(int moving, int idle) {
    return '$moving ث / $idle ث';
  }

  @override
  String get locationPermission => 'إذن الموقع';

  @override
  String get accessAlways => 'دائمًا';

  @override
  String get accessWhileInUse => 'أثناء استخدام التطبيق';

  @override
  String get accessDenied => 'مرفوض';

  @override
  String get accessDeniedForever => 'مرفوض (غيّره من إعدادات الهاتف)';

  @override
  String get accessServiceDisabled => 'خدمات الموقع متوقفة';

  @override
  String get accessNotDetermined => 'لم يُطلب بعد';

  @override
  String get battery => 'البطارية';

  @override
  String get lowBatteryMode => 'وضع البطارية المنخفضة';

  @override
  String get lastFix => 'آخر موقع';

  @override
  String get lastPointStored => 'آخر نقطة محفوظة';

  @override
  String get pointsQueued => 'نقاط بانتظار الإرسال';

  @override
  String get lastSend => 'آخر رفع';

  @override
  String get sendNow => 'أرسل الآن';

  @override
  String trackingSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُرسلت $count نقطة',
      many: 'أُرسلت $count نقطة',
      few: 'أُرسلت $count نقاط',
      two: 'أُرسلت نقطتان',
      one: 'أُرسلت نقطة واحدة',
      zero: 'لا شيء للإرسال',
    );
    return '$_temp0';
  }

  @override
  String get enableLocation => 'السماح بالوصول إلى الموقع';

  @override
  String get privacy => 'الخصوصية';

  @override
  String get locationRationaleTitle => 'شارك موقعك أثناء عملك';

  @override
  String get locationRationaleBody =>
      'تستخدم الخدمة الميدانية موقعك ليتمكن المنسّق من تخطيط المهام وليلاحظ التطبيق وصولك إلى العميل.';

  @override
  String get locationReasonNavigate => 'الاتجاهات والمسافة إلى كل مهمة';

  @override
  String get locationReasonArrival => 'اكتشاف الوصول تلقائيًا حتى بدون إنترنت';

  @override
  String get locationReasonDispatch => 'مهام قريبة منك وتوزيع مباشر';

  @override
  String get locationAlwaysHint =>
      'للتتبّع في الخلفية اختر «دائمًا» عندما يسألك الهاتف.';

  @override
  String get allowLocation => 'السماح بالموقع';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get locationDeniedMessage =>
      'لم يُسمح بالموقع. يمكنك تغيير ذلك لاحقًا من الإعدادات.';

  @override
  String get locationBlocked =>
      'الموقع محظور لهذا التطبيق. افتح إعدادات الهاتف للسماح به.';
}
