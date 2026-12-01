// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get chooseCityTitle => 'اختر مدينتك';

  @override
  String get chooseCitySubtitle => 'اختر مدينتك لعرض البلاغات القريبة منك.';

  @override
  String get locationRequiredTitle => 'الموقع مطلوب:';

  @override
  String get locationRequiredMessage => 'يرجى اختيار مدينة للمتابعة.';

  @override
  String get continueButton => 'متابعة';

  @override
  String get appName => 'FOUND IT';

  @override
  String get appTagline => 'فقدت شيئًا؟ دعنا نُعيده إليك.';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingGetStarted => 'ابدأ الآن';

  @override
  String get onboardingFindTitle => 'ابحث عمّا فقدته';

  @override
  String get onboardingFindBody =>
      'ابحث في البلاغات داخل مدينتك وصفِّها حسب الفئة والتاريخ.';

  @override
  String get onboardingReportTitle => 'أبلِغ عمّا وجدته';

  @override
  String get onboardingReportBody =>
      'انشر بلاغًا بالصور والتفاصيل ليتمكن صاحبه من الوصول إليك.';

  @override
  String get onboardingChatTitle => 'تواصَل واستعِده';

  @override
  String get onboardingChatBody =>
      'راسل الطرف الآخر داخل التطبيق ورتّب لتسليم آمن.';

  @override
  String get fieldRequired => 'مطلوب';

  @override
  String get invalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get loginTitle => 'مرحبًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول للمتابعة.';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get noAccount => 'ليس لديك حساب؟';

  @override
  String get signUpLink => 'إنشاء حساب';

  @override
  String get invalidCredentialsTitle => 'بيانات غير صحيحة:';

  @override
  String get invalidCredentialsMessage =>
      'تأكد من البريد الإلكتروني وكلمة المرور.';

  @override
  String get connectionErrorTitle => 'خطأ في الاتصال:';

  @override
  String get connectionErrorMessage => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get genericErrorTitle => 'حدث خطأ:';

  @override
  String get genericErrorMessage => 'حاول مرة أخرى.';

  @override
  String get signUpTitle => 'إنشاء حساب';

  @override
  String get fullNameLabel => 'الاسم الكامل';

  @override
  String get fullNameHint => 'اسمك الكامل';

  @override
  String get phoneLabel => 'رقم الهاتف';

  @override
  String get phoneHint => '10 1234 5678';

  @override
  String get addressLabel => 'العنوان';

  @override
  String get addressHint => 'اختياري';

  @override
  String get passwordHelper => '8 أحرف على الأقل';

  @override
  String get createAccountButton => 'إنشاء حساب';

  @override
  String get haveAccount => 'لديك حساب بالفعل؟';

  @override
  String get logInLink => 'تسجيل الدخول';

  @override
  String get nameTooShort => 'يجب أن يكون الاسم حرفين على الأقل';

  @override
  String get invalidPhone => 'أدخل رقم موبايل مصري صحيح';

  @override
  String get passwordTooShort => 'يجب أن تكون كلمة المرور 8 أحرف على الأقل';

  @override
  String get registrationFailedTitle => 'فشل التسجيل:';

  @override
  String get emailInUseMessage =>
      'يوجد حساب مسجّل بهذا البريد الإلكتروني بالفعل.';

  @override
  String get weakPasswordTitle => 'كلمة مرور ضعيفة:';

  @override
  String get weakPasswordMessage => 'اختر كلمة مرور أقوى.';

  @override
  String get myReportsTitle => 'بلاغاتي';

  @override
  String get tabAll => 'الكل';

  @override
  String get tabActive => 'نشط';

  @override
  String get tabMatching => 'مطابق';

  @override
  String get tabRecovered => 'مسترد';

  @override
  String get statusActive => 'نشط';

  @override
  String get statusMatching => 'مطابق';

  @override
  String get statusRecovered => 'مسترد';

  @override
  String get typeLost => 'مفقود';

  @override
  String get typeFound => 'معثور عليه';

  @override
  String get noReportsTitle => 'لا توجد بلاغات بعد';

  @override
  String get noReportsSubtitle => 'البلاغات التي تنشرها ستظهر هنا.';

  @override
  String get createReport => 'إنشاء بلاغ';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get deleteReport => 'حذف البلاغ';

  @override
  String get reportDeletedSuccess => 'تم حذف البلاغ بنجاح';

  @override
  String get reportUpdatedSuccess => 'تم تحديث البلاغ بنجاح';

  @override
  String get locationSeparator => '، ';

  @override
  String get deleteReportDialogTitle => 'حذف هذا البلاغ؟';

  @override
  String get deleteReportDialogMessage =>
      'سيتم حذف بلاغك من نتائج البحث العامة.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirmDelete => 'حذف';

  @override
  String get editReportTitle => 'تعديل البلاغ';

  @override
  String get reportTitleLabel => 'عنوان البلاغ';

  @override
  String get reportTitleHint => 'مثال: محفظة جلد سوداء';

  @override
  String get reportTypeLabel => 'نوع البلاغ';

  @override
  String get categoryLabel => 'الفئة';

  @override
  String get selectCategory => 'اختر الفئة';

  @override
  String get areaLabel => 'المنطقة / الحي';

  @override
  String get selectArea => 'اختر المنطقة';

  @override
  String get itemDateLabel => 'التاريخ';

  @override
  String get descriptionLabel => 'الوصف';

  @override
  String get descriptionHint => 'أضف تفاصيل تساعد في التعرف على الشيء...';

  @override
  String get saveChanges => 'حفظ التعديلات';

  @override
  String get saving => 'جاري الحفظ...';

  @override
  String get titleTooShort => 'يجب أن يكون العنوان 3 أحرف على الأقل';

  @override
  String get titleTooLong => 'يجب أن يكون العنوان 50 حرفاً كحد أقصى';

  @override
  String get profileTitle => 'الملف الشخصي والإعدادات';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get saveProfile => 'حفظ البيانات';

  @override
  String get accountSection => 'الحساب';

  @override
  String get activitySection => 'النشاط';

  @override
  String get savedReports => 'البلاغات المحفوظة';

  @override
  String get potentialMatches => 'تطابقات محتملة';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get preferencesSection => 'التفضيلات';

  @override
  String get cityLabel => 'المدينة';

  @override
  String get selectCity => 'اختر المدينة';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get themeLabel => 'المظهر';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'تلقائي (حسب النظام)';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystem => 'تلقائي (حسب النظام)';

  @override
  String get logoutButton => 'تسجيل الخروج';

  @override
  String get logoutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get logoutConfirmMessage => 'هل أنت متأكد من رغبتك في تسجيل الخروج؟';

  @override
  String get profileUpdatedSuccess => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get cityUpdatedSuccess => 'تم تغيير المدينة بنجاح';

  @override
  String get appVersion => 'الإصدار 1.0.0';

  @override
  String get viewMyReports => 'بلاغاتي';

  @override
  String get reportType => 'نوع البلاغ';

  @override
  String get lost => 'مفقود';

  @override
  String get found => 'عُثر عليه';

  @override
  String get itemTitle => 'اسم الغرض';

  @override
  String get itemTitleHint => 'مثال: محفظة جلدية سوداء';

  @override
  String itemTitleCounter(int count) {
    return '$count/50';
  }

  @override
  String get category => 'الفئة';

  @override
  String get locationDistrict => 'الموقع (المنطقة)';

  @override
  String get selectDistrict => 'اختر المنطقة';

  @override
  String get date => 'التاريخ';

  @override
  String get photos => 'الصور';

  @override
  String photoCounter(int count) {
    return '$count/4';
  }

  @override
  String get addPhoto => 'إضافة';

  @override
  String get photoHint => 'JPG أو PNG، حجم أقل من 10 ميجا. أضف من 1 إلى 4 صور.';

  @override
  String get photoHintOptional => 'JPG أو PNG، حجم أقل من 10 ميجا. حتى 4 صور.';

  @override
  String get submitReport => 'رفع البلاغ';

  @override
  String get categoryRequired => 'يرجى اختيار فئة';

  @override
  String get districtRequired => 'يرجى اختيار المنطقة';

  @override
  String get photosRequired => 'يرجى إضافة صورة واحدة على الأقل';

  @override
  String get photosOptionalHint =>
      'اختيارية للأشياء المفقودة، لكن الصورة تساعد الآخرين على التعرف عليها.';

  @override
  String get createReportPrefilledNote =>
      'ملأنا البلاغ من وصفك. راجعه قبل الإرسال.';

  @override
  String get invalidFileType => 'يُسمح فقط بملفات JPG و PNG';

  @override
  String get invalidFileSize => 'يجب أن يكون حجم الملف أقل من 10 ميجا';

  @override
  String get requiredFieldsBannerTitle => 'حقول مطلوبة:';

  @override
  String get requiredFieldsBannerMessage => 'العنوان والفئة والموقع مطلوبة.';

  @override
  String get invalidFileBannerTitle => 'ملف غير صالح:';

  @override
  String get invalidFileBannerMessage =>
      'يرجى رفع صور بصيغة JPG أو PNG وحجم أقل من 10 ميجا.';

  @override
  String get photoRejected => 'مرفوض';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get reportCreatedTitle => 'تم إنشاء البلاغ بنجاح!';

  @override
  String reportCreatedId(String id) {
    return 'رقم البلاغ: $id';
  }

  @override
  String get reportActiveMessage => 'بلاغك نشط ومُدرج للمطابقة.';

  @override
  String get viewMyReport => 'عرض بلاغي';

  @override
  String get backToHome => 'العودة للرئيسية';

  @override
  String get notLoggedInTitle => 'تسجيل الدخول مطلوب:';

  @override
  String get notLoggedInMessage => 'يجب تسجيل الدخول لإنشاء بلاغ.';

  @override
  String get invalidDataTitle => 'بيانات غير صالحة:';

  @override
  String get invalidDataMessage => 'يرجى التحقق من صحة تفاصيل البلاغ المدخلة.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get forgotPasswordSubtitle =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابطًا لإعادة تعيينها.';

  @override
  String get sendResetLinkButton => 'إرسال رابط إعادة التعيين';

  @override
  String get rememberedIt => 'تذكرتها؟';

  @override
  String get backToLogin => 'العودة لتسجيل الدخول';

  @override
  String get resetComingSoon => 'ستتوفر إعادة تعيين كلمة المرور قريبًا.';

  @override
  String get verifyEmailTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String verifyEmailBody(String email) {
    return 'أرسلنا رابط التحقق إلى $email. افتحه لتفعيل حسابك.';
  }

  @override
  String get verifiedButton => 'لقد فعّلت بريدي';

  @override
  String get resendEmail => 'إعادة الإرسال';

  @override
  String resendEmailIn(String time) {
    return 'إعادة الإرسال · $time';
  }

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navExplore => 'استكشاف';

  @override
  String get navReport => 'إبلاغ';

  @override
  String get navMessages => 'الرسائل';

  @override
  String get navProfile => 'حسابي';

  @override
  String homeRecentActivity(String city) {
    return 'النشاط الأخير في $city';
  }

  @override
  String get homeFilterAll => 'الكل';

  @override
  String get homeFilterLost => 'مفقود';

  @override
  String get homeFilterFound => 'تم العثور عليه';

  @override
  String get homeHeroTag => '✨ إجراء سريع';

  @override
  String get homeHeroTitle => 'ضايع منك حاجة؟ يلا نرجعها.';

  @override
  String get homeHeroButton => 'أبلغ الآن';

  @override
  String homeEmptyTitle(String city) {
    return 'مافيش بلاغات حالياً في $city';
  }

  @override
  String get homeEmptySubtitle =>
      'المدينة رايقة ومافيش مفقودات مسجلة.. لو لاقي حاجة أو ضايع منك حاجة، ساعد غيرك وكون أول من ينشر بلاغ!';

  @override
  String get homeEmptyAction => 'أضف أول بلاغ';

  @override
  String get homeErrorTitle => 'تعذر تحميل البلاغات';

  @override
  String get homeErrorSubtitle =>
      'تأكد من اتصالك بالإنترنت واسحب للأسفل للتحديث أو اضغط إعادة المحاولة.';

  @override
  String get homeRetryButton => 'إعادة المحاولة';

  @override
  String get homeNotifications => 'التنبيهات';

  @override
  String get homeChangeCity => 'تغيير المدينة';

  @override
  String get homeSelectCityTitle => 'اختر محافظتك أو مدينتك';

  @override
  String get homeSelectCitySubtitle => 'تصفح المعثورات حسب نطاق محافظتك';

  @override
  String get homeSearchCityHint => 'ابحث عن محافظة أو مدينة...';

  @override
  String get homeNoCitiesFound => 'لا توجد نتائج مطابقة لبحثك';

  @override
  String get homeTrustBadge => 'مجتمع موثوق';

  @override
  String homeTrustSubtitle(String city) {
    return 'كل المعثورات مؤمنة ومعلنة من أفراد المجتمع في $city';
  }

  @override
  String homeMinutesAgo(int count) {
    return 'منذ $count د';
  }

  @override
  String homeHoursAgo(int count) {
    return 'منذ $count س';
  }

  @override
  String homeDaysAgo(int count) {
    return 'منذ $count ي';
  }

  @override
  String get homeFeedError => 'فشل في تحميل معثورات المدينة';

  @override
  String get exploreTitle => 'استكشاف';

  @override
  String get searchHint => 'ابحث';

  @override
  String activeReportsCount(int count) {
    return '$count تقارير نشطة';
  }

  @override
  String get mostRecentFirst => 'الأحدث أولاً';

  @override
  String get filtersTitle => 'الفلاتر';

  @override
  String get dateRangeLabel => 'نطاق التاريخ';

  @override
  String get startDate => 'تاريخ البدء';

  @override
  String get endDate => 'تاريخ الانتهاء';

  @override
  String dateFromValue(String date) {
    return 'من $date';
  }

  @override
  String dateUntilValue(String date) {
    return 'حتى $date';
  }

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get showResults => 'عرض النتائج';

  @override
  String get emptySearchTitle => 'لا توجد تقارير مطابقة.';

  @override
  String get emptySearchMessage => 'جرّب تعديل فلاتر البحث.';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String get searchFailedTitle => 'تعذر تحميل التقارير';

  @override
  String get searchFailedMessage => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get messagesTitle => 'الرسائل';

  @override
  String get messagesSubtitle => 'المحادثات وتطابق الأغراض';

  @override
  String get messagesSearchPlaceholder => 'البحث في المحادثات...';

  @override
  String get messagesEmptyTitle => 'لا توجد محادثات بعد';

  @override
  String get messagesEmptySubtitle =>
      'عندما يتم العثور على تطابق لأشيائك المفقودة أو المعثور عليها، يمكنك المحادثة هنا لترتيب الاستلام بأمان.';

  @override
  String get messagesPhotoLabel => 'صورة';

  @override
  String get messagesYouPrefix => 'أنت: ';

  @override
  String get messagesYesterday => 'أمس';

  @override
  String get messagesNow => 'الآن';

  @override
  String get messagesRetry => 'إعادة المحاولة';

  @override
  String get messagesFailedTitle => 'تعذر تحميل الرسائل';

  @override
  String get messagesFailedSubtitle =>
      'يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى.';

  @override
  String get messagesFilterAll => 'الكل';

  @override
  String get messagesFilterUnread => 'غير مقروء';

  @override
  String get messagesFilterLost => 'مفقود';

  @override
  String get messagesFilterFound => 'معثور عليه';

  @override
  String get messagesFilterVerified => 'موثق';

  @override
  String get messagesExploreAction => 'استكشاف البلاغات';

  @override
  String get messagesClearFilters => 'مسح الفلاتر';

  @override
  String similarityScore(int score) {
    return '$score% تطابق';
  }

  @override
  String get viewMatch => 'عرض التطابق';

  @override
  String get dismiss => 'تجاهل';

  @override
  String get matchCompareTitle => 'مقارنة التطابق';

  @override
  String get yourReport => 'بلاغك';

  @override
  String get matchedReport => 'البلاغ المطابق';

  @override
  String get compareCategory => 'الفئة';

  @override
  String get compareArea => 'المنطقة';

  @override
  String get compareDate => 'التاريخ';

  @override
  String get compareDescription => 'الوصف';

  @override
  String get hiddenDetailsNotice =>
      'التفاصيل الخاصة مخفية لحماية خصوصية المالك وضمان التحقق الآمن.';

  @override
  String get startChat => 'بدء محادثة';

  @override
  String get answerVerificationQuestions => 'الإجابة على أسئلة التحقق';

  @override
  String get notMyItem => 'ليس غرضي';

  @override
  String get noMatchesTitle => 'لا توجد تطابقات محتملة حتى الآن';

  @override
  String get noMatchesSubtitle =>
      'سنرسل لك إشعاراً تلقائياً عند العثور على بلاغ مطابق.';

  @override
  String potentialMatchesSectionTitle(int count) {
    return 'تطابقات محتملة ($count)';
  }

  @override
  String get viewAllMatches => 'عرض الكل';

  @override
  String get matchDismissedMessage => 'تم تجاهل التطابق';

  @override
  String get markAsRecovered => 'تأكيد استلام الغرض';

  @override
  String get confirmRecovery => 'تأكيد الاستلام';

  @override
  String get confirmRecoveryTitle => 'تأكيد استلام الغرض';

  @override
  String get confirmRecoveryMessage =>
      'هل أنت متأكد من استلام هذا الغرض بأمان؟ سيتم إغلاق البلاغ وإشعار الطرف الآخر.';

  @override
  String get confirm => 'تأكيد';

  @override
  String get handoverTitle => 'تعليمات التسليم';

  @override
  String get handoverSubtitle =>
      'اتبع إرشادات السلامة التالية لتسليم آمن وسلس.';

  @override
  String get safetyTipsTitle => 'إرشادات الأمان';

  @override
  String get safetyTipPublic => 'التقِ في مكان عام ومضاء ومزدحم.';

  @override
  String get safetyTipDaylight => 'يُفضل المقابلة في ساعات النهار.';

  @override
  String get safetyTipInspect =>
      'عاين الغرض بدقة وتأكد من الملكية قبل المغادرة.';

  @override
  String get safetyTipCash => 'لا تقم بتحويل أو تبادل أي أموال نقدية.';

  @override
  String get contactInfoTitle => 'بيانات التواصل الموثقة';

  @override
  String get contactName => 'الاسم';

  @override
  String get contactPhone => 'الهاتف';

  @override
  String get contactEmail => 'البريد الإلكتروني';

  @override
  String get itemRecoveredSuccess => 'تم تسجيل استلام الغرض بنجاح!';

  @override
  String get matchesLoadError =>
      'تعذر تحميل التطابقات. يرجى المحاولة مرة أخرى.';

  @override
  String get matchesErrorNotFound => 'هذا التطابق لم يعد متاحاً';

  @override
  String get matchesErrorNotAllowed => 'ليس لديك صلاحية للقيام بهذا الإجراء';

  @override
  String get matchesErrorInvalidState => 'هذا التطابق تم إغلاقه بالفعل';

  @override
  String get matchesErrorNetwork => 'يرجى التحقق من اتصالك بالإنترنت';

  @override
  String get matchDismissError => 'تعذر استبعاد التطابق.';

  @override
  String get recoveryErrorNotVerified => 'لم يتم تأكيد الملكية بعد.';

  @override
  String get recoveryErrorInvalidState =>
      'تم إغلاق هذا البلاغ أو التطابق مسبقاً.';

  @override
  String get recoveryErrorNotAllowed => 'غير مصرح لك بإجراء هذه العملية.';

  @override
  String get recoveryErrorGeneric =>
      'فشل تأكيد الاستلام. يرجى المحاولة مرة أخرى.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get notificationsToday => 'اليوم';

  @override
  String get notificationsEarlier => 'أقدم';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات بعد';

  @override
  String get notificationsEmptySubtitle =>
      'ستظهر هنا التطابقات والرسائل وتحديثات الاستلام.';

  @override
  String get notificationsErrorTitle => 'تعذر تحميل الإشعارات';

  @override
  String get notificationsErrorSubtitle =>
      'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get notificationsUntitledReport => 'بلاغ بدون عنوان';

  @override
  String get notificationsSomeone => 'أحد المستخدمين';

  @override
  String get notificationsItemLabel => 'غرض';

  @override
  String get notificationsPotentialMatchTitle => 'تم العثور على تطابق محتمل';

  @override
  String notificationsPotentialMatchBody(
    String otherType,
    String reportTitle,
    String reportType,
  ) {
    return 'قد يطابق بلاغ $otherType بلاغك \"$reportTitle\" ($reportType).';
  }

  @override
  String notificationsNewMessageTitle(String actorName) {
    return 'رسالة جديدة من $actorName';
  }

  @override
  String get notificationsOwnershipVerifiedTitle => 'تم تأكيد الملكية';

  @override
  String notificationsOwnershipVerifiedBody(String actorName) {
    return '$actorName أكد أن الغرض ملكك. رتّب عملية التسليم.';
  }

  @override
  String get notificationsMatchRejectedTitle => 'تم إغلاق التطابق';

  @override
  String notificationsMatchRejectedBody(String actorName, String reportTitle) {
    return '$actorName أغلق التطابق الخاص بـ \"$reportTitle\".';
  }

  @override
  String get notificationsItemRecoveredTitle => 'تم استلام البلاغ';

  @override
  String notificationsItemRecoveredBody(String reportTitle) {
    return 'تم تعيين بلاغك \"$reportTitle\" كتم استلامه.';
  }

  @override
  String get notificationsClaimPassedTitle => 'تمت الإجابة على أسئلة التحقق';

  @override
  String notificationsClaimPassedBody(String actorName, String reportTitle) {
    return '$actorName أجاب على أسئلة \"$reportTitle\" بشكل صحيح. يمكنك الدردشة الآن.';
  }

  @override
  String get notificationsGenericTitle => 'إشعار';

  @override
  String get notificationsGenericBody => 'افتح التطبيق لعرض التفاصيل.';

  @override
  String get notificationsUnread => 'غير مقروء';

  @override
  String get notificationsMarkReadError => 'تعذر تحديد الإشعار كمقروء.';

  @override
  String get notificationsMarkAllReadError => 'تعذر تحديد الإشعارات كمقروءة.';

  @override
  String get chatSafetyBanner =>
      'لأمانك، قابل الطرف الآخر في مكان عام ولا تقم أبداً بتحويل أموال أو مشاركة بيانات مصرفية.';

  @override
  String get chatConfirmOwnership => 'تأكيد ملكية الغرض';

  @override
  String get chatConfirmOwnershipSub =>
      'اضغط للتحقق من أن هذا الشخص هو المالك الحقيقي';

  @override
  String get chatOwnershipVerified => 'تم التحقق من الملكية';

  @override
  String get chatHandoverInstructions => 'تعليمات الاستلام والتسليم';

  @override
  String get chatInputPlaceholder => 'اكتب رسالة...';

  @override
  String get chatClosedMessage => 'تم إغلاق هذه المحادثة';

  @override
  String get chatToday => 'اليوم';

  @override
  String get chatYesterday => 'أمس';

  @override
  String get chatFinderBadge => 'المعثور عليه';

  @override
  String get chatOwnerBadge => 'صاحب الغرض';

  @override
  String get chatOnline => 'نشط الآن';

  @override
  String get chatConfirmDialogTitle => 'تأكيد ملكية الغرض؟';

  @override
  String get chatConfirmDialogBody =>
      'هل أنت متأكد من أن هذا الشخص أثبت ملكيته للغرض؟ سيتم توثيق التطابق بعد هذا الإجراء.';

  @override
  String get chatConfirmSuccess => 'تم تأكيد ملكية الغرض بنجاح!';

  @override
  String get chatPhotoPreview => 'صورة';

  @override
  String get chatPickImageFailed => 'تعذر اختيار الصورة';

  @override
  String get chatErrorNotFound => 'المحادثة أو العنصر غير موجود';

  @override
  String get chatErrorNotAllowed => 'غير مصرح لك بالقيام بهذا الإجراء';

  @override
  String get chatErrorInvalidState =>
      'لا يمكن تنفيذ هذا الإجراء في الحالة الحالية';

  @override
  String get chatErrorNetwork =>
      'خطأ في الاتصال بالشبكة. يرجى التأكد من اتصالك بالإنترنت';

  @override
  String get chatErrorUnknown => 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى';

  @override
  String get chatRetry => 'إعادة المحاولة';

  @override
  String get chatSendFailed => 'فشل إرسال الرسالة';

  @override
  String get chatUploadFailed => 'فشل رفع الصورة';

  @override
  String get chatRejectMatch => 'إنهاء التطابق';

  @override
  String get chatRejectConfirmTitle => 'إنهاء هذا التطابق؟';

  @override
  String get chatRejectConfirmBody =>
      'هل أنت متأكد من رغبتك في إنهاء هذا التطابق؟ سيتم إغلاق المحادثة نهائياً.';

  @override
  String get chatRejectConfirmAction => 'إنهاء التطابق';

  @override
  String get chatMatchRejectedSuccess => 'تم إغلاق التطابق بنجاح';

  @override
  String chatWaitingForVerificationQuestions(String name) {
    return 'في انتظار $name للإجابة على أسئلة التحقق الخاصة بك';
  }

  @override
  String get chatVerificationRequiredNotice =>
      'يجب الإجابة على أسئلة التحقق أولاً قبل فتح المحادثة.';

  @override
  String get chatVerifyOwnershipAction => 'الإجابة على أسئلة التحقق';

  @override
  String get reportDetailsTitle => 'تفاصيل البلاغ';

  @override
  String get reportNotFoundTitle => 'البلاغ غير موجود';

  @override
  String get reportNotFoundMessage => 'هذا البلاغ غير موجود أو تمت إزالته.';

  @override
  String get reportDetailsCategory => 'الفئة';

  @override
  String get reportDetailsLocation => 'الموقع';

  @override
  String get reportDetailsDate => 'التاريخ';

  @override
  String get reportDetailsDescription => 'الوصف';

  @override
  String get reportDetailsPrivateDetails => 'تفاصيل التحقق الخاصة';

  @override
  String get privateDetailsHiddenNotice =>
      'تفاصيل التحقق الخاصة مخفية لحماية صاحب البلاغ.';

  @override
  String get privateDetailsOwnerNotice =>
      'أنت فقط من يمكنه رؤية تفاصيل التحقق هذه.';

  @override
  String get questionsNotice =>
      'يتطلب هذا البلاغ الإجابة على أسئلة إثبات الملكية.';

  @override
  String get thisIsMine => 'هذا الشيء ملكي';

  @override
  String get iFoundThis => 'وجدت هذا الشيء';

  @override
  String get openChat => 'فتح المحادثة';

  @override
  String get claimBlocked => 'لا يمكنك المطالبة بهذا العنصر';

  @override
  String get claimFailed => 'فشل إرسال المطالبة';

  @override
  String potentialMatchesForYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوجد $count تطابق محتمل لك',
      many: 'يوجد $count تطابقاً محتملاً لك',
      few: 'يوجد $count تطابقات محتملة لك',
      two: 'يوجد تطابقان محتملان لك',
      one: 'يوجد تطابق محتمل واحد لك',
    );
    return '$_temp0';
  }

  @override
  String get privateDetailsLabel => 'تفاصيل تحقق سرية (اختياري)';

  @override
  String get privateDetailsHint =>
      'تفاصيل لا يعرفها سوى المالك الحقيقي (مثل: الرقم التسلسلي، رمز القفل، علامات مخفية)...';

  @override
  String get privateDetailsHelper =>
      'مرئية لك فقط، وتستخدم للتحقق من ملكية الشيء.';

  @override
  String fullscreenImageTitle(int current, int total) {
    return 'صورة $current من $total';
  }

  @override
  String get verificationQuestionsTitle => 'أسئلة إثبات الملكية';

  @override
  String get verificationQuestionsSubtitle =>
      'أضف من 1 إلى 3 أسئلة باختيارات. يجب على من يطالب بهذا العنصر الإجابة عليها بشكل صحيح قبل فتح المحادثة.';

  @override
  String get addQuestionButton => '+ إضافة سؤال';

  @override
  String get removeQuestionButton => 'حذف';

  @override
  String questionNumber(int index) {
    return 'السؤال $index';
  }

  @override
  String get questionTextLabel => 'نص السؤال';

  @override
  String get questionTextHint => 'مثال: ما هو لون أو ماركة هذا الشيء؟';

  @override
  String get correctAnswerLabel => 'الإجابة الصحيحة';

  @override
  String get correctAnswerHint => 'الإجابة الحقيقية (مثال: أسود)';

  @override
  String wrongChoiceLabel(int index) {
    return 'إجابة خاطئة $index';
  }

  @override
  String get wrongChoiceHint => 'اختيار خاطئ مقنع';

  @override
  String get addWrongChoiceButton => '+ إضافة خيار خاطئ';

  @override
  String get questionRequiredError =>
      'يجب إضافة سؤال تحقق واحد على الأقل للبلاغات التي تم العثور عليها.';

  @override
  String get questionTooShortError => 'يجب ألا يقل نص السؤال عن 3 أحرف.';

  @override
  String get answerRequiredError => 'جميع الإجابات مطلوبة.';

  @override
  String get duplicateAnswersError =>
      'يجب أن تكون جميع اختيارات السؤال فريدة ومختلفة.';

  @override
  String get noPhotosAvailable => 'لا توجد صور متاحة';

  @override
  String get claimVerifyTitle => 'إثبات الملكية';

  @override
  String get claimVerifySubtitle =>
      'أجب على أسئلة الشخص الذي وجد الغرض لتتمكن من المطالبة به.';

  @override
  String get claimVerifyNotice =>
      'لديك محاولة واحدة فقط. الإجابة الخاطئة تغلق التطابق نهائياً.';

  @override
  String get claimAnswerAllHint => 'أجب على جميع الأسئلة للمتابعة.';

  @override
  String get claimLoadErrorTitle => 'تعذر تحميل الأسئلة';

  @override
  String get claimLoadErrorSubtitle =>
      'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get claimSubmitError => 'تعذر إرسال إجاباتك. يرجى المحاولة مرة أخرى.';

  @override
  String get claimSubmitAnswers => 'إرسال الإجابات';

  @override
  String get claimConfirmTitle => 'لديك محاولة واحدة فقط';

  @override
  String get claimConfirmBody =>
      'بعد الإرسال لا يمكن تغيير إجاباتك. إذا كانت أي إجابة خاطئة، سيتم إغلاق التطابق ولن تتمكن من المطالبة بهذا الغرض مرة أخرى.';

  @override
  String get claimConfirmAction => 'تأكيد';

  @override
  String get claimFailedMessage =>
      'إجاباتك غير مطابقة. تم إغلاق التطابق ولم يعد بإمكانك المطالبة بهذا البلاغ.';

  @override
  String get claimBackToMatches => 'العودة إلى التطابقات';

  @override
  String get claimUnavailableTitle => 'لا يوجد ما يتم التحقق منه';

  @override
  String get claimUnavailableMessage =>
      'هذا التطابق لم يعد يحتاج إلى تحقق. افتح التطابق لمعرفة حالته الحالية.';

  @override
  String get claimOpenMatch => 'فتح التطابق';

  @override
  String get errorViewTitle => 'حدث خطأ ما';

  @override
  String get discardReportTitle => 'تجاهل هذا البلاغ؟';

  @override
  String get discardReportMessage => 'ستفقد التغييرات التي أدخلتها.';

  @override
  String get keepEditing => 'متابعة التعديل';

  @override
  String get discard => 'تجاهل';

  @override
  String get recoveryErrorNetwork => 'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get profileGateTitle => 'أنت غير متصل بالإنترنت';

  @override
  String get profileGateMessage =>
      'تعذر تحميل حسابك. تأكد من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get smartSearchTitle => 'البحث الذكي';

  @override
  String get smartSearchHeadline => 'صف ما فقدته أو وجدته';

  @override
  String get smartSearchIntro =>
      'اكتب كما تحكي لصديق: أين كنت، ومتى، وكيف يبدو الغرض.';

  @override
  String get smartSearchHint =>
      'مثال: كنت في المعادي وركبت المترو يوم الأربعاء مساءً، وفقدت محفظة جلد بني...';

  @override
  String get smartSearchAiNote =>
      'يتم تحليل النص بالذكاء الاصطناعي (Google Gemini). المبالغ والأسماء والأرقام تظل خاصة.';

  @override
  String get smartSearchButton => 'ابحث بالذكاء الاصطناعي';

  @override
  String get smartSearchTooShort => 'اكتب تفاصيل أكثر لنتمكن من الفهم.';

  @override
  String get smartSearchAnalyzing => 'جارٍ قراءة الوصف...';

  @override
  String get smartSearchFollowUpTitle => 'سؤال إضافي';

  @override
  String get smartSearchAnswerHint => 'إجابتك';

  @override
  String get smartSearchAnswer => 'إرسال';

  @override
  String get smartSearchSkip => 'تخطي';

  @override
  String get smartSearchUnderstood => 'ما فهمناه';

  @override
  String get smartSearchShowingFound => 'نبحث في المعثورات';

  @override
  String get smartSearchShowingLost => 'نبحث في المفقودات';

  @override
  String smartSearchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بلاغ مطابق',
      many: '$count بلاغًا مطابقًا',
      few: '$count بلاغات مطابقة',
      two: 'بلاغان مطابقان',
      one: 'بلاغ واحد مطابق',
      zero: 'لا توجد بلاغات مطابقة',
    );
    return '$_temp0';
  }

  @override
  String get smartSearchNoResultsSubtitle =>
      'لا يوجد تطابق حاليًا. أزل أحد الفلاتر، أو سجّل بلاغًا ليصلك إشعار عند ظهوره.';

  @override
  String get smartSearchReportLostTitle => 'لم تجده؟ سجّله كمفقود';

  @override
  String get smartSearchReportFoundTitle => 'سجّله كغرض تم العثور عليه';

  @override
  String get smartSearchReportSubtitle => 'سنملأ التفاصيل من وصفك.';

  @override
  String smartSearchRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متبقٍ $count عملية بحث ذكي اليوم',
      many: 'متبقٍ $count عملية بحث ذكي اليوم',
      few: 'متبقٍ $count عمليات بحث ذكي اليوم',
      two: 'متبقٍ بحثان ذكيان اليوم',
      one: 'متبقٍ بحث ذكي واحد اليوم',
      zero: 'لم يتبقَّ بحث ذكي اليوم',
    );
    return '$_temp0';
  }

  @override
  String get smartSearchNewSearch => 'بحث جديد';

  @override
  String get smartSearchDailyLimitTitle => 'تم الوصول للحد اليومي';

  @override
  String get smartSearchDailyLimit =>
      'استخدمت عمليات البحث الذكي لليوم. جرّب البحث العادي، أو عد غدًا.';

  @override
  String get smartSearchAiUnavailable =>
      'البحث الذكي مشغول حاليًا. حاول مرة أخرى بعد قليل.';

  @override
  String get smartSearchSessionExpired =>
      'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get smartSearchUseNormalSearch => 'استخدم البحث العادي';

  @override
  String get smartSearchEditFailed => 'تعذر تحديث النتائج. حاول مرة أخرى.';

  @override
  String get smartSearchEntryTitle => 'صف ما فقدته';

  @override
  String get smartSearchEntrySubtitle =>
      'بكلماتك، ودع الذكاء الاصطناعي يبحث لك';
}
