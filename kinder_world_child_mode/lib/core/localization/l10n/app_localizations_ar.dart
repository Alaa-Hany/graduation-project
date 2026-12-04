import 'app_localizations_en.dart';

class AppLocalizationsAr extends AppLocalizationsEn {
  // ── Common ──
  @override
  String get appTitle => 'عالم كيندر';
  @override
  String get welcome => 'مرحبا';
  @override
  String get next => 'التالي';
  @override
  String get back => 'رجوع';
  @override
  String get continueText => 'متابعة';
  @override
  String get skip => 'تخطي';
  @override
  String get done => 'تم';
  @override
  String get cancel => 'إلغاء';
  @override
  String get save => 'حفظ';
  @override
  String get delete => 'حذف';
  @override
  String get edit => 'تعديل';
  @override
  String get loading => 'جاري التحميل...';
  @override
  String get error => 'خطأ';
  @override
  String get connectionError => 'خطأ في الاتصال. حاول مرة أخرى.';
  @override
  String get success => 'نجاح';
  @override
  String get retry => 'إعادة المحاولة';
  @override
  String get noInternet => 'لا يوجد اتصال بالإنترنت';
  @override
  String get offlineMode => 'وضع عدم الاتصال';
  @override
  String get splashTagline => 'تعلّم. العب. انمو.';

  // ── Auth ──
  @override
  String get login => 'تسجيل الدخول';
  @override
  String get register => 'إنشاء حساب';
  @override
  String get email => 'البريد الإلكتروني';
  @override
  String get emailHint => 'أدخل بريدك الإلكتروني';
  @override
  String get emailRequired => 'يرجى إدخال بريدك الإلكتروني';
  @override
  String get parentEmail => 'البريد الإلكتروني لولي الأمر';
  @override
  String get parentEmailNotFound =>
      'البريد الإلكتروني لولي الأمر غير موجود. يرجى تسجيل الدخول بولي الأمر أولاً.';
  @override
  String get password => 'كلمة المرور';
  @override
  String get passwordHint => 'أدخل كلمة المرور';
  @override
  String get passwordRequired => 'يرجى إدخال كلمة المرور';
  @override
  String get confirmPassword => 'تأكيد كلمة المرور';
  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';
  @override
  String get parentLogin => 'دخول ولي الأمر';
  @override
  String get parentLoginSubtitle =>
      'مرحباً بعودتك! يرجى تسجيل الدخول للمتابعة.';
  @override
  String get orLabel => 'أو';
  @override
  String get createAccount => 'إنشاء حساب';
  @override
  String get childLogin => 'دخول الطفل';
  @override
  String get childId => 'رقم الطفل';
  @override
  String get copyChildId => 'نسخ رقم الطفل';
  @override
  String get childIdCopied => 'تم نسخ رقم الطفل';
  @override
  String get showPicturePassword => 'إظهار كلمة مرور الصور';
  @override
  String get hidePicturePassword => 'إخفاء';
  @override
  String get moreActions => 'المزيد';
  @override
  String get picturePassword => 'كلمة مرور الصور';
  @override
  String get selectPicturePassword => 'اختر كلمة مرور الصور';
  @override
  String picturePasswordTile(int number) => 'صورة $number';
  @override
  String picturePasswordTilePicked(int number, int order) =>
      'صورة $number، رقم $order من 3';
  @override
  String get confirmPicturePassword => 'تأكيد كلمة مرور الصور';
  @override
  String get picturePasswordError => 'الصور غير متطابقة. حاول مرة أخرى.';
  @override
  String get loginError => 'فشل تسجيل الدخول. يرجى التحقق من بياناتك.';
  @override
  String get registerError => 'فشل إنشاء الحساب. يرجى المحاولة مرة أخرى.';
  @override
  String get agreeToTermsError => 'يرجى الموافقة على الشروط والأحكام';
  @override
  String get registrationSuccess =>
      'تم التسجيل بنجاح! مرحباً بك في عالم كيندر!';
  @override
  String get registerSubtitle => 'انضم إلى عالم كيندر وابدأ رحلة تعلم طفلك';
  @override
  String get fullNameLabel => 'الاسم الكامل';
  @override
  String get fullNameHint => 'أدخل اسمك الكامل';
  @override
  String get nameRequired => 'يرجى إدخال اسمك';
  @override
  String get phoneNumberOptional => 'رقم الهاتف (اختياري)';
  @override
  String get phoneNumberHint => 'أدخل رقم هاتفك';
  @override
  String get passwordCreateHint => 'أنشئ كلمة مرور';
  @override
  String get passwordCreateRequired => 'يرجى إنشاء كلمة مرور';
  @override
  String get passwordUppercaseRequired =>
      'يجب أن تحتوي كلمة المرور على حرف كبير';
  @override
  String get passwordNumberRequired => 'يجب أن تحتوي كلمة المرور على رقم';
  @override
  String get passwordSpecialRequired =>
      'يجب أن تحتوي كلمة المرور على رمز خاص (!@#\$%^&*)';
  @override
  String get passwordPolicyRequirement => '8 أحرف+ مع حرف كبير ورقم ورمز';
  @override
  String get confirmPasswordHint => 'تأكيد كلمة المرور';
  @override
  String get confirmPasswordRequired => 'يرجى تأكيد كلمة المرور';
  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';
  @override
  String get agreeToTermsPrefix => 'أوافق على ';
  @override
  String get termsOfService => 'شروط الخدمة';
  @override
  String get andLabel => ' و';
  @override
  String get privacyPolicy => 'سياسة الخصوصية';
  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟ ';
  @override
  String get deleteChildTitle => 'حذف ملف الطفل';
  @override
  String get deleteChildDescription =>
      'سيؤدي هذا إلى حذف ملف الطفل وجميع البيانات المرتبطة به بشكل دائم. لا يمكن التراجع عن هذا الإجراء.';
  @override
  String get deleteChildSuccess => 'تم حذف ملف الطفل بنجاح';
  @override
  String get deleteChildFailed => 'فشل حذف ملف الطفل';
  @override
  String get activeLabel => 'نشط';

  // ── User Type Selection ──
  @override
  String get selectUserType => 'اختر نوع المستخدم';
  @override
  String get selectUserTypeSubtitle => 'اختر كيف تريد استخدام عالم كيندر';
  @override
  String get childMode => 'وضع الطفل';
  @override
  String get parentMode => 'وضع ولي الأمر';
  @override
  String get teacherMode => 'وضع المعلم';
  @override
  String get parentModeDescription =>
      'تتبع التقدم، ضبط الإعدادات، إدارة العائلة';
  @override
  String get childModeDescription => 'تعلم، العب، واستكشف بأمان';

  // ── Navigation ──
  @override
  String get home => 'الرئيسية';
  @override
  String get learn => 'تعلم';
  @override
  String get play => 'استكشف';
  @override
  String get explore => 'استكشف';
  @override
  String get aiBuddy => 'رفيق الذكاء الاصطناعي';
  @override
  String get profile => 'الملف الشخصي';

  // ── Child Home ──
  @override
  String get hello => 'مرحباً';
  @override
  String get dailyGoal => 'الهدف اليومي';
  @override
  String get continueLearning => 'متابعة التعلم';
  @override
  String get recommendedForYou => 'موصى به لك';
  @override
  String get activityOfTheDay => 'نشاط اليوم';
  @override
  String get moodIndicator => 'كيف تشعر؟';
  @override
  String get happy => 'سعيد';
  @override
  String get sad => 'حزين';
  @override
  String get excited => 'متحمس';
  @override
  String get tired => 'متعب';
  @override
  String get angry => 'غاضب';
  @override
  String get calm => 'هادئ';

  // ── Content Categories ──
  @override
  String get educationalContent => 'المحتوى التعليمي';
  @override
  String get behavioralSkills => 'المهارات السلوكية';
  @override
  String get skillfulActivities => 'الأنشطة المهارية';
  @override
  String get subjects => 'المواد';
  @override
  String get mathematics => 'الرياضيات';
  @override
  String get science => 'العلوم';
  @override
  String get reading => 'القراءة';
  @override
  String get history => 'التاريخ';
  @override
  String get geography => 'الجغرافيا';
  @override
  String get languages => 'اللغات';
  @override
  String get socialStories => 'القصص الاجتماعية';
  @override
  String get emotionCards => 'بطاقات المشاعر';
  @override
  String get problemSolving => 'حل المشكلات';
  @override
  String get drawing => 'الرسم';
  @override
  String get music => 'الموسيقى';
  @override
  String get crafts => 'الحرف اليدوية';
  @override
  String get cooking => 'الطبخ';
  @override
  String get quiz => 'اختبار';
  @override
  String get lesson => 'درس';
  @override
  String get game => 'لعبة';
  @override
  String get story => 'قصة';
  @override
  String get video => 'فيديو';
  @override
  String get complete => 'مكتمل';
  @override
  String get start => 'ابدأ';
  @override
  String get entertainment => 'الترفيه';
  @override
  String get educationalGames => 'الألعاب التعليمية';
  @override
  String get puppetShows => 'عروض الدمى';
  @override
  String get interactiveStories => 'القصص التفاعلية';
  @override
  String get miniChallenges => 'التحديات الصغيرة';
  @override
  String get natureVideos => 'فيديوهات الطبيعة';
  @override
  String get brainTeasers => 'ألغاز الدماغ';
  @override
  String get cartoonMovies => 'أفلام الكرتون';
  @override
  String get songs => 'الأغاني';
  @override
  String get funnyClips => 'مقاطع مضحكة';

  // ── AI Buddy ──
  @override
  String get askMeAnything => 'اسألني أي شيء!';
  @override
  String get quickActions => 'إجراءات سريعة';
  @override
  String get recommendLesson => 'اقترح درساً';
  @override
  String get suggestGame => 'اقترح لعبة';
  @override
  String get tellStory => 'احكِ لي قصة';
  @override
  String get funFact => 'معلومةممتعة';
  @override
  String get motivation => 'حفّزني';
  @override
  String typeMessage(String name) => 'اكتب رسالتك إلى $name...';
  @override
  String get voiceChat => 'محادثة صوتية';
  @override
  String get textChat => 'محادثة نصية';
  @override
  String get aiThinking => 'الذكاء الاصطناعي يفكر...';
  @override
  String get aiError => 'عذراً، لم أفهم ذلك. يرجى المحاولة مرة أخرى.';
  @override
  String get aiBuddyName => 'كيندر';
  @override
  String get aiBuddyOnline => 'متصل';
  @override
  String get aiCompanionSubtitle => 'رفيقك الذكي في التعلم ✨';
  @override
  String get tapMicToSpeak => 'اضغط على المايك للتحدث...';
  @override
  String get askKinderAnything => 'اسأل كيندر أي شيء...';
  @override
  String get aiInitialGreeting =>
      'مرحباً! 👋 أنا كيندر، رفيقك في التعلم! كيف يمكنني مساعدتك اليوم؟';

  // ── Progress / Profile ──
  @override
  String get progress => 'التقدم';
  @override
  String get xp => 'نقاط الخبرة';
  @override
  String get level => 'المستوى';
  @override
  String get streak => 'السلسلة';
  @override
  String get achievements => 'الإنجازات';
  @override
  String get badges => 'الشارات';
  @override
  String get dailyStreak => 'سلسلة يومية';
  @override
  String get weeklyProgress => 'التقدم الأسبوعي';
  @override
  String get monthlyProgress => 'التقدم الشهري';
  @override
  String get yourProgress => 'تقدمك';
  @override
  String get yourInterests => 'اهتماماتك';
  @override
  String get weeklyChallenge => 'تحدي الأسبوع';
  @override
  String get activities => 'الأنشطة';
  @override
  String levelExplorer(int level) => 'مستكشف المستوى $level';
  @override
  String xpToLevel(int level) => 'نقاط للمستوى $level';
  @override
  String helloName(String name) => 'مرحباً، $name';
  @override
  String get levelsTitle => 'المستويات';
  @override
  String get levelJourneySubtitle => 'تتبع رحلة مستوياتك';

  // ── Achievements ──
  @override
  String get achievementFirstQuizTitle => 'أول اختبار';
  @override
  String get achievementFirstQuizDescription => 'أكملت أول اختبار';
  @override
  String get achievementFirstQuizSubtitle => 'أكملت أول اختبار';
  @override
  String get achievementFiveDayStreakTitle => 'سلسلة 5 أيام';
  @override
  String get achievementFiveDayStreakDescription => 'استمر!';
  @override
  String get achievementStreakTitle => 'سلسلة 5 أيام';
  @override
  String get achievementStreakSubtitle => 'استمر!';
  @override
  String get achievementMathMasterTitle => 'بطل الرياضيات';
  @override
  String get achievementMathMasterDescription => 'دقة 100%';
  @override
  String get achievementMathMasterSubtitle => 'دقة 100%';

  // ── Levels ──
  @override
  String get levels => 'المستويات';
  @override
  String get levelsSubtitle => 'أكمل كل مستوى لفتح المستوى التالي.';
  @override
  String get open => 'افتح';
  @override
  String get currentLabel => 'الحالي';
  @override
  String get newLabel => 'جديد';
  @override
  String get finishPreviousLevel => 'أكمل المستوى السابق للفتح!';
  @override
  String levelNumber(int level) => 'المستوى $level';
  @override
  String startLevel(int level) => 'ابدأ المستوى $level';
  @override
  String playLevel(int level) => 'العب المستوى $level';
  @override
  String levelKeepGoing(int level) => 'المستوى $level - استمر!';
  @override
  String get levelLockedMessage => 'عذراً! أكمل المستوى السابق أولاً.';
  @override
  String levelStartMessage(int level) => 'عمل رائع! ابدأ المستوى $level!';

  // ── Parent Dashboard ──
  @override
  String get parentDashboard => 'لوحة تحكم ولي الأمر';
  @override
  String get overview => 'نظرة عامة';
  @override
  String get parentDashboardSubtitle => 'مرحباً بعودتك';
  @override
  String get noChildrenAddedTitle => 'لم تتم إضافة أطفال بعد';
  @override
  String get noChildrenAddedSubtitle => 'أضف ملف طفل للبدء';
  @override
  String get todayOverviewTitle => 'نظرة عامة على اليوم';
  @override
  String get totalTimeLabel => 'الوقت الإجمالي';
  @override
  String get avgXpLabel => 'متوسط الخبرة';
  @override
  String get viewDetailedReport => 'عرض التقرير المفصل';
  @override
  String get recentActivitiesTitle => 'الأنشطة الأخيرة';
  @override
  String get viewAll => 'عرض الكل';
  @override
  String get noRecentActivities => 'لا توجد أنشطة حديثة';
  @override
  String completedActivity(String childName) => '$childName أكمل نشاطاً';
  @override
  String minutesToday(int minutes) => '$minutes دقيقة اليوم';
  @override
  String dayStreak(int days) => 'سلسلة $days يوم';
  @override
  String insightsSummary(String names, int totalActivities, int childCount) =>
      '$names أكملوا $totalActivities نشاطاً';
  @override
  String get weeklyProgressTitle => 'التقدم الأسبوعي';
  @override
  String get timeLabel => 'الوقت';
  @override
  String get avgScoreLabel => 'متوسط الدرجات';
  @override
  String get achievementPerfectScoreTitle => 'درجة كاملة';
  @override
  String get achievementPerfectScoreSubtitle => 'حصلت على 100% في اختبار';
  @override
  String get achievementMathMasterReportSubtitle => 'أكملت جميع دروس الرياضيات';
  @override
  String get achievementFiveDayStreakSubtitle => 'تعلمت لمدة 5 أيام متتالية';
  @override
  String get minutesAgo => 'دقائق مضت';
  @override
  String get weekdayMon => 'اثن';
  @override
  String get weekdayTue => 'ثلا';
  @override
  String get weekdayWed => 'أرب';
  @override
  String get weekdayThu => 'خمي';
  @override
  String get weekdayFri => 'جمع';
  @override
  String get weekdaySat => 'سبت';
  @override
  String get weekdaySun => 'أحد';
  @override
  String get goodMorningOverview => 'صباح الخير — إليك نظرة عامة على اليوم';
  @override
  String get goodAfternoonOverview => 'مساء الخير — إليك ما يحدث';
  @override
  String get goodEveningOverview => 'مساء الخير — إليك ملخصك اليومي';
  @override
  String get noChildrenAddedSubtitleDashboard =>
      'أضف طفلك الأول لبدء تتبع رحلة تعلمه.';
  @override
  String childrenLinkedCount(int n) => '$n مرتبط';
  @override
  String get manage => 'إدارة';
  @override
  String xpProgressDisplay(int current, int max) => '$current/$max نقطة';
  @override
  String get aggregatedAcrossChildren => 'مجمّع عبر جميع الأطفال';
  @override
  String get minutesLabel => 'دقائق';
  @override
  String get premiumAnalysis => 'تحليل مميز';
  @override
  String get viewFullReport => 'عرض التقرير الكامل';
  @override
  String completedAnActivity(String name) => '$name أكمل نشاطاً';
  @override
  String get weeklyActivity => 'النشاط الأسبوعي';
  @override
  String get activitiesCompletedPerDay => 'الأنشطة المكتملة يومياً';

  // ── Child Management ──
  @override
  String get childManagement => 'إدارة الأطفال';
  @override
  String get childProfiles => 'ملفات الأطفال';
  @override
  String get addChild => 'إضافة طفل';
  @override
  String get editChild => 'تعديل ملف الطفل';
  @override
  String get childName => 'اسم الطفل';
  @override
  String get childAge => 'العمر';
  @override
  String get childInterests => 'الاهتمامات';
  @override
  String get avatar => 'الصورة الرمزية';
  @override
  String get saveChanges => 'حفظ التغييرات';
  @override
  String get yourChildren => 'أطفالك';
  @override
  String get noChildProfilesYet => 'لا توجد ملفات أطفال بعد';
  @override
  String get tapToAddChild => 'اضغط + لإضافة ملف طفل.';
  @override
  String get addChildProfiles => 'إضافة ملفات أطفال جديدة';
  @override
  String get editProfiles => 'تعديل الملفات الموجودة';
  @override
  String get picturePasswords => 'تعيين كلمات مرور الصور';
  @override
  String get configurePreferences => 'تكوين التفضيلات';
  @override
  String get deactivateProfiles => 'تعطيل الملفات';
  @override
  String get childProfileAdded => 'تمت إضافة ملف الطفل';
  @override
  String get childProfileAddFailed => 'فشل إضافة الطفل';
  @override
  String get manageChildProfiles => 'إدارة ملفات الأطفال';
  @override
  String get addEditManageChildren => 'إضافة أو تعديل أو إدارة ملفات أطفالك';

  // ── Reports ──
  @override
  String get reports => 'التقارير';
  @override
  String get reportsAndAnalytics => 'التقارير والتحليلات';
  @override
  String get activityReports => 'تقارير الأنشطة';
  @override
  String get learningProgress => 'تقدم التعلم';
  @override
  String get learningProgressReports => 'تقارير تقدم التعلم';
  @override
  String get trackChildDevelopment => 'تتبع تطور طفلك وإنجازاته';
  @override
  String get skillDevelopment => 'تطوير المهارات';
  @override
  String get behavioralProgress => 'التقدم السلوكي';
  @override
  String get screenTimeReport => 'تقرير وقت الشاشة';
  @override
  String get aiInsights => 'رؤى الذكاء الاصطناعي';
  @override
  String get recentActivities => 'الأنشطة الأخيرة';
  @override
  String get timeSpent => 'الوقت المستغرق';
  @override
  String get completedActivities => 'الأنشطة المكتملة';
  @override
  String get averageScore => 'متوسط الدرجات';
  @override
  String get strengths => 'نقاط القوة';
  @override
  String get areasForImprovement => 'مجالات التحسين';
  @override
  String get screenTime => 'وقت الشاشة';
  @override
  String get week => 'أسبوع';
  @override
  String get month => 'شهر';
  @override
  String get year => 'سنة';
  @override
  String get yearlyProgress => 'التقدم السنوي';
  @override
  String get activityBreakdown => 'تفصيل الأنشطة';
  @override
  String get recentAchievements => 'الإنجازات الأخيرة';
  @override
  String get noChildSelected => 'لم يتم اختيار طفل';
  @override
  String get addChildToViewReports => 'أضف طفلاً لعرض التقارير';
  @override
  String get lessonsCompletedLabel => 'الدروس المكتملة';
  @override
  String get activeDaysLabel => 'أيام النشاط';
  @override
  String get mostUsedContentLabel => 'أكثر نوع محتوى استخدامًا';
  @override
  String get completionRateLabel => 'معدل الإكمال';
  @override
  String get dailyTrendLabel => 'الاتجاه اليومي';
  @override
  String get moodTrendLabel => 'اتجاه الحالة المزاجية';
  @override
  String get currentMoodLabel => 'الحالة المزاجية الحالية';
  @override
  String get recordedSessionsNotice =>
      'تعتمد هذه البيانات على الجلسات المسجلة فعليًا على هذا الجهاز.';
  @override
  String get profileFallbackNotice =>
      'لا تتوفر تفاصيل النشاط بعد، لذلك يعتمد هذا الملخص على إجماليات ملف الطفل المحفوظة.';
  @override
  String get noRecordedActivityYet =>
      'لا توجد جلسات مسجلة لهذا النطاق الزمني بعد.';
  @override
  @override
  String get childProfilesCachedTitle => 'ملفات الأطفال المحفوظة';
  @override
  String get childProfilesCachedRefreshHint => 'حدّث لتحميل أحدث التغييرات.';
  @override
  String get reportUsingSyncedDataTitle => 'عرض بيانات التقرير المتزامنة';
  @override
  String get reportUsingSyncedDataSubtitle =>
      'تم تحديث هذه الرؤى من بيانات حسابك.';
  @override
  String get reportUsingDeviceDataTitle => 'نشاط محفوظ على هذا الجهاز';
  @override
  String get reportUsingDeviceDataSubtitle =>
      'يعتمد هذا التقرير على النشاط المحفوظ على هذا الجهاز.';
  @override
  String get reportPendingSyncSubtitle =>
      'لا يزال بعض نشاط الجهاز بانتظار المزامنة.';
  @override
  String get reportUsingCachedSnapshotTitle => 'بيانات تقرير محفوظة';
  @override
  String get reportUsingCachedSnapshotSubtitle => 'حدّث لتحميل أحدث تقرير.';
  @override
  String get reportUsingLimitedSummaryTitle => 'ملخص أساسي للطفل';
  @override
  String reportLastUpdated(String value) => 'آخر تحديث $value';
  @override
  String reportDurationMinutes(int minutes) => '$minutes د';
  @override
  String get reportMonthlyTrendLabel => 'الاتجاه الشهري';
  @override
  String reportTrendBarTooltip(String date, int count) =>
      'الأنشطة في $date: $count';
  @override
  String aiBuddySessionsCount(int count) => 'المحادثات: $count';
  @override
  String aiBuddyMessagesCount(int count) => 'الرسائل: $count';
  @override
  String aiBuddySafetyCount(int count) => 'تدخلات الأمان: $count';
  @override
  String aiBuddyRetentionDays(int days) => 'تُحفظ الرسائل $days يومًا';
  @override
  String get reportInsightsTitle => 'ماذا تعني هذه النتائج';
  @override
  String get reportInsightsSubtitle => 'رؤى قصيرة وخطوات عملية';
  @override
  String get reportNextStepsTitle => 'الخطوة التالية';
  @override
  String reportInsightNoRecentActivity(String childName) =>
      'لا يوجد نشاط كافٍ مسجل لـ $childName حتى يظهر نمط تعلم واضح بعد.';
  @override
  String reportInsightMomentumStrong(int activeDays, int totalDays) =>
      'كان هناك تعلم في $activeDays من آخر $totalDays أيام. الروتين يبدو ثابتًا.';
  @override
  String reportInsightMomentumNeedsRoutine(int activeDays, int totalDays) =>
      'كان هناك تعلم في $activeDays من آخر $totalDays أيام فقط. روتين أبسط سيساعد على الاستمرارية.';
  @override
  String reportInsightCompletionStrong(int completionPercent) =>
      'اكتمل $completionPercent% من الجلسات. المتابعة حتى النهاية جيدة.';
  @override
  String reportInsightCompletionNeedsSupport(int completionPercent) =>
      'اكتمل $completionPercent% فقط من الجلسات. الأنشطة الأقصر قد تكون أسهل في الإنهاء.';
  @override
  String reportInsightScoreStrong(int scorePercent) =>
      'متوسط النتائج $scorePercent%. مستوى الصعوبة الحالي مناسب غالبًا.';
  @override
  String reportInsightScoreNeedsReview(int scorePercent) =>
      'متوسط النتائج $scorePercent%. مراجعة سريعة قبل المحتوى الجديد قد تساعد.';
  @override
  String reportInsightContentPreference(String contentType) =>
      'يبدو أن $contentType هو النوع الأكثر جذبًا لطفلك حاليًا.';
  @override
  String reportInsightMoodPositive(String mood) =>
      'الحالة المزاجية أثناء التعلم كانت غالبًا $mood.';
  @override
  String reportInsightMoodNeedsCheckIn(String mood) =>
      'الحالة المزاجية تميل إلى $mood مؤخرًا، وقد يؤثر ذلك على التركيز.';
  @override
  String get reportRecommendationStartShortSession =>
      'ابدأوا بجلسة قصيرة واحدة هذا الأسبوع لبناء الزخم.';
  @override
  String get reportRecommendationSetSimpleRoutine =>
      'حدّدوا يومين إلى ثلاثة أيام ثابتة للتعلم واجعلوا الجلسات متوقعة.';
  @override
  String get reportRecommendationChooseShorterActivities =>
      'اختاروا أنشطة أقصر في الجلسة القادمة حتى يصبح الإكمال أسهل.';
  @override
  String get reportRecommendationReviewRecentLessons =>
      'أعيدوا درسًا حديثًا واحدًا قبل الانتقال إلى محتوى جديد.';
  @override
  String reportRecommendationUsePreferredContent(String contentType) =>
      'ابدأوا بـ $contentType ثم أضيفوا نشاطًا مختلفًا واحدًا لتوسيع الممارسة.';
  @override
  String get reportRecommendationCheckMoodBeforeStarting =>
      'تحققوا من المزاج أولاً واجعلوا الجلسة القادمة أخف إذا كانت الطاقة منخفضة.';
  @override
  String get reportRecommendationKeepRoutineAndStretch =>
      'حافظوا على نفس الوتيرة وأضيفوا نشاطًا أصعب قليلًا في المرة القادمة.';
  @override
  String ageLabel(int age) => 'العمر $age';

  // ── Parental Controls ──
  @override
  String get parentalControls => 'الرقابة الأبوية';
  @override
  String get contentRestrictions => 'قيود المحتوى';
  @override
  String get contentRestrictionsAndScreenTime => 'قيود المحتوى ووقت الشاشة';
  @override
  String get manageChildAccess =>
      'إدارة ما يمكن لطفلك الوصول إليه ولكم من الوقت';
  @override
  String get screenTimeLimits => 'حدود وقت الشاشة';
  @override
  String get timeRestrictions => 'قيود الوقت';
  @override
  String get emergencyControls => 'التحكم الطارئ';
  @override
  String get lockAppNow => 'قفل التطبيق الآن';
  @override
  String get dailyLimit => 'الحد اليومي';
  @override
  String get allowedHours => 'الساعات المسموح بها';
  @override
  String get hoursPerDay => 'ساعات في اليوم';
  @override
  String get requireApproval => 'طلب الموافقة';
  @override
  String get bedtime => 'وقت النوم';
  @override
  String get wakeTime => 'وقت الاستيقاظ';
  @override
  String get sleepMode => 'وضع النوم';
  @override
  String get sleepModeMessage =>
      'حان وقت النوم! التطبيق مقفول حتى الصباح. أحلام سعيدة!';
  @override
  String get emergencyLock => 'القفل الطارئ';
  @override
  String get contentFiltering => 'تصفية المحتوى';
  @override
  String get ageAppropriate => 'مناسب للعمر';
  @override
  String get blockContent => 'حظر المحتوى';
  @override
  String get allowContent => 'السماح بالمحتوى';
  @override
  String get timeLimits => 'حدود الوقت';
  @override
  String get smartControl => 'التحكم الذكي';
  @override
  String get aiRecommendations => 'توصيات الذكاء الاصطناعي';

  // ── Settings ──
  @override
  String get settings => 'الإعدادات';
  @override
  String get notifications => 'الإشعارات';
  @override
  String get privacySettings => 'إعدادات الخصوصية';
  @override
  String get dataSharing => 'مشاركة البيانات';
  @override
  String get parentalConsent => 'موافقة ولي الأمر';
  @override
  String get accessibility => 'إمكانية الوصول';
  @override
  String get fontSize => 'حجم الخط';
  @override
  String get contrast => 'التباين';
  @override
  String get language => 'اللغة';
  @override
  String get english => 'English';
  @override
  String get arabic => 'العربية';
  @override
  String get languageEnglishNativeName => 'English';
  @override
  String get languageArabicNativeName =>
      '\u0627\u0644\u0639\u0631\u0628\u064A\u0629';
  @override
  String get theme => 'المظهر';
  @override
  String get mode => 'الوضع';
  @override
  String get systemMode => 'وضع النظام';
  @override
  String get themePalette => 'لوحة الألوان';
  @override
  String get themePaletteHint => 'اختر لوحة ووضعاً يناسب عائلتك.';
  @override
  String get lightMode => 'الوضع الفاتح';
  @override
  String get darkMode => 'الوضع الداكن';
  @override
  String get eyeFriendlyMode => 'الوضع المريح للعين';
  @override
  String get auto => 'تلقائي';
  @override
  String get sound => 'الصوت';
  @override
  String get soundEffects => 'المؤثرات الصوتية';
  @override
  String get backgroundMusic => 'الموسيقى الخلفية';
  @override
  String get voiceGuidance => 'التوجيه الصوتي';
  @override
  String get appSettings => 'إعدادات التطبيق';
  @override
  String get editProfile => 'تعديل الملف الشخصي';
  @override
  String get changeAvatar => 'تغيير الصورة الرمزية';
  @override
  String get resetProgress => 'إعادة تعيين التقدم';
  @override
  String get resetProgressTitle => 'إعادة تعيين التقدم؟';
  @override
  String get resetProgressMessage =>
      'سيؤدي هذا إلى حذف جميع نقاط الخبرة والمستويات والإنجازات. لا يمكن التراجع عن هذا الإجراء.';
  @override
  String get reset => 'إعادة تعيين';
  @override
  String get progressReset => 'تمت إعادة تعيين التقدم';
  @override
  String get profileLabel => 'الملف الشخصي';
  @override
  String get searchSettingsHint => 'ابحث في الإعدادات...';
  @override
  String get appSettingsSection => 'إعدادات التطبيق';
  @override
  String get themes => 'المظاهر';
  @override
  String get lightAndCalm => 'فاتح وهادئ';
  @override
  String get aboutUs => 'من نحن';
  @override
  String get noSettingsFound => 'لا توجد إعدادات';
  @override
  String get selectLanguage => 'اختر اللغة';
  @override
  String languageChanged(String languageName) =>
      'تم تغيير اللغة إلى $languageName';
  @override
  String get englishUs => 'الإنجليزية (الولايات المتحدة)';
  @override
  String get chooseAvatar => 'اختر صورة رمزية';
  @override
  String get avatarSaved => 'تم حفظ الصورة الرمزية';
  @override
  String get pleaseSelectThreePictures => 'يرجى اختيار 3 صور';
  @override
  String get failedToUpdatePicturePassword => 'فشل تحديث كلمة مرور الصور';
  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي';
  @override
  String get changeAvatarFromProfile =>
      'غيّر صورتك الرمزية من شاشة الملف الشخصي';
  @override
  String get nameLabel => 'الاسم';
  @override
  String get enterYourName => 'أدخل اسمك';
  @override
  String get pleaseEnterName => 'يرجى إدخال اسم';
  @override
  String get chooseExactlyThreePictures => 'اختر 3 صور بالضبط';
  @override
  String get darkLight => 'داكن / فاتح';
  @override
  String get chooseCalmColor => 'اختر لوناً هادئاً';
  @override
  String get increaseFontSize => 'تكبير الخط';
  @override
  String get decreaseFontSize => 'تصغير الخط';
  @override
  String get highContrast => 'تباين عالٍ';
  @override
  String get screenReader => 'دعم قارئ الشاشة';
  @override
  String get voiceCommands => 'الأوامر الصوتية';
  @override
  String get switchAccess => 'وصول التبديل';
  @override
  String get clearSelection => 'مسح الاختيار';

  // ── Subscription / Paywall ──
  @override
  String get subscription => 'خطط الوصول';
  @override
  String get freeTrial => 'تجربة مجانية';
  @override
  String get familyPlan => 'الخطة العائلية';
  @override
  String get manageSubscription => 'عرض سجل الشراء';
  @override
  String get paymentMethod => 'طريقة الدفع';
  @override
  String get billingInfo => 'معلومات الفوترة';
  @override
  String get trialEnds => 'تنتهي التجربة';
  @override
  String get subscriptionActive => 'الوصول المميز مفعّل';
  @override
  String get subscriptionExpired => 'تم إيقاف الوصول المميز';
  @override
  String get upgradeNow => 'ترقية الآن';
  @override
  String get premiumFeatures => 'المزايا المميزة';
  @override
  String get planAiInsightsPro => 'رؤى التعلم بالذكاء الاصطناعي';
  @override
  String get planAdvancedReports => 'تقارير التعلم المتقدمة';
  @override
  String get planOfflineDownloads => 'الوصول دون اتصال';
  @override
  String get planSmartControls => 'الرقابة الأبوية الذكية';
  @override
  String get planExclusiveContent => 'محتوى مميز حصري';
  @override
  String get planFeatureInPremium => 'متاح في الخطة المميزة';
  @override
  String get planFree => 'مجاني';
  @override
  String get planBasicReports => 'تقارير التقدم الأساسية';
  @override
  String planChildLimit(int count) => 'إدارة حتى $count أطفال';
  @override
  String get currentPlan => 'الخطة الحالية';
  @override
  String get choosePlan => 'اختر خطتك';
  @override
  String get freePlanChildLimit => 'الخطة المجانية تسمح بطفل واحد';
  @override
  String get childLimitUpgradeNote =>
      'كل حساب يشمل ملفًا واحدًا للطفل. لإضافة المزيد من الأطفال، قم بترقية خطتك.';
  @override
  String get planFamilyPlus => 'عائلي بلس';
  @override
  String get planPremium => 'مميز';
  @override
  String get planUnlimitedChildren => 'أطفال غير محدودين';
  @override
  String get planFamilyDashboard => 'لوحة تحكم العائلة';
  @override
  String get paywallTitle => 'الترقية إلى المميز';
  @override
  String get paywallPrice => '39\$ دفعة واحدة';
  @override
  String get paywallSubscribe => 'ترقية الآن';
  @override
  String get paywallManagePaymentMethods => 'إدارة طرق الدفع';
  @override
  String get paymentMethodsTitle => 'طرق الدفع';
  @override
  String get paymentMethodsEmpty => 'لم تتم إضافة طرق دفع بعد.';
  @override
  String get addPaymentMethod => 'إضافة طريقة دفع';
  @override
  String get removePaymentMethod => 'إزالة';
  @override
  String get openPaymentPortal => 'مساعدة الدفع';
  @override
  String yearsOld(int age) => '$age سنوات';
  @override
  String levelXp(int level, int xp) => 'المستوى $level - $xp نقطة';
  @override
  String get coppaCompliance => 'الامتثال لـ COPPA';
  @override
  String comingSoon(String title) => '$title قادم قريباً';

  // ── Notifications ──
  @override
  String get noNotifications => 'لا توجد إشعارات بعد.';
  @override
  String get markAllRead => 'تحديد الكل كمقروء';
  @override
  String notificationDailyGoal(String name, int activities) =>
      '$name أكمل $activities أنشطة اليوم!';
  @override
  String notificationScreenTime(String name, int hours) =>
      '$name وصل إلى الحد اليومي البالغ $hours ساعات.';
  @override
  String notificationAchievement(String name, String badge) =>
      '$name فتح شارة "$badge"!';
  @override
  String get notificationWeeklyReport => 'تقرير تقدم طفلك لهذا الأسبوع متاح.';
  @override
  String notificationMilestone(String name, int count) =>
      '$name أكمل $count نشاطاً!';
  @override
  String notificationRecommendation(String name) =>
      'محتوى تعليمي جديد متاح لـ $name بناءً على اهتماماته.';
  @override
  String notificationLessonCompleted(String name, String lessonTitle) =>
      '$name أكمل درس "$lessonTitle".';
  @override
  String notificationStreakReached(String name, int streakDays) =>
      '$name حقق سلسلة تعلم لمدة $streakDays أيام.';
  @override
  String notificationInactive(String name, int days) =>
      '$name لم يستخدم التطبيق منذ $days أيام.';
  @override
  String get hoursAgo => 'ساعات مضت';
  @override
  String get daysAgo => 'أيام مضت';
  @override
  String get justNow => 'الآن';

  // ── Safety / Privacy ──
  @override
  String get safety => 'الأمان';
  @override
  String get safetyDashboard => 'لوحة الأمان';
  @override
  String get safetyDashboardSubtitle =>
      'الرقابة الأبوية والخصوصية والتنبيهات والدعم في شاشة واحدة.';
  @override
  String get privacy => 'الخصوصية';
  @override
  String get childProtection => 'حماية الطفل';
  @override
  String get dataSecurity => 'أمان البيانات';
  @override
  String get parentalConsentRequired => 'موافقة ولي الأمر مطلوبة';
  @override
  String get minimalDataCollection => 'جمع بيانات محدود';
  @override
  String get encryptedStorage => 'تخزين مشفر';

  // ── Help / Support ──
  @override
  String get help => 'المساعدة';
  @override
  String get support => 'الدعم';
  @override
  String get faq => 'الأسئلة الشائعة';
  @override
  String get tutorial => 'الدليل التعليمي';
  @override
  String get walkthrough => 'الجولة التعريفية';
  @override
  String get feedback => 'التغذية الراجعة';
  @override
  String get helpFaq => 'المساعدة والأسئلة الشائعة';
  @override
  String get contactUs => 'اتصل بنا';
  @override
  String get about => 'حول';
  @override
  String get logout => 'تسجيل الخروج';
  @override
  String get accountSection => 'الحساب';
  @override
  String get familySection => 'العائلة';
  @override
  String get preferencesSection => 'التفضيلات';
  @override
  String get supportSection => 'الدعم';
  @override
  String get legalSection => 'قانوني';
  @override
  String get searchFaqsHint => 'ابحث في الأسئلة الشائعة...';
  @override
  String get noFaqFound => 'لا توجد أسئلة شائعة';
  @override
  String get contactUsSubtitle => 'نحن هنا للمساعدة';
  @override
  String get contactEmailLabel => 'البريد الإلكتروني';
  @override
  String get contactEmailValue => 'kinderworld.app@gmail.com';
  @override
  String get contactHoursLabel => 'ساعات العمل';
  @override
  String get contactHoursValue => 'الاثنين - الجمعة، 9 ص - 6 م';
  @override
  String get sendMessageTitle => 'أرسل رسالة';
  @override
  String get supportCategoryLabel => 'تصنيف التذكرة';
  @override
  String get supportCategoryLoginIssue => 'مشكلة تسجيل دخول';
  @override
  String get supportCategoryBillingIssue => 'مشكلة فوترة';
  @override
  String get supportCategoryChildContentIssue => 'مشكلة في محتوى الطفل';
  @override
  String get supportCategoryTechnicalIssue => 'مشكلة تقنية';
  @override
  String get supportCategoryGeneralInquiry => 'استفسار عام';
  @override
  String get messageHint => 'اكتب رسالتك هنا...';
  @override
  String get sendMessage => 'إرسال الرسالة';
  @override
  String get messageSent => 'تم إرسال رسالتك بنجاح!';
  @override
  String get supportTicketHistoryTitle => 'سجل تذاكر الدعم';
  @override
  String get supportTicketHistorySubtitle =>
      'تابع التحديثات وردود فريق الدعم وحالة كل تذكرة.';
  @override
  String get supportTicketNoHistory => 'لم ترسل أي تذاكر دعم بعد.';
  @override
  String get supportStatusOpen => 'مفتوحة';
  @override
  String get supportStatusInProgress => 'قيد المعالجة';
  @override
  String get supportStatusResolved => 'تم حلها';
  @override
  String get supportStatusClosed => 'مغلقة';
  @override
  String get supportReplyLabel => 'أضف متابعة';
  @override
  String get supportReplyHint => 'أضف أي تفاصيل إضافية تساعد فريق الدعم.';
  @override
  String get supportReplyAction => 'إرسال المتابعة';
  @override
  String get supportReplySentSuccess => 'تم إرسال المتابعة بنجاح.';
  @override
  String get supportAgentLabel => 'فريق الدعم';
  @override
  String get youLabel => 'أنت';

  // ── System / Maintenance ──
  @override
  String get maintenanceMode => 'التطبيق تحت الصيانة';
  @override
  String get updateRequired => 'تحديث مطلوب';
  @override
  String get syncData => 'جاري مزامنة البيانات...';
  @override
  String get dataSyncComplete => 'اكتملت مزامنة البيانات';
  @override
  String get sessionExpired => 'انتهت الجلسة';
  @override
  String get logoutConfirm => 'هل أنت متأكد من تسجيل الخروج؟';
  @override
  String get exitConfirm => 'هل أنت متأكد من الخروج؟';
  @override
  String get deleteConfirm => 'هل أنت متأكد من الحذف؟';

  // ── Validation ──
  @override
  String get passwordTooShort => 'يجب أن تكون كلمة المرور 6 أحرف على الأقل';
  @override
  String get passwordsDontMatch => 'كلمتا المرور غير متطابقتين';
  @override
  String get invalidAge => 'يرجى إدخال عمر صحيح (5-12)';
  @override
  String get selectAvatar => 'يرجى اختيار صورة رمزية';
  @override
  String get incorrectPicturePassword =>
      'كلمة مرور الصور غير صحيحة. يرجى المحاولة مرة أخرى.';
  @override
  String get nameTooShort => 'يجب أن يكون الاسم حرفين على الأقل';
  @override
  String get pleaseEnterRealName => 'يرجى إدخال اسم حقيقي';

  // ── Welcome / Onboarding ──
  @override
  String get welcomeTitle => 'مرحباً بك في عالم كيندر!';
  @override
  String get welcomeSubtitle => 'بيئة تعلم آمنة وممتعة للأطفال';
  @override
  String get chooseLanguageTitle => 'اختر لغتك';
  @override
  String get chooseLanguageSubtitle => 'اختر لغتك المفضلة';
  @override
  String get languageEnglishShort => 'EN';
  @override
  String get languageArabicShort => 'AR';
  @override
  String get educational => 'تعليمي';
  @override
  String get funGames => 'ألعاب ممتعة';
  @override
  String get aiPowered => 'مدعوم بالذكاء الاصطناعي';
  @override
  String get safe => 'آمن';
  @override
  String get getStarted => 'ابدأ الآن';
  @override
  String get coppaGdprNote => 'متوافق مع COPPA و GDPR - آمن للأطفال';
  @override
  String get onboardingLearn => 'تعلّم';
  @override
  String get onboardingPlay => 'العب';
  @override
  String get onboardingGrow => 'انمو';
  @override
  String get onboardingLearnSubtitle => 'محتوى تعليمي مخصص لطفلك';
  @override
  String get onboardingLearnDescription =>
      'اكتشف دروساً تفاعلية في الرياضيات والعلوم والقراءة والمزيد. كل نشاط مصمم لجعل التعلم ممتعاً وجذاباً.';
  @override
  String get onboardingPlaySubtitle => 'ألعاب ممتعة تطور المهارات';
  @override
  String get onboardingPlayDescription =>
      'استمتع بالألعاب التعليمية والألغاز والأنشطة الإبداعية التي تساعد طفلك على النمو مع الاستمتاع.';
  @override
  String get onboardingGrowSubtitle => 'تعلم مخصص بالذكاء الاصطناعي';
  @override
  String get onboardingGrowDescription =>
      'يتكيف مساعدنا الذكي مع أسلوب تعلم طفلك ويقدم توصيات مخصصة للنمو الأمثل.';
  @override
  String get interactiveLessons => 'دروس تفاعلية';
  @override
  String get interactiveLessonsDesc => 'محتوى تعليمي جذاب ومخصص';
  @override
  String get learnThroughPlay => 'التعلم من خلال اللعب';
  @override
  String get learnThroughPlayDesc => 'ألعاب ممتعة تطور المهارات';
  @override
  String get personalizedForChild => 'مخصص لطفلك';
  @override
  String get personalizedForChildDesc => 'تجربة تعلم مكيّفة مع احتياجات طفلك';
  @override
  String get coppaGdprCompliant => 'متوافق مع COPPA و GDPR';
  @override
  String get coppaGdprCompliantDesc => 'آمن وخاضع للرقابة الأبوية';

  // ── About ──
  @override
  String get kinderWorldAppTitle => 'تطبيق عالم كيندر';
  @override
  String get aboutAppName => 'عالم كيندر';
  @override
  String appVersionLabel(String version) => 'الإصدار $version';
  @override
  String get aboutAppDescription =>
      'عالم كيندر هو تطبيق ممتع وتعليمي مصمم لمساعدة الأطفال على التعلم من خلال اللعب. نركز على الأنشطة السلوكية والتعليمية والمهارية لتوفير تجربة تعلم شاملة.';
  @override
  String get aboutDescription =>
      'عالم كيندر هو تطبيق ممتع وتعليمي مصمم لمساعدة الأطفال على التعلم من خلال اللعب.';
  @override
  String lastUpdated(String date) => 'آخر تحديث: $date';

  // ── Privacy ──
  @override
  String privacyLastUpdated(String date) => 'آخر تحديث: $date';
  @override
  String get privacyIntroTitle => '1. المقدمة';
  @override
  String get privacyIntroBody =>
      'نحترم خصوصيتك ونلتزم بحمايتها من خلال امتثالنا لهذه السياسة.';
  @override
  String get privacyDataCollectionTitle => '2. جمع البيانات';
  @override
  String get privacyDataCollectionBody =>
      'نجمع المعلومات لتقديم خدمات أفضل لجميع مستخدمينا. يشمل ذلك التفاصيل الشخصية مثل الاسم والصورة الرمزية، وبيانات الاستخدام لتتبع التقدم.';
  @override
  String get privacySecurityTitle => '3. الأمان';
  @override
  String get privacySecurityBody =>
      'نطبق مجموعة متنوعة من التدابير الأمنية للحفاظ على سلامة معلوماتك الشخصية.';

  // ── Parent Profile / Settings ──
  @override
  String get parentProfile => 'الملف الشخصي';
  @override
  String get parentChangePassword => 'تغيير كلمة المرور';
  @override
  String get parentTheme => 'المظهر';
  @override
  String get changePassword => 'تغيير كلمة المرور';
  @override
  String get currentPassword => 'كلمة المرور الحالية';
  @override
  String get newPassword => 'كلمة المرور الجديدة';
  @override
  String get confirmNewPassword => 'تأكيد كلمة المرور الجديدة';
  @override
  String get passwordChanged => 'تم تغيير كلمة المرور بنجاح';
  @override
  String get passwordChangeFailed => 'فشل تغيير كلمة المرور';
  @override
  String get currentPasswordRequired => 'يرجى إدخال كلمة المرور الحالية';
  @override
  String get newPasswordRequired => 'يرجى إدخال كلمة المرور الجديدة';
  @override
  String get confirmNewPasswordRequired => 'يرجى تأكيد كلمة المرور الجديدة';

  // ── Forgot Password ──
  @override
  String get forgotPasswordTitle => 'نسيت كلمة المرور';
  @override
  String get forgotPasswordSubtitle =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابط إعادة التعيين';
  @override
  String get sendResetLink => 'إرسال رابط الإعادة';
  @override
  String get resetLinkSent =>
      'تم إرسال رابط إعادة التعيين إلى بريدك الإلكتروني';
  @override
  String get backToLogin => 'العودة إلى تسجيل الدخول';
  @override
  String get verifyEmailTitle => 'تأكيد البريد الإلكتروني';
  @override
  String get verifyEmailInstruction =>
      'أدخل الرمز المكوّن من 6 أرقام الذي أرسلناه إلى بريدك.';
  @override
  String get verifyEmailActivationNote => 'يُفعَّل حسابك بعد تأكيد الرمز.';
  @override
  String get verificationCodeLabel => 'رمز التحقق';
  @override
  String get verificationCodeSixDigits => 'أدخل الرمز المكوّن من 6 أرقام';
  @override
  String get emailVerifiedSuccess => 'تم تأكيد البريد الإلكتروني.';
  @override
  String get resendCode => 'إعادة إرسال الرمز';
  @override
  String resendCodeIn(int seconds) => 'إعادة الإرسال بعد $seconds ث';
  @override
  String get childForgotPasswordTitle => 'نسيت كلمة المرور';
  @override
  String get childForgotPasswordSubtitle =>
      'اطلب من والديك مساعدتك في إعادة تعيين كلمة المرور';
  @override
  String get askParentForHelp => 'اطلب المساعدة من ولي الأمر';

  // ── Create Child Profile ──
  @override
  String get createChildProfile => 'إنشاء ملف الطفل';
  @override
  String get childNameLabel => 'اسم الطفل';
  @override
  String get childNameHint => 'أدخل اسم طفلك';
  @override
  String get childNameRequired => 'يرجى إدخال اسم الطفل';
  @override
  String get childAgeLabel => 'عمر الطفل';
  @override
  String get childAgeHint => 'أدخل عمر طفلك (5-12)';
  @override
  String get childAgeRequired => 'يرجى إدخال عمر الطفل';
  @override
  String get selectAvatarLabel => 'اختر صورة رمزية';
  @override
  String get setPicturePassword => 'تعيين كلمة مرور الصور';
  @override
  String get createProfile => 'إنشاء الملف';

  // ── No Internet ──
  @override
  String get checkYourConnection => 'نصائح سريعة';

  @override
  String get checkWifiConnection => 'تحقق من شبكة Wi-Fi أو بيانات الجوال';

  @override
  String get checkMobileData => 'أوقف وضع الطيران ثم أعد تشغيله';

  @override
  String get restartRouter => 'أعد تشغيل الراوتر إذا كنت على Wi-Fi';

  @override
  String get noInternetDescription =>
      'يبدو أنك غير متصل بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
  @override
  String get availableOffline => 'متاح بدون إنترنت';
  @override
  String get offlineDownloadedLessons => 'الدروس المحملة';
  @override
  String get offlineSavedGames => 'الألعاب المحفوظة';
  @override
  String get offlineStories => 'القصص';
  @override
  String get offlineProgressTracking => 'تتبع التقدم';

  @override
  String get localContentLabel => 'محتوى محلي';

  @override
  String get localContentSubtitle =>
      'هذا القسم يستخدم محتوى محلي حتى يتم نشر المحتوى عبر الإنترنت.';
  @override
  String get checkingConnection => 'جاري التحقق من الاتصال...';
  @override
  String get stillNoConnection => 'لا يزال لا يوجد اتصال';
  @override
  String get tryAgain => 'حاول مرة أخرى';
  @override
  String get continueOffline => 'المتابعة بدون إنترنت';

  // ── Data Sync ──
  @override
  String get dataSyncTitle => 'مزامنة البيانات';
  @override
  String get syncReady => 'جاهز للمزامنة';
  @override
  String get offlineSyncHint => 'ستتم مزامنة بعض الإجراءات عند عودة الاتصال.';
  @override
  String get syncInProgress => 'جارٍ مزامنة أحدث التغييرات';
  @override
  String get syncStarting => 'جاري بدء المزامنة...';
  @override
  String get syncingChildProfiles => 'جاري مزامنة ملفات الأطفال...';
  @override
  String get syncingProgressData => 'جاري مزامنة بيانات التقدم...';
  @override
  String get syncingActivities => 'جاري مزامنة الأنشطة...';
  @override
  String get syncFinalizing => 'جاري الانتهاء من المزامنة...';
  @override
  String get syncCompleted => 'اكتملت المزامنة';
  @override
  String get syncNow => 'مزامنة الآن';
  @override
  String get syncChildProfilesLabel => 'ملفات الأطفال';
  @override
  String get syncProgressDataLabel => 'بيانات التقدم';
  @override
  String get syncSettingsLabel => 'الإعدادات';
  @override
  String get syncLastSyncLabel => 'آخر مزامنة';
  @override
  String get syncedLabel => 'تمت المزامنة';
  @override
  String syncedCount(int count) => 'تمت مزامنة $count عنصر';
  @override
  String activitiesCount(int count) => '$count نشاط';

  // ── Error Screen ──
  @override
  String get errorTitle => 'حدث خطأ';
  @override
  String get errorDetailsLabel => 'تفاصيل الخطأ';
  @override
  String get goBack => 'العودة';
  @override
  String get reportIssue => 'الإبلاغ عن مشكلة';
  @override
  String get errorReported => 'تم الإبلاغ عن الخطأ';

  // ── Legal ──
  @override
  String get legalTitle => 'قانوني';
  @override
  String get legalTermsTitle => 'شروط الخدمة';
  @override
  String get legalPrivacyTitle => 'سياسة الخصوصية';
  @override
  String get legalCoppaTitle => 'امتثال COPPA';
  @override
  String get legalNoContent => 'لا يوجد محتوى';
  @override
  String get legalTermsPlaceholder =>
      'لم يتم نشر هذا المحتوى بعد. يرجى المحاولة لاحقًا.';
  @override
  String get legalPrivacyPlaceholder =>
      'لم يتم نشر هذا المحتوى بعد. يرجى المحاولة لاحقًا.';
  @override
  String get legalCoppaPlaceholder =>
      'لم يتم نشر هذا المحتوى بعد. يرجى المحاولة لاحقًا.';
  @override
  String get legalPlaceholder =>
      'لم يتم نشر هذا المحتوى بعد. يرجى المحاولة لاحقًا.';

  // ── Maintenance ──
  @override
  String get maintenanceTitle => 'نحن نُحسّن الأمور!';
  @override
  String get maintenanceDescription =>
      'عالم كيندر يخضع حالياً للصيانة المجدولة. سنعود قريباً بتجربة أفضل!';
  @override
  String get maintenanceEtaTitle => 'الوقت المتوقع للعودة';
  @override
  String get maintenanceEtaDuration => 'حوالي 2 ساعة';
  @override
  String get maintenanceEtaWindow => '10:00 ص - 12:00 م بتوقيت UTC';
  @override
  String get maintenanceWhatsComing => 'ما الجديد القادم';
  @override
  String get maintenanceFeatureAi => 'ميزات الذكاء الاصطناعي المحسّنة';
  @override
  String get maintenanceFeatureGames => 'ألعاب تعليمية جديدة';
  @override
  String get maintenanceFeatureSafety => 'أدوات أمان محسّنة';
  @override
  String get maintenanceFeaturePerformance => 'تحسينات الأداء';
  @override
  String get maintenanceFollowUs => 'تابعنا للحصول على التحديثات';

  // ── Help Support ──
  @override
  String get helpSupportTitle => 'المساعدة والدعم';
  @override
  String openingLink(String target) => 'جاري فتح $target...';

  // ── Parent PIN ──
  @override
  String get parentPinTitle => 'منطقة ولي الأمر';
  @override
  String get parentPinSubtitle => 'أدخل رمز PIN للوصول إلى إعدادات ولي الأمر';
  @override
  String get parentPinHint => 'أدخل رمز PIN المكون من 4 أرقام';
  @override
  String get parentPinError => 'رمز PIN غير صحيح. يرجى المحاولة مرة أخرى.';
  @override
  String get parentPinSuccess => 'تم التحقق بنجاح';
  @override
  String get parentPinVerify => 'تحقق';
  @override
  String get parentPinForgot => 'نسيت رمز PIN؟';
  @override
  String get parentPinCreateTitle => 'إنشاء رمز PIN لولي الأمر';
  @override
  String get parentPinCreateSubtitle =>
      'أنشئ رمز PIN مكونًا من 4 أرقام لحماية الشاشات الحساسة.';
  @override
  String get parentPinConfirmSubtitle => 'أعد إدخال نفس الرمز لتأكيده.';
  @override
  String get parentPinChangeTitle => 'تغيير رمز PIN لولي الأمر';
  @override
  String get parentPinEnterCurrent => 'أدخل رمز PIN الحالي المكون من 4 أرقام.';
  @override
  String get parentPinEnterNew => 'أدخل رمز PIN الجديد المكون من 4 أرقام.';
  @override
  String get parentPinConfirmNew => 'أكد رمز PIN الجديد.';
  @override
  String get parentPinCreatedSuccess => 'تم إنشاء رمز PIN بنجاح';
  @override
  String get parentPinChangedSuccess => 'تم تغيير رمز PIN بنجاح';
  @override
  String get parentPinResetRequested =>
      'تم إنشاء طلب دعم لإعادة تعيين رمز PIN.';
  @override
  String parentPinLockedUntil(String time) =>
      'تم قفل رمز PIN مؤقتًا. حاول مرة أخرى بعد $time.';
  @override
  String get manageParentPin => 'رمز PIN لولي الأمر';
  @override
  String get manageParentPinSubtitle =>
      'أنشئ أو غيّر رمز PIN المستخدم لحماية الشاشات الحساسة.';

  // ── Child Header ──
  @override
  String get childHeaderGreeting => 'مرحباً';
  @override
  String get childHeaderSubtitle => 'ماذا تريد أن تتعلم اليوم؟';
  @override
  String levelLabel(int level) => 'المستوى $level';

  // ── Learn Screen ──
  @override
  String get searchPages => 'ابحث عن الصفحات...';
  @override
  String get letsExploreAndLearn => 'هيا نستكشف ونتعلم!';
  @override
  String get noPagesFound => 'لا توجد صفحات';
  @override
  String get categoryBehavioral => 'السلوكي';
  @override
  String get categoryEducational => 'التعليمي';
  @override
  String get categorySkillful => 'المهاري';
  @override
  String get categoryEntertaining => 'الترفيهي';
  @override
  String get foundSomethingFun => 'وجدنا شيئاً ممتعاً لك!';
  @override
  String get letsPracticeKindness => 'لنتمرّن على اللطف!';
  @override
  String get letsTryNewSkill => 'لنجرّب مهارة جديدة!';
  @override
  String get letsCreateSomethingFun => 'لنصنع شيئاً ممتعاً!';
  @override
  String get searchActivities => 'ابحث عن الأنشطة...';
  @override
  String get noActivitiesFound => 'لا توجد أنشطة';
  @override
  String get watchNow => 'شاهد الآن';
  @override
  String get letsCreate => 'لنبدع!';
  @override
  String followStepsInVideo(String title) => 'اتبع الخطوات في فيديو $title';
  @override
  String get imDone => 'أنهيت!';
  @override
  String get letsLearnSomethingNew => 'لنتعلم شيئاً جديداً!';
  @override
  String get searchLessons => 'ابحث عن الدروس...';
  @override
  String get noLessonsFound => 'لا توجد دروس';
  @override
  String get readyForFunQuiz => 'مستعد لاختبار ممتع؟';
  @override
  String get playQuizToEarnStars => 'العب الاختبار لتحصل على النجوم!';
  @override
  String get startQuiz => 'ابدأ الاختبار';
  @override
  String get quizTime => 'وقت الاختبار';
  @override
  String get youCompletedQuiz => 'أكملت الاختبار!';
  @override
  String get awesome => 'رائع!';
  @override
  String get nextQuestion => 'السؤال التالي';
  @override
  String get lessonFinish => 'إنهاء الدرس';
  @override
  String questionOf(int current, int total) => 'السؤال $current من $total';

  // ── Coloring ──
  @override
  String get coloringTitle => 'التلوين';
  @override
  String get all => 'الكل';
  @override
  String get noColoringPages => 'لا توجد صفحات تلوين';
  @override
  String get tapToColor => 'اضغط للتلوين';
  @override
  String coloringPageN(int n) => 'صفحة التلوين $n';
  @override
  String get coloringPagesTab => 'صفحات التلوين';
  @override
  String get coloringVideosTab => 'الفيديوهات';
  @override
  String get noColoringVideos => 'لا توجد فيديوهات تلوين بعد';

  // ── Subject ──
  @override
  String get availableLessons => 'الدروس المتاحة';
  @override
  String get learningMapTitle => 'خريطة التعلّم';
  @override
  String get learningMapSubtitle => 'امشِ في الطريق درسًا بعد درس';
  @override
  String get learningMapOpen => 'افتح الخريطة';
  @override
  String lessonDurationMin(int minutes) => '$minutes دقيقة';

  // ── Theme Mode Toggle ──
  @override
  String get darkLabel => 'داكن';
  @override
  String get lightLabel => 'فاتح';

  // ── Extra ──
  @override
  String get freePlan => 'مجاني';
  @override
  String get freePlanPrice => '0\$ / شهر';
  @override
  String get familyPlanLabel => 'العائلة';
  @override
  String get familyPlanPrice => '10\$ / شهر';
  @override
  String get parentAccount => 'حساب ولي الأمر';
  @override
  String get personalInformation => 'المعلومات الشخصية';
  @override
  String get securitySection => 'الأمان';
  @override
  String get noActiveAlerts => 'لا توجد تنبيهات نشطة';
  @override
  String get joinKinderWorld => 'انضم إلى عالم كيندر';
  @override
  String get passwordVeryStrong => 'قوية جدًا';
  @override
  String get accountCreatedWelcome =>
      'تم إنشاء الحساب! أهلاً بك في عالم كيندر.';
  @override
  String get aboutFallbackText =>
      'يساعد عالم كيندر أولياء الأمور على توجيه التعلّم في بيئة آمنة.';
  @override
  String get aboutSubtitle => 'الإصدار والتراخيص وحقوق النشر';
  @override
  String get activityRespectSharing => 'الاحترام والمشاركة';
  @override
  String get additionalResources => 'موارد إضافية';
  @override
  String get adminAccessDenied => 'تم رفض الوصول';
  @override
  String adminAdminsActionFailedMessage(String reason) =>
      'فشلت العملية: $reason';
  @override
  String get adminSubscriptionsStatusPastDue => 'متأخر في الدفع';
  @override
  String get adminSubscriptionsStatusCanceled => 'ملغي';
  @override
  String get adminSubscriptionsStatusExpired => 'منتهي';
  @override
  String get adminSubscriptionsStatusPending => 'بانتظار التفعيل';
  @override
  String get adminSubscriptionsStartedAt => 'بدأ في';
  @override
  String get adminSubscriptionsRenewsOn => 'يتجدد في';
  @override
  String get adminSubscriptionsEndsOn => 'ينتهي في';
  @override
  String get adminSubscriptionsLastPayment => 'آخر دفعة';
  @override
  String get adminSubscriptionsProvider => 'الدفع عبر';
  @override
  String get adminSubscriptionsMemberSince => 'مشترك منذ';
  @override
  String get adminSubscriptionsProviderInternal => 'التطبيق';
  @override
  String get adminSubscriptionsByAdmin => 'بواسطة مسؤول';
  @override
  String get adminSubscriptionsPaymentSucceeded => 'تم الدفع';
  @override
  String get adminSubscriptionsPaymentFailed => 'فشل الدفع';
  @override
  String get adminSubscriptionsPaymentPending => 'قيد الانتظار';
  @override
  String get adminSubscriptionsPaymentActionRequired => 'يحتاج إجراء';
  @override
  String get adminSubscriptionsPaymentNone => 'لا توجد مدفوعات';
  @override
  String get adminSubscriptionsEventRenewed => 'تجديد';
  @override
  String get adminSubscriptionsEventPlanChanged => 'تغيير الخطة';
  @override
  String get adminSubscriptionsEventSubscribed => 'اشتراك جديد';
  @override
  String get adminSubscriptionsEventPaymentFailed => 'فشل الدفع';
  @override
  String get adminSubscriptionsEventRefunded => 'استرداد';
  @override
  String get adminSubscriptionsEventRefundFailed => 'فشل الاسترداد';
  @override
  String get adminSubscriptionsEventOther => 'تحديث على الاشتراك';
  @override
  String get adminSubscriptionsCharge => 'دفعة';
  @override
  String get adminSubscriptionsHistoryEvents => 'نشاط الاشتراك';
  @override
  String get adminSubscriptionsHistoryBilling => 'الفواتير';
  @override
  String get adminSubscriptionsHistoryAttempts => 'محاولات الدفع';
  @override
  String get adminSubscriptionsHistoryEmpty => 'لا يوجد نشاط مالي بعد.';
  @override
  String get adminSubscriptionsFeatureBasicReports => 'التقارير الأساسية';
  @override
  String get adminSubscriptionsFeatureNotifications => 'الإشعارات';
  @override
  String get adminSubscriptionsFeatureParentalControls => 'الرقابة الأبوية';
  @override
  String get adminSubscriptionsFeatureAdvancedReports => 'التقارير المتقدمة';
  @override
  String get adminSubscriptionsFeatureAiInsights => 'رؤى الذكاء الاصطناعي';
  @override
  String get adminSubscriptionsFeatureSmartNotifications => 'الإشعارات الذكية';
  @override
  String get adminSubscriptionsFeatureOffline => 'التحميل بدون إنترنت';
  @override
  String get adminSubscriptionsFeatureUnlimitedChildren => 'أطفال بلا حد';
  @override
  String get adminSubscriptionsFeatureFamilyDashboard => 'لوحة العائلة';
  @override
  String get adminSubscriptionsFeaturePrioritySupport => 'دعم بأولوية';
  @override
  String adminSubscriptionsChildrenCount(int count) => switch (count) {
        1 => 'طفل واحد',
        2 => 'طفلان',
        > 10 => '$count طفلًا',
        _ => '$count أطفال',
      };
  @override
  String get adminAdminsAssignRoleAction => 'تعيين دور';
  @override
  String get adminAdminsAssignRoleTitle => 'تعيين دور';
  @override
  String get adminAdminsCreateAction => 'إنشاء مسؤول';
  @override
  String get adminAdminsCreateRoleAction => 'إنشاء دور';
  @override
  String get adminAdminsCreateRoleTitle => 'إنشاء دور';
  @override
  String get adminAdminsCreateTitle => 'إنشاء مسؤول';
  @override
  String get adminAdminsCreatedMessage => 'تم إنشاء حساب المسؤول بنجاح';
  @override
  String get adminAdminsCurrentAdminHint =>
      'حساب المسؤول الخاص بك محمي من التعطيل الذاتي وإزالة الأدوار من نفسك.';
  @override
  String get adminAdminsDisableAction => 'تعطيل';
  @override
  String get adminAdminsDisableConfirm => 'هل تريد تعطيل حساب هذا المسؤول؟';
  @override
  String get adminAdminsDisableTitle => 'تعطيل المسؤول';
  @override
  String get adminAdminsDisabledMessage => 'تم تعطيل حساب المسؤول بنجاح';
  @override
  String get adminAdminsEditAction => 'تعديل المسؤول';
  @override
  String get adminAdminsAllPermissions => 'كل الصلاحيات';
  @override
  String get adminAdminsNoRoles => 'لا يوجد دور بعد';
  @override
  String get adminAdminsNoPermissions => 'لا توجد صلاحيات بعد';
  @override
  String get adminAdminsNoItems => 'لا يوجد مسؤولون مطابقون للبحث';
  @override
  String get adminAdminsYou => 'أنت';
  @override
  String get adminAdminsAddedOn => 'تاريخ الإضافة';
  @override
  String get adminAdminsUpdatedOn => 'آخر تعديل';
  @override
  String? adminPermissionArea(String area) => switch (area) {
        'content' => 'المحتوى',
        'users' => 'المستخدمون',
        'children' => 'الأطفال',
        'reports' => 'التقارير',
        'analytics' => 'التحليلات',
        'support' => 'الدعم',
        'subscription' => 'الاشتراكات',
        'settings' => 'الإعدادات',
        'diagnostics' => 'حالة النظام',
        'audit' => 'سجل التدقيق',
        'admins' => 'المسؤولون',
        _ => null,
      };
  @override
  String? adminPermissionAction(String action) => switch (action) {
        'view' => 'عرض',
        'create' => 'إضافة',
        'edit' => 'تعديل',
        'delete' => 'حذف',
        'publish' => 'نشر',
        'ban' => 'حظر وفك الحظر',
        'reply' => 'الرد',
        'close' => 'إغلاق',
        'override' => 'تغيير الخطة',
        'manage' => 'إدارة',
        _ => null,
      };
  @override
  String? adminRoleDescription(String role) => switch (role) {
        'super_admin' => 'صلاحية كاملة على كل شيء',
        'content_admin' => 'يضيف المحتوى ويعدّله وينشره',
        'support_admin' => 'يرد على تذاكر الدعم',
        'analytics_admin' => 'يطّلع على التحليلات وسجل التدقيق',
        'finance_admin' => 'يتابع الاشتراكات',
        _ => null,
      };
  @override
  String adminAdminsPermissionsPicked(int picked, int total) =>
      'مفعّل $picked من $total';
  @override
  String get adminAdminsEditRoleAction => 'تعديل الدور';
  @override
  String get adminAdminsEditRoleTitle => 'تعديل الدور';
  @override
  String get adminAdminsEditTitle => 'تعديل المسؤول';
  @override
  String get adminAdminsEmailField => 'البريد الإلكتروني';
  @override
  String get adminAdminsEnableAction => 'تفعيل';
  @override
  String get adminAdminsEnableConfirm => 'هل تريد تفعيل حساب هذا المسؤول؟';
  @override
  String get adminAdminsEnableTitle => 'تفعيل المسؤول';
  @override
  String get adminAdminsEnabledMessage => 'تم تفعيل حساب المسؤول بنجاح';
  @override
  String get adminAdminsIdLabel => 'المعرّف';
  @override
  String get adminAdminsInitialRolesLabel => 'الأدوار المبدئية';
  @override
  String get adminAdminsNameField => 'الاسم';
  @override
  String get adminAdminsNoRoleSelection => 'اختر دورًا لتعديل الصلاحيات';
  @override
  String get adminAdminsNoSelection => 'اختر حساب مسؤول لعرض التفاصيل';
  @override
  String get adminAdminsPasswordField => 'كلمة المرور';
  @override
  String get adminAdminsPasswordHelper =>
      'اتركه فارغًا للإبقاء على كلمة المرور الحالية';
  @override
  String get adminAdminsPermissionsSection => 'الصلاحيات';
  @override
  String get adminAdminsPermissionsUpdatedMessage =>
      'تم تحديث صلاحيات الدور بنجاح';
  @override
  String get adminAdminsRemoveRoleAction => 'إزالة الدور';
  @override
  String get adminAdminsRemoveRoleTitle => 'إزالة الدور';
  @override
  String get adminAdminsRoleAssignedMessage => 'تم تعيين الدور بنجاح';
  @override
  String get adminAdminsRoleCreatedMessage => 'تم إنشاء الدور بنجاح';
  @override
  String get adminAdminsRoleDescriptionField => 'وصف الدور';
  @override
  String get adminAdminsRoleNameField => 'اسم الدور';
  @override
  String get adminAdminsRoleRemovedMessage => 'تمت إزالة الدور بنجاح';
  @override
  String get adminAdminsRoleUpdatedMessage => 'تم تحديث الدور بنجاح';
  @override
  String get adminAdminsRolesSection => 'الأدوار المعيّنة';
  @override
  String get adminAdminsRolesTab => 'الأدوار والصلاحيات';
  @override
  String get adminAdminsSavePermissionsAction => 'حفظ الصلاحيات';
  @override
  String get adminAdminsSearchLabel => 'البحث عن المسؤولين';
  @override
  String get adminAdminsStatusFilter => 'الحالة';
  @override
  String get adminAdminsSubtitle =>
      'إدارة حسابات المسؤولين وتعيين الأدوار وربط الصلاحيات.';
  @override
  String get adminAdminsTitle => 'إدارة المسؤولين';
  @override
  String get adminAdminsUpdatedMessage => 'تم تحديث حساب المسؤول بنجاح';
  @override
  String get adminAdminsUsersTab => 'المسؤولون';
  @override
  String get adminAnalyticsActiveChildren => 'الأطفال النشطون';
  @override
  String get adminAnalyticsActivities => 'الأنشطة';
  @override
  String get adminAnalyticsActivitiesToday => 'أنشطة اليوم';
  @override
  String get adminAnalyticsFreeSubscriptions => 'الاشتراكات المجانية';
  @override
  String get adminAnalyticsNewChildren => 'الأطفال';
  @override
  String get adminAnalyticsNewUsers => 'المستخدمون';
  @override
  String get adminAnalyticsNoData => 'لا توجد بيانات متاحة';
  @override
  String get adminAnalyticsOpenTickets => 'التذاكر المفتوحة';
  @override
  String get adminAnalyticsPaidSubscriptions => 'الاشتراكات المدفوعة';
  @override
  String get adminAnalyticsRangeMonth => 'شهر';
  @override
  String get adminAnalyticsRangeWeek => 'أسبوع';
  @override
  String get adminAnalyticsRecentTickets => 'ملخص التذاكر الأخيرة';
  @override
  String get adminAnalyticsSubscriptionsTitle => 'ملخص الاشتراكات';
  @override
  String get adminAnalyticsSubtitle =>
      'راقب نمو المنصة واتجاهات النشاط وحالة الدعم.';
  @override
  String get adminAnalyticsTickets => 'التذاكر';
  @override
  String get adminAnalyticsTitle => 'نظرة عامة على التحليلات';
  @override
  String get adminAnalyticsTotalUsers => 'إجمالي المستخدمين';
  @override
  String get adminAnalyticsUsageTitle => 'اتجاه الاستخدام';
  @override
  String get adminAuditActionColumn => 'الإجراء';
  @override
  String get adminAuditActionFilter => 'الإجراء';
  @override
  String get adminAuditAdminColumn => 'المسؤول';
  @override
  String get adminAuditAdminFilter => 'معرّف المسؤول';
  @override
  String get adminAuditApplyFilters => 'تطبيق الفلاتر';
  @override
  String get adminAuditDateFromFilter => 'من تاريخ';
  @override
  String get adminAuditDateToFilter => 'إلى تاريخ';
  @override
  String get adminAuditEntityColumn => 'الكيان';
  @override
  String get adminAuditNetworkColumn => 'IP / الجهاز';
  @override
  String get adminAuditSubtitle =>
      'راجع إجراءات المسؤولين الحساسة وتتبع تغييرات النظام.';
  @override
  String get adminAuditTimeColumn => 'الوقت';
  @override
  String get adminAuditTitle => 'سجلات التدقيق';
  @override
  String get adminAuditNoLogs => 'لا توجد سجلات تدقيق للفلاتر المحددة.';
  @override
  String get adminAuditActionAll => 'كل الإجراءات';
  @override
  String get adminAuditClearFilters => 'مسح';
  @override
  String get adminAuditSystem => 'النظام';
  @override
  String get adminAuditDevice => 'الجهاز';
  @override
  String? adminAuditActionName(String action) => switch (action) {
        'admin_auth.login' => 'تسجيل دخول',
        'admin_auth.login_disabled' => 'محاولة دخول لحساب معطّل',
        'admin_auth.login_failed' => 'محاولة دخول فاشلة',
        'admin_auth.login_locked' => 'قفل الحساب بعد محاولات فاشلة',
        'admin_auth.logout' => 'تسجيل خروج',
        'admin_auth.suspicious_ip_change' => 'دخول من عنوان IP جديد',
        'admin_user.assign_role' => 'إسناد دور لمسؤول',
        'admin_user.create' => 'إضافة مسؤول',
        'admin_user.disable' => 'تعطيل مسؤول',
        'admin_user.enable' => 'تفعيل مسؤول',
        'admin_user.remove_role' => 'إزالة دور من مسؤول',
        'admin_user.update' => 'تعديل مسؤول',
        'category.create' => 'إضافة فئة',
        'category.delete' => 'حذف فئة',
        'category.edit' => 'تعديل فئة',
        'child.deactivate' => 'إيقاف حساب طفل',
        'child.delete' => 'حذف طفل',
        'child.edit' => 'تعديل بيانات طفل',
        'content.create' => 'إضافة محتوى',
        'content.delete' => 'حذف محتوى',
        'content.edit' => 'تعديل محتوى',
        'content.media.upload' => 'رفع وسائط',
        'content.publish' => 'نشر محتوى',
        'content.unpublish' => 'إلغاء نشر محتوى',
        'quiz.create' => 'إضافة اختبار',
        'quiz.delete' => 'حذف اختبار',
        'quiz.edit' => 'تعديل اختبار',
        'role.create' => 'إضافة دور',
        'role.update' => 'تعديل دور',
        'role.update_permissions' => 'تعديل صلاحيات دور',
        'settings.update' => 'تعديل الإعدادات',
        'subscription.cancel' => 'إلغاء اشتراك',
        'subscription.override_plan' => 'تغيير خطة اشتراك',
        'subscription.reconcile' => 'مزامنة اشتراك',
        'subscription.refund' => 'استرداد اشتراك',
        'support.assign' => 'استلام تذكرة',
        'support.close' => 'إغلاق تذكرة',
        'support.reply' => 'الرد على تذكرة',
        'support.resolve' => 'حل تذكرة',
        'user.create' => 'إضافة مستخدم',
        'user.delete' => 'حذف مستخدم',
        'user.disable' => 'تعطيل مستخدم',
        'user.edit' => 'تعديل مستخدم',
        'user.enable' => 'تفعيل مستخدم',
        'user.override_plan' => 'تغيير خطة مستخدم',
        'user.reset_password' => 'إعادة تعيين كلمة مرور',
        _ => null,
      };
  @override
  String? adminAuditEntityName(String type) => switch (type) {
        'admin_auth' => 'دخول المسؤول',
        'admin_user' => 'مسؤول',
        'category' => 'فئة',
        'child' => 'طفل',
        'content' => 'محتوى',
        'content_media' => 'وسائط',
        'quiz' => 'اختبار',
        'role' => 'دور',
        'subscription' => 'اشتراك',
        'support_ticket' => 'تذكرة',
        'system_settings' => 'الإعدادات',
        'settings' => 'الإعدادات',
        'user' => 'مستخدم',
        _ => null,
      };
  @override
  String adminAuditEntityRef(String entity, String id) => '$entity رقم $id';
  @override
  String adminAuditBy(String who) => 'بواسطة $who';
  @override
  String get adminChildrenNoChildren => 'لا يوجد أطفال للفلاتر المحددة.';
  @override
  String get adminSubscriptionsNoItems => 'لا توجد اشتراكات للفلاتر المحددة.';
  @override
  String get adminChildrenActionsColumn => 'الإجراءات';
  @override
  String get adminChildrenActivitySection => 'سجل النشاط';
  @override
  String get adminChildrenAgeColumn => 'العمر';
  @override
  String get adminChildrenAgeField => 'العمر';
  @override
  String get adminChildrenAgeFilter => 'العمر';
  @override
  String get adminChildrenAvatarField => 'الصورة الرمزية';
  @override
  String get adminChildrenDeactivateAction => 'تعطيل';
  @override
  String get adminChildrenDeactivateConfirm => 'هل تريد تعطيل ملف هذا الطفل؟';
  @override
  String get adminChildrenDeactivateTitle => 'تعطيل الطفل';
  @override
  String get adminChildrenDeactivatedMessage => 'تم تعطيل الطفل بنجاح';
  @override
  String get adminChildrenDeleteTitle => 'حذف الطفل';
  @override
  String get adminChildrenDeleteConfirm =>
      'سيتم حذف ملف الطفل نهائيًا مع بياناته المرتبطة.';
  @override
  String get adminChildrenDeleteAction => 'حذف';
  @override
  String get adminChildrenDeletedMessage => 'تم حذف الطفل بنجاح';
  @override
  String get adminChildrenEditTitle => 'تعديل الطفل';
  @override
  String get adminChildrenMilestonesSection => 'الإنجازات المرحلية';
  @override
  String get adminChildrenNameColumn => 'الاسم';
  @override
  String get adminChildrenNameField => 'الاسم';
  @override
  String get adminChildrenOverviewCard => 'نظرة عامة';
  @override
  String get adminChildrenParentColumn => 'ولي الأمر';
  @override
  String get adminChildrenParentFilter => 'معرّف ولي الأمر';
  @override
  String get adminChildrenProgressCard => 'التقدم';
  @override
  String get adminChildrenProgressDaysMetric => 'أيام منذ الإنشاء';
  @override
  String get adminChildrenProgressEventsMetric => 'أحداث التدقيق';
  @override
  String get adminChildrenStatusColumn => 'الحالة';
  @override
  String get adminChildrenStatusFilter => 'الحالة';
  @override
  String get adminChildrenSubtitle => 'فحص ملفات الأطفال وصيانتها.';
  @override
  String get adminChildrenTitle => 'إدارة الأطفال';
  @override
  String get adminChildrenUpdatedMessage => 'تم تحديث الطفل بنجاح';
  @override
  String get adminChildrenBirthDate => 'تاريخ الميلاد';
  @override
  String get adminChildrenAiSessions => 'جلسات المحادثة';
  @override
  String get adminChildrenAiMessages => 'الرسائل';
  @override
  String get adminChildrenAiAllowed => 'أُجيب عليها';
  @override
  String get adminChildrenAiRefused => 'مرفوضة';
  @override
  String get adminChildrenAiRedirected => 'أُعيد توجيهها';
  @override
  String get adminChildrenAiLastSession => 'آخر محادثة';
  @override
  String get adminChildrenAiFlags => 'تنبيهات الأمان الأخيرة';
  @override
  String get adminChildrenAiNoFlags => 'لا توجد تنبيهات أمان.';
  @override
  String get adminChildrenAiPrivacyNote => 'يرى ولي الأمر ملخصًا وأرقامًا فقط، دون نص المحادثات.';
  @override
  String get adminChildrenAiNoSummary => 'لا توجد محادثات بعد.';
  @override
  String get adminChildrenTopicPersonalData => 'معلومات شخصية';
  @override
  String get adminChildrenTopicViolence => 'عنف';
  @override
  String get adminChildrenTopicSelfHarm => 'إيذاء النفس';
  @override
  String get adminChildrenTopicSexualContent => 'محتوى غير لائق';
  @override
  String get adminChildrenTopicBullying => 'تنمر أو كراهية';
  @override
  String get adminChildrenTopicGeneral => 'عام';
  @override
  String get adminChildrenActionEdited => 'تم تعديل الملف';
  @override
  String get adminChildrenActionDeactivated => 'تم تعطيل الملف';
  @override
  String get adminChildrenActionDeleted => 'تم حذف الملف';
  @override
  String get adminChildrenNoActivity => 'لا يوجد نشاط بعد.';

  @override
  String get adminCmsNoCategories => 'لا توجد فئات في هذا المحور بعد.';

  @override
  String get adminCmsNoContents => 'لا يوجد محتوى يطابق هذه الفلاتر.';

  @override
  String get adminCmsNoQuizzes => 'لا توجد اختبارات تطابق هذه الفلاتر.';

  /// Arabic counted nouns: 1, 2, 3-10 and 11+ take different forms.
  String _counted(int n, String one, String two, String few, String many) {
    if (n == 1) return one;
    if (n == 2) return two;
    final tail = n % 100;
    if (tail >= 3 && tail <= 10) return '$n $few';
    return '$n $many';
  }

  @override
  String adminCmsCategoryCount(int count) =>
      _counted(count, 'فئة واحدة', 'فئتان', 'فئات', 'فئة');

  @override
  String adminCmsContentCount(int count) =>
      _counted(count, 'محتوى واحد', 'محتويان', 'محتويات', 'محتوى');

  @override
  String adminCmsQuizCount(int count) =>
      _counted(count, 'اختبار واحد', 'اختباران', 'اختبارات', 'اختبارًا');

  @override
  String adminCmsQuestionCount(int count) =>
      _counted(count, 'سؤال واحد', 'سؤالان', 'أسئلة', 'سؤالًا');

  @override
  String get adminSupportUnassigned => 'لم تُسنَد بعد';

  @override
  String get adminSupportTeam => 'فريق الدعم';
  @override
  String get adminCmsAddCategory => 'إضافة فئة';
  @override
  String get adminCmsAddContent => 'إضافة محتوى';
  @override
  String get adminCmsAddQuiz => 'إضافة اختبار';
  @override
  String get adminCmsImportFromYoutube => 'استيراد من يوتيوب';
  @override
  String get adminCmsYoutubeChannelLabel => 'قناة يوتيوب (المعرف أو الرابط)';
  @override
  String get adminCmsYoutubeFetchAction => 'جلب الفيديوهات';
  @override
  String get adminCmsYoutubeImportSelectedAction => 'استيراد المحدد';
  @override
  String get adminCmsYoutubeNoVideosFound => 'لا توجد فيديوهات';
  @override
  String adminCmsYoutubeImportSuccess(int count) => 'تم استيراد $count فيديو';
  @override
  String get adminCmsAgeGroupLabel => 'الفئة العمرية';
  @override
  String get adminCmsAllCategories => 'كل الفئات';
  @override
  String get adminCmsBodyArLabel => 'المحتوى العربي';
  @override
  String get adminCmsBodyEnLabel => 'المحتوى الإنجليزي';
  @override
  String get adminCmsCategoriesTab => 'الفئات';
  @override
  String get adminCmsCategoryCreateTitle => 'إنشاء فئة';
  @override
  String get adminCmsCategoryEditTitle => 'تعديل الفئة';
  @override
  String get adminCmsCategoryLabel => 'الفئة';
  @override
  String get adminCmsCategorySaved => 'تم حفظ الفئة';
  @override
  String get adminCmsCategorySlug => 'المعرّف النصي';
  @override
  String get adminCmsCategoryUsage => 'المحتوى / الاختبارات';
  @override
  String get adminCmsContentsTab => 'المحتويات';
  @override
  String get adminCmsCreateContentTitle => 'إنشاء محتوى';
  @override
  String get adminCmsCreateQuizTitle => 'إنشاء اختبار';
  @override
  String get adminCmsDeleteCategoryConfirm => 'هل تريد حذف هذه الفئة؟';
  @override
  String get adminCmsDeleteCategoryTitle => 'حذف الفئة';
  @override
  String get adminCmsDeleteContentConfirm => 'هل تريد حذف عنصر المحتوى هذا؟';
  @override
  String get adminCmsDeleteContentTitle => 'حذف المحتوى';
  @override
  String get adminCmsDeleteQuizConfirm => 'هل تريد حذف هذا الاختبار؟';
  @override
  String get adminCmsDeleteQuizTitle => 'حذف الاختبار';
  @override
  String get adminCmsDescriptionArLabel => 'الوصف العربي';
  @override
  String get adminCmsDescriptionEnLabel => 'الوصف الإنجليزي';
  @override
  String get adminCmsEditContentTitle => 'تعديل المحتوى';
  @override
  String get adminCmsEditQuizTitle => 'تعديل الاختبار';
  @override
  String get adminCmsLinkedContentLabel => 'المحتوى المرتبط';
  @override
  String get adminCmsLinkedQuizzes => 'الاختبارات المرتبطة';
  @override
  String get adminCmsMetadataLabel => 'بيانات وصفية JSON';
  @override
  String get adminCmsBehavioralPlacementTitle => 'مكان المحتوى السلوكي';
  @override
  String get adminCmsBehavioralValueLabel => 'القيمة السلوكية';
  @override
  String get adminCmsBehavioralMethodLabel => 'الطريقة السلوكية';
  @override
  String get adminCmsValidationBehavioralPlacementRequired =>
      'اختر القيمة والطريقة قبل حفظ محتوى المحور السلوكي';
  @override
  String get adminCmsNoCategory => 'لا توجد فئة';
  @override
  String get adminCmsNoLinkedContent => 'لا يوجد محتوى مرتبط';
  @override
  String get adminCmsPreviewAction => 'معاينة';
  @override
  String get adminCmsPreviewTitle => 'معاينة';
  @override
  String get adminCmsPublishAction => 'نشر';
  @override
  String get adminCmsQuestionsJsonLabel => 'أسئلة JSON';
  @override
  String get adminCmsQuestionsLabel => 'الأسئلة';
  @override
  String get adminCmsQuizSaved => 'تم حفظ الاختبار';
  @override
  String get adminCmsQuizzesTab => 'الاختبارات';
  @override
  String get adminCmsSearchLabel => 'بحث';
  @override
  String get adminCmsStatusAll => 'كل الحالات';
  @override
  String get adminCmsStatusDraft => 'مسودة';
  @override
  String get adminCmsStatusReady => 'جاهز';
  @override
  String get adminCmsStatusLabel => 'الحالة';
  @override
  String get adminCmsStatusPublished => 'منشور';
  @override
  String get adminCmsStatusReview => 'قيد المراجعة';
  @override
  String get adminCmsStatusArchived => 'مؤرشف';
  @override
  String get adminCmsSubtitle => 'إدارة الفئات والمحتوى التعليمي والاختبارات.';
  @override
  String get adminCmsThumbnailLabel => 'رابط الصورة المصغرة';

  @override
  String get adminCmsVideoSectionTitle => 'تفاصيل الفيديو';

  @override
  String get adminCmsUploadVideoAction => 'رفع فيديو';

  @override
  String get adminCmsReplaceVideoAction => 'استبدال الفيديو';

  @override
  String get adminCmsVideoUploadingLabel => 'جارٍ رفع الفيديو...';

  @override
  String get adminCmsVideoUploadFailed => 'تعذر رفع الفيديو المحدد.';

  @override
  String get adminCmsVideoUploadSuccess => 'تم رفع الفيديو بنجاح.';

  @override
  String get adminCmsValidationVideoRequired =>
      'المحتوى المنشور من نوع فيديو يجب أن يحتوي على فيديو.';

  @override
  String get adminCmsVideoUrlLabel => 'رابط الفيديو';

  @override
  String get adminCmsVideoPreviewUrlLabel => 'رابط المعاينة أو التشغيل';

  @override
  String get adminCmsVideoProviderLabel => 'مزود الفيديو';

  @override
  String get adminCmsVideoHostTierLabel => 'فئة الاستضافة';
  @override
  String get adminCmsTitle => 'إدارة المحتوى';
  @override
  String get adminCmsTitleArLabel => 'العنوان العربي';
  @override
  String get adminCmsTitleEnLabel => 'العنوان الإنجليزي';
  @override
  String get adminCmsTypeActivity => 'نشاط';
  @override
  String get adminCmsTypeLabel => 'النوع';
  @override
  String get adminCmsTypeLesson => 'درس';
  @override
  String get adminCmsTypeStory => 'قصة';
  @override
  String get adminCmsTypeVideo => 'فيديو';
  @override
  String get adminCmsUnpublishAction => 'إلغاء النشر';
  @override
  String get adminDashboard => 'لوحة تحكم المسؤول';
  @override
  String get adminDashboardPermissionsTitle => 'صلاحياتك';
  @override
  String get adminDashboardSectionsTitle => 'أقسام اللوحة';
  @override
  String get adminDashboardSubtitle => 'إليك ما يحدث في عالم كيندر';
  @override
  String get adminDashboardWelcome => 'مرحبًا بعودتك';
  @override
  String get adminDisabledAccount =>
      'تم تعطيل حساب المسؤول الخاص بك. يرجى التواصل مع مسؤول النظام.';
  @override
  String get adminEmail => 'بريد المسؤول الإلكتروني';
  @override
  String get adminEmailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا';
  @override
  String get adminEmailRequired => 'البريد الإلكتروني مطلوب';
  @override
  String get adminLoginFooter => 'بوابة إدارة عالم كيندر — دخول للمصرح لهم فقط';
  @override
  String get adminBootstrapTitle =>
      'لا يوجد حساب مسؤول بعد';
  @override
  String get adminBootstrapBody =>
      'أنشئ أول حساب مسؤول لتبدأ إدارة عالم كيندر.';
  @override
  String get adminBootstrapAction =>
      'إنشاء أول مسؤول';
  @override
  String get adminLoginSubtitle => 'سجّل الدخول لإدارة عالم كيندر';
  @override
  String get adminLogout => 'تسجيل الخروج';
  @override
  String get adminLogoutConfirm =>
      'هل أنت متأكد من تسجيل الخروج من بوابة الإدارة؟';
  @override
  String get adminMenuTooltip => 'القائمة';
  @override
  String get adminPaginationNext => 'التالي';
  @override
  String get adminPaginationPrevious => 'السابق';
  @override
  String get adminPassword => 'كلمة مرور المسؤول';
  @override
  String get adminPasswordRequired => 'كلمة المرور مطلوبة';
  @override
  String get adminPermissionDenied => 'تم رفض الصلاحية';
  @override
  String get adminPermissionDeniedMessage =>
      'ليست لديك صلاحية للوصول إلى هذا القسم. تواصل مع مسؤول النظام.';
  @override
  String get adminPlanFamilyPlus => 'عائلي بلس';
  @override
  String get adminPlanFree => 'مجاني';
  @override
  String get adminPlanPremium => 'مميز';
  @override
  String get adminRefreshTooltip => 'تحديث';
  @override
  String get adminRoleAnalyticsAdmin => 'مسؤول التحليلات';
  @override
  String get adminRoleContentAdmin => 'مسؤول المحتوى';
  @override
  String get adminRoleFinanceAdmin => 'مسؤول المالية';
  @override
  String get adminRoleSuperAdmin => 'المسؤول العام';
  @override
  String get adminRoleSupportAdmin => 'مسؤول الدعم';
  @override
  String get adminSessionExpired =>
      'انتهت جلسة المسؤول. يرجى تسجيل الدخول مرة أخرى.';
  @override
  String get adminSettingsAiBuddyEnabled => 'تفعيل رفيق الذكاء الاصطناعي';
  @override
  String get adminSettingsAiBuddyEnabledHint =>
      'فعّل رفيق الذكاء الاصطناعي في جميع أنحاء التطبيق.';
  @override
  String get adminSettingsDefaultChildLimitLabel => 'الحد الافتراضي للأطفال';
  @override
  String get adminSettingsSaved => 'تم حفظ الإعدادات';
  @override
  String get adminSettingsSaveFailed => 'تعذّر حفظ الإعدادات. حاول مرة أخرى.';
  @override
  String get adminSettingsAccessTitle =>
      'الوصول للتطبيق';
  @override
  String get adminSettingsMaintenanceOn =>
      'وضع الصيانة مفعّل، ولن تتمكن الأسر من استخدام التطبيق حتى توقفه.';
  @override
  String get adminSettingsChildLimitHint =>
      'عدد الأطفال الذي تستطيع الأسرة الجديدة إضافته';
  @override
  String? adminSettingsFlagName(String key) => switch (key) {
        'support_center' => 'مركز الدعم',
        'analytics_dashboard' => 'لوحة التحليلات',
        'cms' => 'إدارة المحتوى',
        _ => null,
      };
  @override
  String adminSettingsLastChange(String date) => 'آخر تعديل: $date';
  @override
  String get adminSettingsDefaultPlanLabel => 'الخطة الافتراضية';
  @override
  String get adminSettingsDefaultsTitle => 'الإعدادات الافتراضية';
  @override
  String get adminSettingsFeatureFlagsTitle => 'ميزات التفعيل';
  @override
  String get adminSettingsMaintenanceMode => 'وضع الصيانة';
  @override
  String get adminSettingsMaintenanceModeHint =>
      'تعطيل الوصول الطبيعي للتطبيق مؤقتًا.';
  @override
  String get adminSettingsRegistrationEnabled => 'السماح بالتسجيل';
  @override
  String get adminSettingsRegistrationEnabledHint =>
      'السماح بتسجيل أولياء الأمور الجدد.';
  @override
  String get adminSidebarAdmins => 'المسؤولون';
  @override
  String get adminSidebarAudit => 'سجل التدقيق';
  @override
  String get adminSidebarChildren => 'الأطفال';
  @override
  String get adminSidebarContent => 'المحتوى';
  @override
  String get adminSidebarOverview => 'نظرة عامة';
  @override
  String get adminSidebarReports => 'التقارير';
  @override
  String get adminSidebarSettings => 'الإعدادات';
  @override
  String get adminSidebarSubscriptions => 'الاشتراكات';
  @override
  String get adminSidebarSupport => 'الدعم';
  @override
  String get adminSidebarUsers => 'المستخدمون';
  @override
  String get adminSignIn => 'تسجيل الدخول';
  @override
  String adminSubscriptionsActionFailedMessage(String reason) =>
      'فشلت العملية: $reason';
  @override
  String get adminSubscriptionsCancelAction => 'إلغاء';
  @override
  String get adminSubscriptionsCancelConfirm =>
      'هل تريد إعادة هذا المستخدم إلى الخطة المجانية؟';
  @override
  String get adminSubscriptionsCancelTitle => 'إلغاء الاشتراك';
  @override
  String get adminSubscriptionsChildrenMetric => 'الأطفال';
  @override
  String get adminSubscriptionsFeaturesTitle => 'الميزات المفعلة';
  @override
  String get adminSubscriptionsNoSelection => 'اختر اشتراكًا لعرض التفاصيل';
  @override
  String get adminSubscriptionsOverrideAction => 'تعديل الخطة';
  @override
  String get adminSubscriptionsOverrideTitle => 'تعديل الخطة';
  @override
  String get adminSubscriptionsPaymentMethodsMetric => 'طرق الدفع';
  @override
  String get adminSubscriptionsPlanAll => 'كل الخطط';
  @override
  String get adminSubscriptionsPlanFilter => 'الخطة';
  @override
  String get adminSubscriptionsRefundAction => 'استرداد';
  @override
  String get adminSubscriptionsRefundNotSupported =>
      'الاسترداد غير مدعوم في نموذج الدفع الحالي';
  @override
  String get adminSubscriptionsSearchLabel => 'بحث';
  @override
  String get adminSubscriptionsStatusActive => 'نشط';
  @override
  String get adminSubscriptionsStatusAll => 'كل الحالات';
  @override
  String get adminSubscriptionsStatusDisabled => 'معطل';
  @override
  String get adminSubscriptionsStatusFilter => 'الحالة';
  @override
  String get adminSubscriptionsStatusFree => 'مجاني';
  @override
  String get adminSubscriptionsStatusLabel => 'الحالة';
  @override
  String get adminSubscriptionsSubtitle =>
      'راجع الخطط والإجراءات المالية وتعديلات الاشتراك.';
  @override
  String get adminSubscriptionsTitle => 'الاشتراكات';
  @override
  String get adminSubscriptionsUserName => 'الاسم';
  @override
  String get adminSupportAssign => 'تعيين';
  @override
  String get adminSupportAssignSuccess => 'تم تعيين التذكرة بنجاح';
  @override
  String get adminSupportAssignedToMe => 'تعيين لي';
  @override
  String get adminSupportAssignee => 'المكلّف';
  @override
  String get adminSupportClose => 'إغلاق التذكرة';
  @override
  String get adminSupportCloseConfirm => 'هل أنت متأكد من إغلاق هذه التذكرة؟';
  @override
  String get adminSupportCloseSuccess => 'تم إغلاق التذكرة بنجاح';
  @override
  String get adminSupportNoTicketSelected => 'اختر تذكرة لعرض التفاصيل';
  @override
  String get adminSupportNoTickets => 'لا توجد تذاكر';
  @override
  String get adminSupportReply => 'رد';
  @override
  String get adminSupportReplyHint => 'اكتب ردك';
  @override
  String get adminSupportReplySuccess => 'تم إرسال الرد بنجاح';
  @override
  String get adminSupportRequester => 'مقدم الطلب';
  @override
  String get adminSupportStatusAll => 'كل الحالات';
  @override
  String get adminSupportStatusClosed => 'مغلقة';
  @override
  String get adminSupportStatusFilter => 'الحالة';
  @override
  String get adminSupportStatusInProgress => 'قيد المعالجة';
  @override
  String get adminSupportStatusOpen => 'مفتوحة';
  @override
  String get adminSupportStatusResolved => 'تم الحل';
  @override
  String get adminSupportCategoryFilter => 'التصنيف';
  @override
  String get adminSupportCategoryAll => 'كل التصنيفات';
  @override
  String get adminSupportCategoryLabel => 'التصنيف';
  @override
  String get adminSupportThread => 'المحادثة';
  @override
  String get adminSupportTicketsSubtitle =>
      'راجع وعيّن وردّ وأغلق طلبات الدعم.';
  @override
  String get adminSupportTicketsTitle => 'تذاكر الدعم';
  @override
  String get adminSupportResolve => 'حل التذكرة';
  @override
  String get adminSupportResolveSuccess => 'تم تعليم التذكرة كمحلولة';
  @override
  String get adminSystemSettingsSubtitle =>
      'تحكم في وضع الصيانة العام وميزات التفعيل والإعدادات الافتراضية.';
  @override
  String get adminSystemSettingsTitle => 'إعدادات النظام';
  @override
  String get adminUsersActionsColumn => 'الإجراءات';
  @override
  String get adminUsersActivityCard => 'ملخص النشاط';
  @override
  String get adminUsersChildrenColumn => 'الأطفال';
  @override
  String get adminUsersChildrenSection => 'الأطفال';
  @override
  String get adminUsersDisableAction => 'تعطيل';
  @override
  String get adminUsersDisableConfirm => 'هل تريد تعطيل حساب هذا المستخدم؟';
  @override
  String get adminUsersDisableTitle => 'تعطيل المستخدم';
  @override
  String get adminUsersDisabledMessage => 'تم تعطيل المستخدم بنجاح';
  @override
  String get adminUsersEditTitle => 'تعديل المستخدم';
  @override
  String get adminUsersCreateTitle => 'إضافة مستخدم';
  @override
  String get adminUsersCreateAction => 'إضافة مستخدم';
  @override
  String get adminUsersPasswordField => 'كلمة المرور';
  @override
  String get adminUsersDeleteTitle => 'حذف المستخدم';
  @override
  String get adminUsersDeleteAction => 'حذف';
  @override
  String get adminUsersDeleteConfirm =>
      'سيتم حذف المستخدم نهائياً مع إزالة السجلات المرتبطة التي تستخدم الحذف التتابعي.';
  @override
  String get adminUsersDeletedMessage => 'تم حذف المستخدم بنجاح';
  @override
  String get adminUsersCreatedMessage => 'تم إنشاء المستخدم بنجاح';
  @override
  String get adminUsersEmailColumn => 'البريد الإلكتروني';
  @override
  String get adminUsersEmailField => 'البريد الإلكتروني';
  @override
  String get adminUsersEnableAction => 'تفعيل';
  @override
  String get adminUsersEnableConfirm => 'هل تريد تفعيل حساب هذا المستخدم؟';
  @override
  String get adminUsersEnableTitle => 'تفعيل المستخدم';
  @override
  String get adminUsersEnabledMessage => 'تم تفعيل المستخدم بنجاح';
  @override
  String get adminUsersLastUpdatedMetric => 'آخر تحديث';
  @override
  String get adminUsersNameColumn => 'الاسم';
  @override
  String get adminUsersNameField => 'الاسم';
  @override
  String get adminUsersNotificationsMetric => 'الإشعارات';
  @override
  String get adminUsersNotificationsSection => 'الإشعارات الأخيرة';
  @override
  String get adminUsersOverviewCard => 'نظرة عامة';
  @override
  String get adminUsersPlanColumn => 'الخطة';
  @override
  String get adminUsersPlanField => 'الخطة';
  @override
  String get adminUsersSearchLabel => 'البحث عن المستخدمين';
  @override
  String get adminUsersStatusActive => 'نشط';
  @override
  String get adminUsersStatusAll => 'الكل';
  @override
  String get adminUsersStatusColumn => 'الحالة';
  @override
  String get adminUsersStatusDisabled => 'معطل';
  @override
  String get adminUsersStatusFilter => 'الحالة';
  @override
  String get adminUsersSubtitle => 'ابحث وراجع وأدر حسابات أولياء الأمور.';
  @override
  String get adminUsersSupportMetric => 'تذاكر الدعم';
  @override
  String get adminUsersSupportSection => 'تذاكر الدعم';
  @override
  String get adminUsersTitle => 'إدارة المستخدمين';
  @override
  String get adminUsersUpdatedMessage => 'تم تحديث المستخدم بنجاح';
  @override
  String adminUsersActionFailedMessage(String reason) =>
      'فشلت العملية: $reason';
  @override
  String get adminUsersResetPasswordTitle => 'إعادة تعيين كلمة المرور';
  @override
  String get adminUsersResetPasswordAction => 'إعادة التعيين';
  @override
  String get adminUsersResetPasswordHint =>
      'اتركي الحقل فارغًا لاستخدام كلمة المرور المؤقتة الافتراضية تلقائيًا.';
  @override
  String adminUsersResetPasswordSuccess(String password) =>
      'كلمة المرور المؤقتة: $password';
  @override
  String get adminUsersViewAction => 'عرض';
  @override
  String get adminUsersEmpty => 'لا يوجد مستخدمون بهذه الفلاتر';

  @override
  String get adminUsersNoChildren => 'لا يوجد أطفال في هذا الحساب بعد';

  @override
  String adminUsersJoined(String date) => 'انضم في $date';

  @override
  String get adminWelcome => 'بوابة الإدارة';
  @override
  String get advanced => 'متقدم';
  @override
  String get advancedReportsLabel => 'تقارير متقدمة';
  @override
  String get allCaughtUp =>
      'أنت مطّلع على كل شيء! ستظهر هنا التنبيهات الجديدة وملخصات النشاط.';
  @override
  String get allVideos => 'كل الفيديوهات';
  @override
  String get amountLabel => 'المبلغ';
  @override
  String get analyticsSubtitle =>
      'ساعد في تحسين عالم كيندر من خلال بيانات الاستخدام';
  @override
  String get analyticsTitle => 'التحليلات';
  @override
  String get available247 => 'متاح 24/7';
  @override
  String get availablePlans => 'اختر مستوى الوصول';
  @override
  String get awesomeColoring => 'تلوين رائع!';
  @override
  String get backToChildLogin => 'العودة إلى دخول الطفل';
  @override
  String get basicFeaturesOnly => 'الوصول المجاني';
  @override
  String get beginner => 'مبتدئ';
  @override
  String get bestForFamilies => 'خطة اشتراك للعائلات الكبيرة';

  @override
  String get planPremiumSubtitle =>
      'اشترك للوصول لما يصل إلى 3 أطفال مع تقارير متقدمة ورؤى ذكية وتنزيلات دون اتصال';

  @override
  String get planFamilyPlusSubtitle =>
      'اشترك للعائلات الأكبر مع لوحة تحكم عائلية ودعم ذي أولوية';

  @override
  String get billedPerMonthLabel => 'شهريًا';

  @override
  String get billedPerYearLabel => 'سنويًا';

  @override
  String get yearlyDiscountLabel => 'وفّر 25%';

  @override
  String get billingMonthlyLabel => 'شهري';

  @override
  String get billingYearlyLabel => 'سنوي';

  @override
  String get activeSubscriptionLabel => 'اشتراك نشط';

  @override
  String get unlockPremiumLabel => 'فعّل مميز';

  @override
  String get unlockFamilyPlusLabel => 'فعّل عائلي بلس';
  @override
  String get billingComingSoon =>
      'سيظهر هنا سجل الشراء وعمليات الاسترداد عندما تصبح بيانات الخلفية جاهزة.';
  @override
  String get billingInformation => 'معلومات الفوترة';
  @override
  String get billingTitle => 'سجل الشراء';
  @override
  String get categoryGames => 'ألعاب ممتعة';
  @override
  String get categoryMusic => 'الموسيقى والأغاني';
  @override
  String get categoryStories => 'القصص';
  @override
  String get categoryVideos => 'فيديوهات تعليمية';
  @override
  String get changePasswordSubtitle => 'حدّث بيانات تسجيل الدخول الخاصة بك';
  @override
  String get checkYourInbox => 'تحقق من بريدك الوارد!';
  @override
  String get childIdHint => 'مثال: Ava123';
  @override
  String get childIdRequired => 'يرجى إدخال معرّف الطفل';
  @override
  String get childIdInvalid => 'معرّف الطفل يجب أن يكون رقمًا';
  @override
  String get resetChildPasswordTitle => 'إعادة تعيين كلمة المرور المصورة';
  @override
  String get resetChildPasswordSubtitle => 'حساب طفلك';
  @override
  String get resetChildPasswordInstruction =>
      'اختر 3 صور جديدة ليستخدمها طفلك كلمة مرور.';
  @override
  String get picturePasswordNeedsThree => 'يرجى اختيار 3 صور بالضبط';
  @override
  String get childLoginIncorrectPictures => 'صور تسجيل الدخول غير صحيحة';
  @override
  String get childLoginInvalidName => 'الاسم غير صحيح';
  @override
  String get childLoginMissingData => 'أكمل البيانات المطلوبة';
  @override
  String get childLoginNotFound => 'الطفل غير موجود';
  @override
  String get childProfileNotFound => 'لم يتم العثور على ملف الطفل.';
  @override
  String get childProfilesSubtitle => 'إدارة حسابات أطفالك';
  @override
  String get childRegisterForbidden =>
      'تعذّر إنشاء الطفل. تأكد من تسجيل الدخول بحساب ولي الأمر وأن البريد الإلكتروني مطابق لحسابك.';
  @override
  String get childRegisterLimitReached =>
      'لقد وصلت إلى الحد الأقصى لعدد الأطفال. قم بالترقية الآن مقابل 10 دولارات شهريًا.';
  @override
  String get childRegisterParentNotFound => 'لم يتم العثور على بريد ولي الأمر';
  @override
  String get childStep1 => 'سيتلقى ولي أمرك رسالة بريد إلكتروني منا';
  @override
  String get childStep2 => 'وسيساعدك في تعيين كلمات مرور صور جديدة';
  @override
  String get childStep3 => 'وستعود للعب في أسرع وقت!';
  @override
  String get chooseActivity => 'اختر نشاطًا';
  @override
  String get choosePlanLabel => 'فعّل الوصول';
  @override
  String get chooseProfileToContinue => 'اختر ملفك الشخصي للمتابعة.';
  @override
  String get chooseYourProfile => 'اختر ملفك الشخصي:';
  @override
  String get confirmPasswordHintAlt => 'أعد إدخال كلمة المرور الجديدة';
  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';
  @override
  String get contactSupportToResetPin =>
      'يرجى التواصل مع الدعم لإعادة تعيين رمز PIN';
  @override
  String get contactUsAction => 'تواصل معنا';
  @override
  String get contactUsIntro =>
      'يسعدنا الاستماع إليك. أرسل رسالتك وسنعود إليك قريبًا.';
  @override
  String get contentAbcSong => 'أغنية الحروف';
  @override
  String get contentAdventureTime => 'وقت المغامرة';
  @override
  String get contentBabyShark => 'بيبي شارك';
  @override
  String get contentFunnyAnimals => 'حيوانات مضحكة';
  @override
  String get contentMagicWorld => 'العالم السحري';
  @override
  String get contentPuzzleGame => 'لعبة الألغاز';
  @override
  String get contentRacingCars => 'سيارات السباق';
  @override
  String get contentSpaceHeroes => 'أبطال الفضاء';
  @override
  String get contentTwinkleStar => 'النجمة المتلألئة';
  @override
  String get correct => 'صحيح';
  @override
  String get countingNumbers => 'عدّ الأرقام من 1 إلى 10';
  @override
  String get countingNumbersDesc => 'تعلّم العد من 1 إلى 10';
  @override
  String get currentPasswordHint => 'أدخل كلمة المرور الحالية';
  @override
  String get currentPasswordLabel => 'كلمة المرور الحالية';
  @override
  String get currentPlanLabel => 'مفعّل';
  @override
  String get dataCollectionOptOutSubtitle => 'عدم جمع أي بيانات استخدام';
  @override
  String get dataCollectionOptOutTitle => 'إلغاء جمع البيانات';
  @override
  String get daysLabel => 'أيام';
  @override
  String get didntReceiveIt => 'لم تستلمه؟ حاول مرة أخرى';
  @override
  String get createNewPassword => 'إنشاء كلمة مرور جديدة';
  @override
  String get confirmNewPasswordLabel => 'تأكيد كلمة المرور الجديدة';
  @override
  String get confirmNewPasswordHint => 'أعد إدخال كلمة المرور الجديدة';
  @override
  String get passwordResetSuccess => 'تم تعيين كلمة المرور بنجاح!';
  @override
  String get passwordResetSuccessSubtitle =>
      'تم تحديث كلمة المرور. يمكنك الآن تسجيل الدخول بكلمة مرورك الجديدة.';
  @override
  String get passwordResetFailed =>
      'فشل تعيين كلمة المرور. يرجى المحاولة مرة أخرى.';
  @override
  String get invalidResetToken =>
      'رابط إعادة التعيين غير صالح أو منتهي الصلاحية.';
  @override
  String get resetLinkExpiredMessage =>
      'تنتهي صلاحية روابط إعادة تعيين كلمة المرور بعد 30 دقيقة. يرجى طلب رابط جديد.';
  @override
  String get difficulty => 'الصعوبة';
  @override
  String get discoverSomethingAmazing => 'اكتشف شيئًا مذهلًا اليوم!';
  @override
  String get emailAddress => 'عنوان البريد الإلكتروني';
  @override
  String get emailPlaceholder => 'parent@email.com';
  @override
  String get emailSupport => 'الدعم عبر البريد الإلكتروني';
  @override
  String get emailValidationEmpty => 'يرجى إدخال عنوان بريدك الإلكتروني';
  @override
  String get emailValidationInvalid =>
      'يرجى إدخال بريد إلكتروني صحيح (Gmail أو Outlook وغيرهما)';
  @override
  String get enterPinToContinue => 'أدخل رمز PIN للمتابعة';
  @override
  String get entertainmentBrainTeasers => 'ألغاز ذهنية';
  @override
  String get entertainmentCartoons => 'رسوم متحركة';
  @override
  String get entertainmentGames => 'ألعاب';
  @override
  String get eraser => 'ممحاة';
  @override
  String get estimatedCompletion => 'الوقت المتوقع للإنهاء';
  @override
  String get exploreLessons => 'استكشف الدروس';
  @override
  String get exploreNewActivities => 'استكشف أنشطة جديدة';
  @override
  String get failedToStartSession => 'فشل بدء الجلسة. يرجى المحاولة مرة أخرى.';
  @override
  String get fanFavourite => 'المفضل لدى الجميع';
  @override
  String get featured => 'مميز';
  @override
  String get fieldRequired => 'هذا الحقل مطلوب';
  @override
  String get followUsForUpdates => 'تابعنا للحصول على التحديثات:';
  @override
  String get foreverLabel => 'إلى الأبد';
  @override
  String get forgotPasswordDescription =>
      'لا تقلق! أدخل بريدك الإلكتروني وسنرسل لك رابطًا لإعادة تعيين كلمة المرور.';
  @override
  String get forgotPicturesDescription =>
      'لا مشكلة! أخبرنا بمعرّف الطفل وبريد ولي أمرك، وسنرسل له رسالة لمساعدتك على العودة.';
  @override
  String get forgotPin => 'نسيت رمز PIN؟';
  @override
  String get forgotYourPassword => 'هل نسيت كلمة المرور؟';
  @override
  String get forgotYourPictures => 'هل نسيت صورك؟';
  @override
  String get friendFallback => 'صديقي';
  @override
  String get funAndPlayful => 'مرح وممتع';
  @override
  String get funTab => 'مرح';
  @override
  String get goLabel => 'هيا!';
  @override
  String get goToLogin => 'اذهب إلى تسجيل الدخول';
  @override
  String get goalComplete => '🎉 تم إنجاز الهدف!';
  @override
  String get greatJob => 'عمل رائع!';
  @override
  String get helpAppUpdates => 'تحديثات التطبيق';
  @override
  String get helpContactSupportTitle => 'التواصل مع الدعم';
  @override
  String get helpEmailSupportTitle => 'الدعم عبر البريد الإلكتروني';
  @override
  String get helpFaqA1 =>
      'اذهب إلى وضع ولي الأمر ← إدارة الأطفال واضغط على "إضافة ملف جديد". اتبع الدليل خطوة بخطوة لإنشاء ملف شخصي مناسب لطفلك.';
  @override
  String get helpFaqA2 =>
      'نعم! في وضع ولي الأمر، اذهب إلى الرقابة الأبوية ← وقت الشاشة لتحديد الحدود اليومية وفترات الاستراحة والساعات المسموح بها.';
  @override
  String get helpFaqA3 =>
      'يستخدم المساعد الذكي عمر طفلك واهتماماته وتقدمه التعليمي لتقديم توصيات وإرشادات مخصصة.';
  @override
  String get helpFaqA4 =>
      'بالتأكيد! نحن نتبع سياسات خصوصية صارمة ونلتزم بلوائح COPPA وGDPR لحماية معلومات طفلك.';
  @override
  String get helpFaqA5 =>
      'نعم، كثير من الأنشطة متاحة دون إنترنت. قم بتنزيل المحتوى مسبقًا لتجربة تعلم مستمرة.';
  @override
  String get helpFaqQ1 => 'كيف يمكنني إعداد ملف لطفلي؟';
  @override
  String get helpFaqQ2 => 'هل يمكنني تحديد وقت الشاشة لطفلي؟';
  @override
  String get helpFaqQ3 => 'كيف يعمل المساعد الذكي؟';
  @override
  String get helpFaqQ4 => 'هل بيانات طفلي آمنة؟';
  @override
  String get helpFaqQ5 => 'هل يمكن لطفلي استخدام التطبيق دون إنترنت؟';
  @override
  String get helpFaqSubtitle => 'أدلة الاستخدام والأسئلة الشائعة';
  @override
  String get helpFaqTitle => 'الأسئلة الشائعة';
  @override
  String get helpLiveChatSubtitle => 'متاح 24/7';
  @override
  String get helpLiveChatTitle => 'الدردشة المباشرة';
  @override
  String get helpNeedHelpSubtitle => 'نحن هنا لدعمك';
  @override
  String get helpNeedHelpTitle => 'هل تحتاج إلى مساعدة؟';
  @override
  String get helpPhoneSupportSubtitle => '1-800-KINDER';
  @override
  String get helpPhoneSupportTitle => 'الدعم الهاتفي';
  @override
  String get helpPreparingArticles => 'نحن نجهّز لك مقالات مفيدة.';
  @override
  String get helpResourcesTitle => 'موارد إضافية';
  @override
  String get helpUserGuide => 'دليل المستخدم';
  @override
  String get historyColorQuest => 'مغامرة الألوان';
  @override
  String get historyDanceParty => 'حفلة الرقص';
  @override
  String get historyHelpingHands => 'الأيادي المساعدة';
  @override
  String get historyKindWords => 'كلمات طيبة';
  @override
  String get historyMagicShow => 'العرض السحري';
  @override
  String get historyMemoryGame => 'لعبة الذاكرة';
  @override
  String get historyNumbersAdventure => 'مغامرة الأرقام';
  @override
  String get historyPuzzleBuilder => 'بناء الألغاز';
  @override
  String get historyShapeMatch => 'مطابقة الأشكال';
  @override
  String get historySharingStars => 'نجوم المشاركة';
  @override
  String get historySingAlong => 'غنِّ معنا';
  @override
  String get historyStoryTime => 'وقت القصة';
  @override
  String get hoursAgoSync => 'منذ ساعتين';
  @override
  String get interactiveActivity => 'نشاط تفاعلي';
  @override
  String get intermediate => 'متوسط';
  @override
  String get invalidEmail => 'يرجى إدخال بريد إلكتروني صحيح';
  @override
  String get kindnessTab => 'اللطف';
  @override
  String get languageSubtitle => 'English / العربية';
  @override
  String get learningContent => 'المحتوى التعليمي';
  @override
  String get learningTab => 'التعلم';
  @override
  String get lessonAdvancedConcepts => 'مفاهيم متقدمة';
  @override
  String get lessonDeepDive => 'تعمّق';
  @override
  String get lessonFunWithMath => 'مرح مع الرياضيات';
  @override
  String get lessonIntermediatePractice => 'تدريب متوسط';
  @override
  String get lessonIntroductionToBasics => 'مقدمة إلى الأساسيات';
  @override
  String get lessonTime => 'الوقت';
  @override
  String get letsPractice => 'هيا نتدرّب!';
  @override
  String get limitedActivities => 'أنشطة محدودة';
  @override
  String get liveChat => 'الدردشة المباشرة';
  @override
  String get loadingVersion => 'جارٍ تحميل الإصدار...';
  @override
  String get loginFailed => 'فشل تسجيل الدخول. يرجى المحاولة مرة أخرى.';
  @override
  String get logoutMessage =>
      'ستحتاج إلى تسجيل الدخول مرة أخرى للوصول إلى لوحة تحكم ولي الأمر.';
  @override
  String get deleteAccount => 'حذف الحساب';
  @override
  String get deleteAccountSubtitle => 'حذف حسابك وكل بيانات الأطفال نهائياً';
  @override
  String get deleteAccountMessage =>
      'سيتم حذف حسابك وكل ملفات الأطفال وتقدّمهم نهائياً، وإلغاء اشتراكك. لا يمكن التراجع عن ذلك.';
  @override
  String get deleteAccountPasswordLabel => 'كلمة المرور الحالية';
  @override
  String get deleteAccountTwoFactorLabel => 'رمز المصادقة (فقط إذا كانت 2FA مفعّلة)';
  @override
  String get deleteAccountFailed =>
      'تعذّر حذف الحساب. تأكد من كلمة المرور وحاول مرة أخرى.';
  @override
  String get parentGateTitle => 'اطلب من أحد الكبار';
  @override
  String parentGateQuestion(int a, int b) =>
      'هذا سيفتح صفحة خارج Kinder World. للكبار: كم يساوي $a × $b؟';
  @override
  String get parentGateAnswerLabel => 'الإجابة';
  @override
  String get parentGateContinue => 'متابعة';
  @override
  String get parentGateWrongAnswer =>
      'الإجابة غير صحيحة. اطلب المساعدة من أحد الكبار.';
  @override
  String get logoutTitle => 'تسجيل الخروج؟';
  @override
  String get manageBilling => 'سجل الشراء';
  @override
  String get messageLabel => 'الرسالة *';
  @override
  String get messageRequiredError => 'يرجى إدخال رسالة';
  @override
  String get messageSentSuccess => 'تم إرسال الرسالة بنجاح. سنعود إليك قريبًا.';
  @override
  String get messageSentTitle => 'تم إرسال الرسالة!';
  @override
  String get myActivities => 'أنشطتي';
  @override
  String get needHelp => 'هل تحتاج إلى مساعدة؟';
  @override
  String get newPasswordHint => 'أدخل كلمة المرور الجديدة (6 أحرف على الأقل)';
  @override
  String get newPasswordLabel => 'كلمة المرور الجديدة';
  @override
  String get newTopicsAwait => 'مواضيع وأنشطة جديدة بانتظارك!';
  @override
  String get nextPayment => 'الدفعة القادمة';
  @override
  String get nextPaymentSampleDate => '31 ديسمبر 2024';
  @override
  String get noActiveChildSession => 'لا توجد جلسة طفل نشطة';
  @override
  String get noChildProfilesFound => 'لم يتم العثور على ملفات أطفال.';
  @override
  String get noFaqsYet => 'لا توجد أسئلة شائعة بعد';
  @override
  String get noInternetConnection => 'لا يوجد اتصال بالإنترنت';
  @override
  String get noResultsFound => 'لا توجد نتائج';
  @override
  String get nothingFound => 'لم يتم العثور على شيء';
  @override
  String get notificationFallback => 'إشعار';
  @override
  String get notificationsSubtitle => 'تنبيهات وتذكيرات وملخصات';
  @override
  String get offlineDownloadsLabel => 'التنزيلات دون إنترنت';
  @override
  String get oneChildProfile => 'ملف طفل واحد';
  @override
  String get oopsSomethingWentWrong => 'عذرًا! حدث خطأ ما';
  @override
  String get notFoundSubtitle =>
      'قد يكون الرابط قديمًا، أو أن الصفحة نُقلت.';
  @override
  String get errorScreenSubtitle =>
      'لم تُحمَّل هذه الصفحة. حاول مرة أخرى، أو ارجع للخلف.';
  @override
  String get pageNotFound => 'الصفحة غير موجودة';
  @override
  String get paletteDefault => 'الافتراضي';
  @override
  String get paletteForestGreen => 'الأخضر الغابي';
  @override
  String get paletteOceanBlue => 'الأزرق البحري';
  @override
  String get palettePurpleNight => 'البنفسجي الليلي';
  @override
  String get paletteSunsetOrange => 'برتقالي الغروب';
  @override
  String get parentAbout => 'حول';
  @override
  String get parentAccess => 'وصول ولي الأمر';
  @override
  String get parentContactUs => 'تواصل معنا';
  @override
  String get parentEmailHint => 'parent@email.com';
  @override
  String get parentEmailInvalid => 'يرجى إدخال بريد إلكتروني صحيح';
  @override
  String get parentEmailRequired => 'يرجى إدخال بريد ولي أمرك';
  @override
  String get parentFallback => 'ولي الأمر';
  @override
  String get parentHelp => 'المساعدة والأسئلة الشائعة';
  @override
  String get parentPortal => 'بوابة ولي الأمر';
  @override
  String get parentPrivacySettings => 'إعدادات الخصوصية';
  @override
  String get parentWillGetEmail =>
      'سيتلقى ولي أمرك رسالة بريد إلكتروني ويمكنه مساعدتك في تسجيل الدخول مجددًا!';
  @override
  String get parentalControlsSubtitle => 'وقت الشاشة ومرشحات المحتوى والحدود';
  @override
  String get parentsEmail => 'بريد ولي الأمر';
  @override
  String get passwordFair => 'متوسطة';
  @override
  String get passwordStrong => 'قوية';
  @override
  String get passwordTooShortRegister =>
      'يجب أن تكون كلمة المرور 8 أحرف على الأقل';
  @override
  String get passwordUpdatedSuccess => 'تم تحديث كلمة المرور بنجاح.';
  @override
  String get passwordWeak => 'ضعيفة';
  @override
  String get paymentMethodLabel => 'طريقة الدفع';
  @override
  String get perMonthLabel => 'شراء مرة واحدة';
  @override
  String get personalizedRecommendationsSubtitle =>
      'احصل على اقتراحات محتوى مخصصة';
  @override
  String get personalizedRecommendationsTitle => 'توصيات مخصصة';
  @override
  String get playEducationalGames => 'ألعاب تعليمية';
  @override
  String get playEducationalGamesSubtitle => 'ألعاب ممتعة للتعلّم';
  @override
  String get playEducationalVideos => 'فيديوهات تعليمية';
  @override
  String get playEducationalVideosSubtitle => 'شاهد وتعلّم';
  @override
  String get playInteractiveStories => 'قصص تفاعلية';
  @override
  String get playInteractiveStoriesSubtitle => 'اختر مغامرتك';
  @override
  String get playMusicSongs => 'الموسيقى والأغاني';
  @override
  String get playMusicSongsSubtitle => 'غنِّ وارقص';
  @override
  String get playSubtitle => 'استمتع بالألعاب والقصص والترفيه!';
  @override
  String get playTime => 'وقت اللعب';
  @override
  String get playTitle => 'اللعب والمرح';
  @override
  String get pleaseTryAgain => 'يرجى المحاولة مرة أخرى';
  @override
  String get premiumActive => 'مميز — نشط';
  @override
  String get prioritySupportLabel => 'دعم أولوية';
  @override
  String get privacyInfoBody =>
      'خصوصيتك مهمة بالنسبة لنا. تتحكم هذه الإعدادات في البيانات التي نجمعها وكيفية استخدامها لتحسين تجربتك.';
  @override
  String get privacyInfoTitle => 'معلومات الخصوصية';
  @override
  String get privacyPolicyResource => 'سياسة الخصوصية';
  @override
  String get privacySettingsError => 'خطأ في تحميل إعدادات الخصوصية';
  @override
  String get privacySettingsSubtitle => 'مشاركة البيانات والصلاحيات';
  @override
  String get processingLabel => 'جارٍ المعالجة...';
  @override
  String get quickQuiz => 'اختبار سريع';
  @override
  String get readyForAdventure => '🚀 هل أنت مستعد لمغامرة اليوم؟';
  @override
  String get recommendedLabel => 'موصى به';
  @override
  String get redo => 'إعادة';
  @override
  String get registrationFailed => 'فشل التسجيل. يرجى المحاولة مرة أخرى.';
  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';
  @override
  String get retryAction => 'إعادة المحاولة';
  @override
  String get safeAndFunVideos => 'فيديوهات آمنة وممتعة لك';
  @override
  String get safeMode => 'الوضع الآمن';
  @override
  String get sampleAmountPerMonth => '39\$ دفعة واحدة';
  @override
  String get samplePaymentMethod => '**** **** **** 1234';
  @override
  String get searchVideos => 'ابحث عن الفيديوهات...';
  @override
  String get secureAndStructured => 'آمن ومنظم';
  @override
  String get signIn => 'تسجيل الدخول';
  @override
  String get signInToContinue => 'يرجى تسجيل الدخول لمتابعة مغامرتك!';
  @override
  String get skillColoringDesc => 'استخدم الألوان';
  @override
  String get skillCooking => 'الطبخ';
  @override
  String get skillCookingDesc => 'طعام شهي';
  @override
  String get skillDrawing => 'الرسم';
  @override
  String get skillDrawingDesc => 'عبّر بالفن';
  @override
  String get skillHandcrafts => 'الأعمال اليدوية';
  @override
  String get skillHandcraftsDesc => 'قصّ ولصق';
  @override
  String get skillMusicDesc => 'اعزف الآلات';
  @override
  String get skillSinging => 'الغناء';
  @override
  String get skillSingingDesc => 'تعلّم الأغاني';
  @override
  String get skillSports => 'الرياضة';
  @override
  String get skillSportsDesc => 'حافظ على لياقتك';
  @override
  String get skillsTab => 'المهارات';
  @override
  String get songsAndMusic => 'الأغاني والموسيقى';
  @override
  String get spamFolderNote =>
      'تحقق من مجلد الرسائل المزعجة إذا لم تجد البريد خلال بضع دقائق.';
  @override
  String get startLearning => 'ابدأ التعلّم!';
  @override
  String get step1OpenEmail => 'افتح البريد الإلكتروني من عالم كيندر';
  @override
  String get step2ClickLink => 'اضغط على رابط "إعادة تعيين كلمة المرور"';
  @override
  String get step3CreatePassword => 'أنشئ كلمة المرور الجديدة';
  @override
  String get subjectHint => 'ما موضوع استفسارك؟';
  @override
  String get subjectLabel => 'الموضوع *';
  @override
  String get subjectRequiredError => 'يرجى إدخال موضوع';
  @override
  String get subscriptionActivationFailed => 'فشل تفعيل الوصول المميز.';
  @override
  String get subscriptionActiveLabel => 'تم التفعيل';
  @override
  String get subscriptionTitle => 'خطط الوصول';
  @override
  String get tapCorrectAnswer => 'اضغط على الإجابة الصحيحة!';
  @override
  String get tapShapeToFill => 'اضغط على أي شكل أبيض لملئه!';
  @override
  String get termsOfServiceResource => 'شروط الخدمة';
  @override
  String get themeSubtitle => 'فاتح أو داكن أو افتراضي النظام';
  @override
  String get todayLabel => 'اليوم';
  @override
  String get todayWeWillLearn => 'اليوم سنتعلّم عن:';
  @override
  String get todaysPick => 'اختيار اليوم';
  @override
  String get topRated => 'الأعلى تقييمًا';
  @override
  String get tryAgainDifferentInfo => 'حاول مرة أخرى بمعلومات مختلفة';
  @override
  String get tryDifferentSearch => 'جرّب بحثًا أو فئة مختلفة!';
  @override
  String get undo => 'تراجع';
  @override
  String get unexpectedError => 'حدث خطأ غير متوقع';
  @override
  String get unlimitedActivities => 'أنشطة غير محدودة';
  @override
  String get upToThreeChildren => 'حتى 3 أطفال';
  @override
  String get yesLabel => 'نعم';
  @override
  String get noLabel => 'لا';
  @override
  String get authInvalidEmailOrPassword =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة';
  @override
  String get authTwoFactorCodeRequired => 'رمز التحقق الثنائي مطلوب';
  @override
  String get authInvalidTwoFactorCode => 'رمز التحقق الثنائي غير صحيح';
  @override
  String get adminAccountNotFoundMessage => 'تعذر العثور على حساب المشرف';
  @override
  String get notAuthenticatedMessage => 'غير مسجل الدخول';
  @override
  String get requestFailedMessage => 'فشل الطلب';
  @override
  String get networkErrorMessage => 'خطأ في الشبكة';
  @override
  String subscriptionPaymentStatus(String status) => 'حالة الدفع: $status';
  @override
  String get subscriptionLifecycleTitle => 'تفاصيل الوصول';
  @override
  String get subscriptionLifecycleCurrentPlan => 'الوصول الحالي';
  @override
  String get subscriptionLifecycleStatus => 'حالة الوصول';
  @override
  String get subscriptionLifecycleStartedAt => 'تاريخ الشراء';
  @override
  String get subscriptionLifecycleExpiresAt => 'الوصول حتى';
  @override
  String get subscriptionLifecycleCancelAt => 'تم الإيقاف في';
  @override
  String get subscriptionLifecycleWillRenew => 'نوع الوصول';
  @override
  String get subscriptionLifecycleLastPaymentStatus => 'حالة آخر دفعة';
  @override
  String get subscriptionLifecycleProvider => 'مزود الدفع';
  @override
  String get subscriptionHistorySummaryTitle => 'نظرة عامة على الشراء';
  @override
  String get subscriptionEventsTitle => 'أحداث الوصول';
  @override
  String get subscriptionBillingHistoryTitle => 'سجل الشراء';
  @override
  String get subscriptionPaymentAttemptsTitle => 'محاولات الشراء';
  @override
  String get subscriptionBackendSyncNotice =>
      'يتم تحديث حالة الوصول وسجل الشراء من الخادم.';
  @override
  String get subscriptionNoHistoryYet => 'لا توجد سجلات بعد.';
  @override
  String get subscriptionProviderSyncTitle => 'تحديث الشراء';
  @override
  String get subscriptionProviderSyncSubtitle =>
      'نحدّث آخر حالة شراء من مزود الدفع.';
  @override
  String get subscriptionPortalUnavailableTitle => 'أدوات الدفع غير متاحة';
  @override
  String get subscriptionPortalUnavailableSubtitle =>
      'أدوات مزود الدفع غير متاحة حاليًا. حاول مرة أخرى لاحقًا.';
  @override
  String get subscriptionProviderUnavailableTitle => 'مزود الدفع غير متاح';
  @override
  String get subscriptionProviderUnavailableSubtitle =>
      'تعذر الوصول إلى مزوّد الدفع. ستتحدث حالتك عند عودة الخدمة.';
  @override
  String get subscriptionActionRequiredTitle => 'مطلوب إجراء';
  @override
  String get subscriptionActionRequiredSubtitle =>
      'هناك تحقق إضافي مطلوب لإكمال عملية الشراء.';
  @override
  String get subscriptionPaymentFailedTitle => 'فشل الدفع';
  @override
  String get subscriptionPaymentFailedSubtitle =>
      'لم تكتمل عملية الدفع. ما زال الوصول المميز مقفلاً.';
  @override
  String get subscriptionPaymentRefundedTitle => 'تم رد المبلغ';
  @override
  String get subscriptionPaymentRefundedSubtitle => 'تم رد آخر دفعة.';
  @override
  String get subscriptionCanceledTitle => 'تمت إزالة الوصول';
  @override
  String get subscriptionCanceledSubtitle =>
      'تمت إزالة الوصول المميز من هذا الحساب.';
  @override
  String get subscriptionPaymentPendingTitle => 'الشراء قيد الانتظار';
  @override
  String get subscriptionPaymentPendingSubtitle =>
      'ننتظر تأكيد الدفع قبل فتح الوصول مدى الحياة.';
  @override
  String get subscriptionReturnSuccessTitle => 'اكتمل الشراء';
  @override
  String get subscriptionReturnSuccessSubtitle =>
      'أصبح الوصول مدى الحياة جاهزًا لهذا الحساب.';
  @override
  String get subscriptionReturnCanceledTitle => 'تم إلغاء الشراء';
  @override
  String get subscriptionReturnCanceledSubtitle =>
      'لم يتم تحصيل أي مبلغ ولم يتغير وصولك الحالي.';
  @override
  String get subscriptionReturnPortalTitle => 'تمت العودة من أدوات الدفع';
  @override
  String get subscriptionReturnPortalSubtitle =>
      'نحدّث آخر حالة شراء من مزود الدفع.';
  @override
  String get subscriptionReturnPendingTitle => 'الشراء قيد الانتظار';
  @override
  String get subscriptionReturnPendingSubtitle =>
      'سيتم فتح الوصول مدى الحياة بعد تأكيد الدفع.';
  @override
  String get subscriptionInvalidCheckoutUrl => 'رابط الدفع غير صالح';
  @override
  String get subscriptionUnableToLaunchCheckout => 'تعذر فتح صفحة الدفع';
  @override
  String get subscriptionInvalidPortalUrl => 'رابط أدوات الدفع غير صالح';
  @override
  String get subscriptionUnableToOpenPortal => 'تعذر فتح أدوات الدفع';
  @override
  String subscriptionStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return 'نشط';
      case 'canceled':
        return 'ملغي';
      case 'failed':
        return 'فشل';
      case 'past_due':
        return 'متأخر';
      case 'pending_activation':
        return 'بانتظار الشراء';
      case 'pending':
        return 'قيد الانتظار';
      case 'action_required':
        return 'إجراء مطلوب';
      case 'refunded':
        return 'تم رد المبلغ';
      case 'succeeded':
        return 'ناجح';
      case 'paid':
        return 'مدفوع';
      case 'failure':
        return 'إخفاق';
      case 'activation_failed':
        return 'فشل التفعيل';
      case 'checkout_failed':
        return 'فشل الدفع';
      case 'refund_failed':
        return 'فشل رد المبلغ';
      case 'not_applicable':
        return 'غير منطبق';
      case 'refund':
        return 'استرجاع';
      case 'charge':
        return 'تحصيل';
      case 'checkout':
        return 'الدفع';
      case 'portal':
        return 'مزود الدفع';
      case 'billing_portal':
        return 'أدوات الدفع';
      case 'purchase':
        return 'شراء';
      case 'upgrade':
        return 'ترقية';
      case 'access_revoked':
        return 'إزالة الوصول';
      case 'free':
        return 'مجاني';
      default:
        return status
            .replaceAll('_', ' ')
            .split(' ')
            .where((part) => part.isNotEmpty)
            .join(' ');
    }
  }

  @override
  String get updatePassword => 'تحديث كلمة المرور';
  @override
  String get upgradePlan => 'قم بترقية خطتك';
  @override
  String get useAllowedEmail =>
      'استخدم بريد Gmail أو Outlook أو Hotmail أو Live';
  @override
  String get useGmailOrMicrosoftEmail => 'استخدم بريد Gmail أو Microsoft';
  @override
  String get videoAlphabetSong => 'أغنية الحروف';
  @override
  String get videoAnimalFriends => 'أصدقاء الحيوانات';
  @override
  String get videoBuildAndCreate => 'ابنِ وابتكر';
  @override
  String get videoColoringFun => 'مرح التلوين';
  @override
  String get videoKindnessChallenge => 'تحدي اللطف';
  @override
  String get videoMathBasicsFun => 'أساسيات الرياضيات | مرح';
  @override
  String get videoMomoAndMimiArabic => 'مومو وميمي | عربي';
  @override
  String get videoPuzzlePlay => 'لعب الألغاز';
  @override
  String get videoScienceWonders => 'روائع العلوم';
  @override
  String get videoSharingTime => 'وقت المشاركة';
  @override
  String get videoTomAndJerryKeepCalm => 'توم وجيري | ابق هادئًا';
  @override
  String get weAreHereToSupportYou => 'نحن هنا لدعمك';
  @override
  String get wellAskYourParent => 'سنطلب من ولي أمرك!';
  @override
  String get whatDidYouLearn => 'ماذا تعلّمت في هذا الدرس؟';
  @override
  String get whatHappensNext => 'ماذا يحدث بعد ذلك؟';
  @override
  String get whoIsUsingKinderWorld => 'من يستخدم\nعالم كيندر؟';
  @override
  String get xpBonusEarned => '+ 50 نقطة خبرة إضافية!';
  @override
  String get xpBonusLabel => '⭐ +50 نقطة خبرة إضافية';
  @override
  String get xpEarned => 'نقاط الخبرة المكتسبة';
  @override
  String xpGainedToast(int xp) => '⭐ +$xp نقطة خبرة!';
  @override
  String get xpProgress => 'تقدم نقاط الخبرة';
  @override
  String get xpReward => 'مكافأة الخبرة';
  @override
  String get yesterdayLabel => 'أمس';
  @override
  String get youCompletedLesson => 'لقد أكملت الدرس!';
  @override
  String get yourChildId => 'معرّف طفلك';
  @override
  String get yourPlanIncludes => 'ما الذي ستحصل عليه';

  // ── Accessibility ─────────────────────────────────────────────────────────
  @override
  String get accessibilitySettings => 'إمكانية الوصول';

  @override
  String get accessibilitySettingsSubtitle => 'حجم الخط والتباين والعرض';

  @override
  String get accessibilityMode => 'وضع إمكانية الوصول';

  @override
  String get accessibilityModeSubtitle =>
      'تحسين سهولة الاستخدام للأطفال ذوي الاحتياجات المختلفة';

  @override
  String get largeFontMode => 'خط كبير';

  @override
  String get largeFontModeSubtitle => 'يكبّر حجم النص في واجهة الطفل بالكامل';

  @override
  String get highContrastMode => 'تباين عالٍ';

  @override
  String get highContrastModeSubtitle =>
      'ثيم أبيض وأسود بحدود واضحة لرؤية أفضل';

  @override
  String get accessibilityActiveLabel => 'مفعّل';

  @override
  String get accessibilityInactiveLabel => 'معطّل';

  @override
  String get accessibilityParentNote =>
      'هذه الإعدادات تُطبَّق على واجهة الطفل ويتحكم بها ولي الأمر.';

  @override
  String get accessibilityResetAll => 'إعادة تعيين إعدادات إمكانية الوصول';

  @override
  String get accessibilityResetConfirm =>
      'سيؤدي هذا إلى إيقاف جميع ميزات إمكانية الوصول. هل تريد المتابعة؟';

  // ── Mood Tracking ─────────────────────────────────────────────────────────
  @override
  String get moodPickerTitle => 'كيف تشعر الآن؟';
  @override
  String get moodPickerSubtitle => 'اضغط على مزاجك للبدء!';
  @override
  String get moodSaved => 'تم الحفظ';
  @override
  String get moodTodayLabel => 'مزاج اليوم';
  @override
  String get moodWeekLabel => 'مزاج هذا الاسبوع';
  @override
  String get moodNoHistory => 'لا يوجد سجل مزاج بعد';
  @override
  String get moodRecommendationsTitle => 'خصيصاً لك';
  @override
  String get moodRecommendationsSubtitle => 'أنشطة مختارة بناءً على مزاجك';
  @override
  String get moodReportTitle => 'اتجاهات المزاج';
  @override
  String get moodReportSubtitle => 'كيف كان مزاج طفلك';
  @override
  String get moodMostFrequent => 'المزاج الأكثر شيوعاً';
  @override
  String moodEntriesCount(int n) => '$n سجل مزاج';
  @override
  String get moodEncouragementHappy => 'رائع! لنستفيد من مزاجك السعيد!';
  @override
  String get moodEncouragementExcited =>
      'انت متحمس! لنوجه هذه الطاقة نحو شيء ممتع!';
  @override
  String get moodEncouragementCalm => 'انت هادئ ومركز. وقت مثالي للتعلم!';
  @override
  String get moodEncouragementTired =>
      'تشعر بالتعب؟ لنفعل شيئاً خفيفاً وممتعاً.';
  @override
  String get moodEncouragementSad =>
      'لا بأس بالشعور بالحزن. لنفعل شيئاً مريحاً معاً.';
  @override
  String get moodEncouragementAngry => 'لنأخذ نفساً عميقاً ونفعل شيئاً مريحاً.';
  @override
  String get moodNameHappy => 'سعيد';
  @override
  String get moodNameExcited => 'متحمس';
  @override
  String get moodNameCalm => 'هادئ';
  @override
  String get moodNameTired => 'متعب';
  @override
  String get moodNameSad => 'حزين';
  @override
  String get moodNameAngry => 'غاضب';
  @override
  String get moodTodaySubLabel => 'مزاج اليوم';
  @override
  String get puzzleWorldTitle => 'عالم البازل';
  @override
  String get puzzleWorldSubtitle => 'اختر من نوعين من ألعاب البازل الممتعة!';
  @override
  String get puzzleTwoPuzzleStyles => 'نوعان من البازل';
  @override
  String get puzzleTwoPuzzleStylesSubtitle =>
      'بازل الصور الكلاسيكي وبازل التبديل، كلاهما في مكان واحد!';
  @override
  String get puzzleHDPlayTag => 'جودة عالية';
  @override
  String get picturePuzzleTitle => 'بازل الصور';
  @override
  String get picturePuzzleSubtitle => 'رتّب القطع لتكتمل الصورة!';
  @override
  String get puzzleClassicTag => 'كلاسيك';
  @override
  String get shufflePuzzleTitle => 'البازل المبعثر';
  @override
  String get shufflePuzzleSubtitle => 'بدّل القطع المخلوطة لتُعيد بناء الصورة!';
  @override
  String get puzzleNewTag => 'جديد';
  @override
  String get statGrid => 'الشبكة';
  @override
  String get statScore => 'النتيجة';
  @override
  String get statTime => 'الوقت';
  @override
  String get statSolved => 'المحلولة';
  @override
  String get statMoves => 'الحركات';
  @override
  String get statOpen => 'المفتوحة';
  @override
  String get chooseLevelLabel => 'اختيار المستوى';
  @override
  String get howToPlayLabel => 'كيف نلعب';
  @override
  String get statPlaced => 'المُرتَّبة';
  @override
  String get customizeProfile => 'تخصيص الملف الشخصي';
  @override
  String get customizeProfileSubtitle =>
      'اختر صورة رمزية ولونًا وإطارًا مناسبًا لك.';
  @override
  String get frameColors => 'ألوان الإطار';
  @override
  String get frameStyles => 'أنماط الإطار';
  @override
  String get profileStyle => 'شكل الملف الشخصي';
  @override
  String get frameStyleClassic => 'كلاسيكي';
  @override
  String get frameStyleGlow => 'متوهج';
  @override
  String get frameStyleStars => 'نجوم';
  @override
  String get frameStyleShield => 'درع';
  @override
  String get customizationSaved => 'تم حفظ التخصيص';
  @override
  String get lockedLabel => 'مغلق';
  @override
  String get unlockedLabel => 'مفتوح';
  @override
  String unlockAtLevel(int level) => 'يفتح عند المستوى $level';
  @override
  String unlockWithStreak(int streak) => 'يفتح عند سلسلة $streak أيام';
  @override
  String unlockWithActivities(int count) => 'يفتح بعد إكمال $count أنشطة';

  @override
  String get placeholderDash => '-';

  @override
  String get setAsDefault => 'تعيين كافتراضي';

  @override
  String get paymentProviderMethodIdOptional =>
      'معرّف وسيلة الدفع لدى المزود (اختياري)';

  @override
  String get paymentMethodDefaultLabel => 'افتراضي';

  @override
  String aiCompanionSubtitleWithName(String name) =>
      '$name، رفيقك التعليمي الذكي';

  @override
  String get aiBuddyStatusUnavailable => 'غير متاح';

  @override
  String get aiBuddyStatusFallbackOnly => 'وضع بديل فقط';

  @override
  String get aiBuddyFallbackSubtitle =>
      'وضع الأمان مفعّل حتى يتم ربط مزود ذكاء اصطناعي فعلي.';

  @override
  String aiBuddyFallbackSubtitleFor(String name) =>
      '$name، وضع الأمان مفعّل حتى يتم ربط مزود ذكاء اصطناعي فعلي.';

  @override
  String get aiBuddyBannerUnavailableTitle => 'AI Buddy غير متاح';

  @override
  String get aiBuddyBannerFallbackTitle => 'AI Buddy يعمل في وضع الأمان';

  @override
  String get aiBuddyBannerOnlineTitle => 'AI Buddy متصل';

  @override
  String get aiBuddyBannerFallbackDescription =>
      'الردود تأتي من مسار بديل داخل الخادم وليست من مزود نموذج فعلي.';

  @override
  String get aiBuddyBannerOnlineDescription =>
      'الردود تأتي من مزود الذكاء الاصطناعي المهيأ في الخلفية.';

  @override
  String get aiBuddyUnavailableTitle => 'AI Buddy غير متاح الآن';

  @override
  String get aiBuddyNoConversationTitle => 'لا توجد محادثة بعد';

  @override
  String get aiBuddyNoConversationSubtitle =>
      'ابدأ جلسة جديدة للتحدث مع AI Buddy.';

  @override
  String get aiBuddyStartSessionAction => 'ابدأ الجلسة';

  @override
  String get aiBuddyNoMessagesTitle => 'لا توجد رسائل بعد';

  @override
  String get aiBuddyNoMessagesSubtitle =>
      'الجلسة جاهزة، لكن لم يتم إرسال أي رسائل بعد.';

  @override
  String get aiBuddyRefreshAction => 'تحديث';

  @override
  String get aiBuddyUnavailableHint => 'AI Buddy غير متاح الآن';

  @override
  String get aiBuddySafeModeHint => 'AI Buddy يعمل في وضع الأمان';

  @override
  String get aiBuddyNoActiveChildSession => 'لا توجد جلسة طفل نشطة.';

  @override
  String get sttEmptyResult => 'لم أسمعك جيداً — حاول مرة أخرى';

  @override
  String get sttLanguageUnavailable =>
      'التعرّف على الكلام بالعربية غير متاح على هذا الجهاز — اكتب رسالتك بدلاً من ذلك';

  @override
  String get sttOpenLanguageSettings => 'تثبيت اللغة';

  @override
  String get aiBuddySafetyAlertsTitle => 'أمان مساعد الأطفال';

  @override
  String get aiBuddySafetyAlertsEmpty => 'لا توجد تنبيهات أمان بعد';

  @override
  String get aiBuddySafetyAlertsLast7Days => 'خلال آخر ٧ أيام';

  @override
  String get aiBuddySafetyAlertsViewAll => 'أحدث التنبيهات';

  @override
  String get aiBuddyAlertBlocked => 'تم الحظر';

  @override
  String get aiBuddyAlertRedirected => 'تم التوجيه';

  @override
  String get aiBuddyParentAccessRequired =>
      'هذه الشاشة تحتاج حاليًا إلى تسجيل دخول ولي الأمر.';

  @override
  String get gamificationMyBadges => 'شاراتي';

  @override
  String get gamificationDayStreak => 'سلسلة أيام';

  @override
  String get gamificationNoStreak => 'لا توجد سلسلة';

  @override
  String gamificationUnlockedOn(String date) => 'فُتحت في $date';

  @override
  String gamificationXpReward(int xp) => '+$xp نقطة خبرة';

  @override
  String gamificationCompactLevel(int level) => 'م $level';

  @override
  String gamificationCompactStreak(int days) => '$daysي';

  @override
  String gamificationLevelWithEmoji(String emoji, int level) =>
      '$emoji المستوى $level';

  @override
  String get gamificationMaxLevel => 'أقصى مستوى!';

  @override
  String gamificationXpToLevel(int xp, int level) =>
      '$xp نقطة خبرة للوصول إلى المستوى $level';

  @override
  String get gamificationAwesome => 'رائع!';

  @override
  String get achievementsCollectBadgesSubtitle => 'اجمع الشارات وتألق!';

  @override
  String get achievementsUnlockedTitle => 'الإنجازات المفتوحة';

  @override
  String get achievementsUnlockedSubtitle => 'استمر لفتح مزيد من الإنجازات';

  @override
  String get achievementsEmpty => 'لا توجد إنجازات بعد';

  @override
  String get achievementsUpcomingTitle => 'الإنجازات القادمة';

  @override
  String get achievementsUpcomingSubtitle => 'أكمل مزيدًا من الأنشطة لفتحها';

  @override
  String get achievementsAllUnlocked => 'تم فتح جميع الإنجازات!';

  @override
  String achievementTitle(String key) {
    switch (key) {
      case 'achievementFirstLessonTitle':
        return 'أول درس';
      case 'achievementFirstActivityTitle':
        return 'أول نشاط';
      case 'achievementStreak3Title':
        return 'سلسلة 3 أيام';
      case 'achievementStreak7Title':
        return 'بطل الأسبوع';
      case 'achievementStreak30Title':
        return 'بطل الشهر';
      case 'achievementActivities10Title':
        return 'محترف الأنشطة';
      case 'achievementActivities50Title':
        return 'أسطورة الأنشطة';
      case 'achievementLevel5Title':
        return 'بطل المستوى 5';
      case 'achievementXP1000Title':
        return 'جامع 1000 خبرة';
      case 'achievementPerfectScoreTitle':
        return 'درجة كاملة';
      case 'achievementExplorerTitle':
        return 'المستكشف';
      case 'achievementFirstBadgeTitle':
        return 'أول شارة';
      default:
        return key;
    }
  }

  @override
  String achievementDescription(String key) {
    switch (key) {
      case 'achievementFirstLessonDesc':
        return 'أكمل أول درس لك.';
      case 'achievementFirstActivityDesc':
        return 'أكمل أول نشاط لك.';
      case 'achievementStreak3Desc':
        return 'استخدم التطبيق 3 أيام متتالية.';
      case 'achievementStreak7Desc':
        return 'استخدم التطبيق 7 أيام متتالية.';
      case 'achievementStreak30Desc':
        return 'استخدم التطبيق 30 يومًا متتاليًا.';
      case 'achievementActivities10Desc':
        return 'أكمل 10 أنشطة.';
      case 'achievementActivities50Desc':
        return 'أكمل 50 نشاطًا.';
      case 'achievementLevel5Desc':
        return 'صل إلى المستوى 5.';
      case 'achievementXP1000Desc':
        return 'اجمع 1000 نقطة خبرة.';
      case 'achievementPerfectScoreDesc':
        return 'احصل على 100% في اختبار.';
      case 'achievementExplorerDesc':
        return 'جرّب كل فئات المحتوى الأربع.';
      case 'achievementFirstBadgeDesc':
        return 'احصل على أول شارة لك.';
      default:
        return key;
    }
  }

  @override
  String badgeName(String key) {
    switch (key) {
      case 'badgeStarLearnerName':
        return 'المتعلم اللامع';
      case 'badgeStreakHeroName':
        return 'بطل المواظبة';
      case 'badgeActivityChampionName':
        return 'بطل الأنشطة';
      case 'badgeQuizMasterName':
        return 'خبير الاختبارات';
      case 'badgeExplorerName':
        return 'المستكشف';
      case 'badgeLevelMasterName':
        return 'خبير المستويات';
      default:
        return key;
    }
  }

  @override
  String badgeDescription(String key) {
    switch (key) {
      case 'badgeStarLearnerDesc':
        return 'تُمنح عند إكمال أول درس.';
      case 'badgeStreakHeroDesc':
        return 'تُمنح عند الحفاظ على سلسلة 7 أيام.';
      case 'badgeActivityChampionDesc':
        return 'تُمنح عند إكمال 10 أنشطة.';
      case 'badgeQuizMasterDesc':
        return 'تُمنح عند الحصول على درجة كاملة في اختبار.';
      case 'badgeExplorerDesc':
        return 'تُمنح عند استكشاف جميع فئات المحتوى.';
      case 'badgeLevelMasterDesc':
        return 'تُمنح عند الوصول إلى المستوى 5.';
      default:
        return key;
    }
  }

  @override
  String get rewardStoreTitle => 'متجر المكافآت';

  @override
  String get rewardStoreCoinsLabel => 'العملات';

  @override
  String get rewardStoreFilterAll => 'الكل';

  @override
  String get rewardTypeAvatar => 'شخصية';

  @override
  String get rewardTypeFrame => 'إطار';

  @override
  String get rewardTypeBadge => 'شارة';

  @override
  String get rewardTypeSticker => 'ملصق';

  @override
  String get rewardTypeTheme => 'ثيم';

  @override
  String rewardItemName(String itemId) {
    switch (itemId) {
      case 'av_robot':
        return 'روبوت';
      case 'av_unicorn':
        return 'يونيكورن';
      case 'av_astronaut':
        return 'رائد فضاء';
      case 'av_dragon':
        return 'تنين';
      case 'fr_rainbow':
        return 'قوس قزح';
      case 'fr_stars':
        return 'نجوم';
      case 'fr_flowers':
        return 'زهور';
      case 'bd_champion':
        return 'البطل';
      case 'bd_star':
        return 'نجمة';
      case 'bd_rocket':
        return 'صاروخ';
      case 'st_heart':
        return 'قلب';
      case 'st_fire':
        return 'نار';
      case 'st_lightning':
        return 'برق';
      case 'st_diamond':
        return 'ألماسة';
      case 'th_ocean':
        return 'المحيط';
      case 'th_forest':
        return 'الغابة';
      case 'th_galaxy':
        return 'المجرة';
      default:
        return itemId;
    }
  }

  @override
  String get rewardStoreAlreadyOwned => 'تمتلك هذا العنصر بالفعل';

  @override
  String get rewardStoreAlreadyPending => 'يوجد طلب موافقة معلّق لهذا العنصر';

  @override
  String get rewardStoreRequestSent => 'تم إرسال الطلب إلى الوالد';

  @override
  String rewardStoreNeedMoreCoinsMessage(int price, int currentCoins) =>
      'تحتاج إلى $price عملة، والمتوفر لديك $currentCoins';

  @override
  String get rewardStoreRewardRedeemed => 'تم استبدال المكافأة';

  @override
  String get rewardStoreRequestNotFound => 'لم يتم العثور على الطلب';

  @override
  String get rewardStoreItemMissing => 'عنصر المكافأة غير موجود';

  @override
  String get rewardStoreNotEnoughCoinsApproval =>
      'لا توجد عملات كافية للموافقة على هذا الطلب';

  @override
  String rewardStoreItemApproved(String name) => 'تمت الموافقة على $name';

  @override
  String get rewardStoreRequestRejected => 'تم رفض الطلب';

  @override
  String get rewardStoreParentPinMissing =>
      'لم يتم إعداد رقم PIN للوالد. يرجى ضبطه من إعدادات الوالد.';

  @override
  String get rewardStoreParentApprovalTitle => 'موافقة الوالد';

  @override
  String get rewardStoreParentPinLabel => 'أدخل رقم PIN للوالد';

  @override
  String get rewardStoreVerifyAction => 'تحقق';

  @override
  String get rewardStoreParentVerificationSuccess =>
      'تم التحقق من الوالد بنجاح';

  @override
  String get rewardStoreInvalidPin => 'رقم PIN غير صحيح';

  @override
  String get rewardStoreWaitingForParentApproval => 'بانتظار موافقة الوالد';

  @override
  String rewardStoreItemUnequipped(String name) => 'تمت إزالة $name';

  @override
  String rewardStoreItemEquipped(String name) => 'تم تجهيز $name';

  @override
  String rewardStorePendingApprovals(int count) =>
      'طلبات موافقة الوالد ($count)';

  @override
  String get rewardStoreParentUnlock => 'فتح الوالد';

  @override
  String rewardStoreRequestedAt(String dateTime) => 'طُلب في $dateTime';

  @override
  String get rewardStoreRejectAction => 'رفض';

  @override
  String get rewardStoreApproveAction => 'موافقة';

  @override
  String get rewardStoreEquippedLabel => 'المجهز';

  @override
  String rewardStorePriceCoins(int coins) => '$coins عملة';

  @override
  String get rewardStorePendingAction => 'قيد الانتظار...';

  @override
  String get rewardStoreUnequipAction => 'إزالة';

  @override
  String get rewardStoreEquipAction => 'تجهيز';

  @override
  String get rewardStoreRequestParentAction => 'اطلب الوالد';

  @override
  String get rewardStoreNeedMoreCoinsAction => 'تحتاج عملات أكثر';

  @override
  String get rewardStoreRedeemAction => 'استبدال';

  @override
  String get parentSessionMissing =>
      'جلسة الوالد غير موجودة. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get deletedOfflineWillSync =>
      'تم الحذف بدون اتصال. ستتم المزامنة عند عودة الإنترنت.';

  @override
  String get aiBuddyFallbackSummary =>
      'AI Buddy يعمل حاليًا في وضع بديل من الخادم وليس عبر مزود نموذج فعلي.';
  @override
  String get playContentEmptyStateSubtitle =>
      'انشري فيديوهات أو قصصاً أو أنشطة آمنة للأطفال من لوحة المحتوى.';

  @override
  String get playPublishedContent => 'المحتوى المنشور';

  @override
  String get playNoBodyContentYet => 'لا يوجد محتوى منشور بعد.';

  @override
  String get playPublishedQuizzes => 'الاختبارات المنشورة';

  @override
  String get playTypeLesson => 'درس';

  @override
  String get playTypeStory => 'قصة';

  @override
  String get playTypeVideo => 'فيديو';

  @override
  String get playTypeActivity => 'نشاط';

  @override
  String get playVideoSectionTitle => 'الفيديو';

  @override
  String get playWatchVideoAction => 'شاهد الفيديو';

  @override
  String get playVideoLaunchFailed => 'تعذر فتح رابط الفيديو.';

  // ── Activity of the Day ──
  @override
  String activitiesCompletedAmazing(int count) =>
      '🎯 أنهيت $count أنشطة — رائع!';

  @override
  String activityCount(int count) => '$count نشاط متاح';

  @override
  String activityMinutes(int minutes) => '$minutes د';

  @override
  String get activityOfDayCompletedCta => 'تم! +50 نقطة خبرة';

  @override
  String get activityOfDayFindColorsSubtitle =>
      'أشر إلى شيء أحمر، وشيء أزرق، وشيء أخضر.';

  @override
  String get activityOfDayFindColorsTitle => 'دوّر على 3 ألوان';

  @override
  String get activityOfDayFinishCta => 'إنهاء النشاط';

  @override
  String get activityOfDayMissionTitle => 'مهمتك';

  @override
  String get activityOfDayShareSmileSubtitle =>
      'اعمل تصفيقة (high-five) أو قول كلمة لطيفة لحد.';

  @override
  String get activityOfDayShareSmileTitle => 'شارك ابتسامة';

  @override
  String get activityOfDaySpotShapesSubtitle => 'دوّر على دائرة ومربع حواليك.';

  @override
  String get activityOfDaySpotShapesTitle => 'لاحظ شكلين';

  @override
  String get activityOfDayStartCta => 'ابدأ النشاط';

  @override
  String get activityOfDayTimeHint => 'هياخد حوالي 5 دقايق، استمتع!';

  @override
  String get activityOfDayTreasureHuntSubtitle =>
      'دوّر على ألوان وأشكال حواليك';

  @override
  String get activityOfDayTreasureHuntTitle => 'رحلة البحث عن الكنز';

  @override
  String activityXp(int xp) => '$xp نقطة خبرة';

  // ── Admin ──
  @override
  String adminAdminsRemoveRoleConfirm(String roleName) =>
      'إزالة دور $roleName من هذا المسؤول؟';

  @override
  String adminChildrenDetailTitle(String name) => 'تفاصيل الطفل: $name';

  @override
  String get adminCmsAdvancedJsonHelp =>
      'استخدم هذا الحقل فقط للبيانات الإضافية غير المتاحة في النموذج المنظم.';

  @override
  String get adminCmsAdvancedJsonTitle => 'JSON متقدم';

  @override
  String get adminCmsContentSaved => 'تم حفظ المحتوى';

  @override
  String get adminCmsMetadataDifficultyLabel => 'الصعوبة';

  @override
  String get adminCmsMetadataDurationLabel => 'المدة (بالدقائق)';

  @override
  String get adminCmsMetadataFeaturedLabel => 'مميز';

  @override
  String get adminCmsMetadataTagsLabel => 'الوسوم';

  @override
  String get adminCmsOptionAdd => 'إضافة خيار';

  @override
  String get adminCmsOptionRemove => 'إزالة خيار';

  @override
  String get adminCmsPreviewArabicSection => 'معاينة بالعربية';

  @override
  String get adminCmsPreviewEmpty => 'لا يوجد شيء للمعاينة حتى الآن';

  @override
  String get adminCmsPreviewEnglishSection => 'معاينة بالإنجليزية';

  @override
  String get adminCmsPreviewMetadataSection => 'البيانات الوصفية';

  @override
  String get adminCmsPreviewQuestionsSection => 'الأسئلة';

  @override
  String get adminCmsPublishConfirmMessage =>
      'سيصبح هذا العنصر مرئيًا في التطبيق. هل تريد الاستمرار؟';

  @override
  String get adminCmsPublishConfirmTitle => 'نشر المحتوى';

  @override
  String get adminCmsPublishSuccess => 'تم نشر المحتوى';

  @override
  String get adminCmsQuestionAdd => 'إضافة سؤال';

  @override
  String get adminCmsQuestionCorrectAnswerLabel => 'الإجابة الصحيحة';

  @override
  String get adminCmsQuestionExplanationArLabel => 'الشرح بالعربية';

  @override
  String get adminCmsQuestionExplanationEnLabel => 'الشرح بالإنجليزية';

  @override
  String adminCmsQuestionLabel(int number) => 'السؤال $number';

  @override
  String adminCmsQuestionOptionLabel(int number) => 'الخيار $number';

  @override
  String get adminCmsQuestionOptionsLabel => 'خيارات الإجابة';

  @override
  String get adminCmsQuestionPromptArLabel => 'نص السؤال بالعربية';

  @override
  String get adminCmsQuestionPromptEnLabel => 'نص السؤال بالإنجليزية';

  @override
  String get adminCmsQuestionRemove => 'إزالة السؤال';

  @override
  String get adminCmsQuizPreviewAction => 'معاينة الاختبار';

  @override
  String get adminCmsStructuredMetadataTitle => 'بيانات وصفية منظمة';

  @override
  String get adminCmsUnpublishConfirmMessage =>
      'سيتم نقل هذا العنصر إلى المسودات مرة أخرى. هل تريد الاستمرار؟';

  @override
  String get adminCmsUnpublishConfirmTitle => 'إلغاء نشر المحتوى';

  @override
  String get adminCmsUnpublishSuccess => 'تم نقل المحتوى إلى المسودات';

  @override
  String get adminCmsValidationBodyArRequired =>
      'النص بالعربية مطلوب قبل النشر';

  @override
  String get adminCmsValidationBodyEnRequired =>
      'النص بالإنجليزية مطلوب قبل النشر';

  @override
  String get adminCmsValidationInvalidAgeGroup =>
      'استخدم فئة عمرية مثل 5-7 أو 8+';

  @override
  String get adminCmsValidationInvalidJsonList =>
      'يجب أن يكون JSON الاختبار المتقدم على هيئة قائمة (list)';

  @override
  String get adminCmsValidationInvalidJsonObject =>
      'يجب أن تكون البيانات الوصفية المتقدمة على هيئة كائن JSON (object)';

  @override
  String get adminCmsValidationInvalidJsonSyntax => 'أدخل JSON صحيح قبل الحفظ';

  @override
  String get adminCmsValidationInvalidUrl => 'أدخل رابط http أو https صحيح';

  @override
  String get adminCmsValidationQuestionCorrectAnswerRequired =>
      'اختر إجابة صحيحة لكل سؤال';

  @override
  String get adminCmsValidationQuestionOptionTextRequired =>
      'كل خيار إجابة يحتاج إلى نص';

  @override
  String get adminCmsValidationQuestionOptionsRequired =>
      'كل سؤال يحتاج إلى خيارين على الأقل';

  @override
  String get adminCmsValidationQuestionPromptRequired =>
      'كل سؤال يحتاج إلى نص بالإنجليزية أو العربية';

  @override
  String get adminCmsValidationQuestionRequired =>
      'أضف سؤالًا واحدًا على الأقل قبل النشر';

  @override
  String get adminCmsValidationTitleArRequired => 'العنوان بالعربية مطلوب';

  @override
  String get adminCmsValidationTitleEnRequired => 'العنوان بالإنجليزية مطلوب';

  @override
  String adminPaginationSummary(int page, int totalPages, int total) =>
      'صفحة $page من $totalPages • $total سجل';

  @override
  String adminRoleStats(int permissionCount, int adminCount) =>
      '$permissionCount صلاحية • $adminCount مسؤول';

  @override
  String adminSupportMessagesCount(int count) => '$count رسالة';

  @override
  String adminUsersDetailTitle(String email) => 'تفاصيل المستخدم: $email';

  // ── AI Buddy Responses ──
  @override
  String get aiDefaultResponse =>
      'ده حاجة حلوة! قولّي كمان. أنا هنا لمساعدتك تتعلم وتستمتع كل يوم!';

  @override
  String get aiGameResponse =>
      'يااه، ألعاب! 🎮 جرّب "Puzzle Builder" في قسم المهارات. لعبة حلوة وبتقوّي عقلك!';

  @override
  String get aiMathResponse =>
      'أنا كمان بحب الرياضيات! 🔢 جرّب ده: 3 + 5 = ؟ تيجي نلعب لعبة أرقام سريعة؟';

  @override
  String get aiQuickActionFactResponse =>
      '🧠 تعرف إن الأخطبوط له 3 قلوب ودمّه أزرق؟ الطبيعة عجيبة!';

  @override
  String get aiQuickActionFallbackResponse => 'عندي حاجة حلوة لك!';

  @override
  String get aiQuickActionGameResponse =>
      '🎮 جرّب "Puzzle Challenge" دلوقتي. بتقوّي مهارتك في حل المشاكل!';

  @override
  String get aiQuickActionLessonResponse =>
      '📚 أنا أنصحك بـ"Numbers Adventure". مناسب لمستواك وممتع جدًا!';

  @override
  String get aiQuickActionMotivationResponse =>
      '⭐ أنت بتعمل حاجة رائعة! كل حاجة جديدة تتعلمها بتقوّي عقلك. يلا كمّل!';

  @override
  String get aiQuickActionStoryResponse =>
      '📖 حكاية سريعة: سامي المستكشف العلمي لقى جرعة سحرية... بس كانت بس عصير برتقال! 😄';

  @override
  String get aiSadResponse =>
      'أنا حزين إنك حاسس كده 💙. مفيش مشكلة إن حاسيسك تكون كبيرة. تحب حاجة تفرحك؟';

  @override
  String get aiStoryResponse =>
      'في يوم من الأيام في عالم كيندر، مستكشف صغير وشجاع اكتشف إن التعلّم هو أعظم مغامرة على الإطلاق. ✨';

  @override
  String get aiTiredResponse =>
      'الراحة مهمة كمان 😴. جرّب نشاط هادئ بسيط زي التلوين النهارده.';

  @override
  String get aiWelcomeGreeting =>
      'أهلًا! أنا كيندر، صاحبك في التعلّم. أساعدك إزاي النهارده؟';

  // ── Misc ──
  @override
  String get alertLabel => 'تنبيه';

  @override
  String buildLabel(String buildNumber) => 'الإصدار $buildNumber';

  // ── Child Profile Setup ──
  @override
  String get childProfileAvatarSubtitle => 'اختر شخصية مرحة تمثل طفلك';

  @override
  String get childProfileAvatarTitle => 'اختر صورة رمزية';

  @override
  String get childProfileBasicInfoSubtitle =>
      'ده بيساعدنا نخصص تجربة التعلّم له';

  @override
  String get childProfileBasicInfoTitle => 'قولّنا عن طفلك';

  @override
  String get childProfileInterestsSubtitle => 'اختر حتى 5 اهتمامات (اختياري)';

  @override
  String get childProfileInterestsTitle => 'إيه اهتمامات طفلك؟';

  @override
  String get childProfilePicturePasswordSubtitle => 'اختر 3 صور هيتذكرها طفلك';

  @override
  String get childProfilePicturePasswordTitle => 'اعمل كلمة سر بالصور';

  @override
  String completeActivitiesToday(int n) => 'أكمل $n أنشطة اليوم';

  @override
  String couldNotLoadColoringPage(String error) =>
      'تعذر تحميل صفحة التلوين: $error';

  @override
  String daysAgoCount(int count) =>
      'منذ ${_arCount(count, 'يوم', 'يومين', 'أيام', 'يومًا')}';

  @override
  String minutesAgoCount(int count) =>
      'منذ ${_arCount(count, 'دقيقة', 'دقيقتين', 'دقائق', 'دقيقة')}';

  @override
  String hoursAgoCount(int count) =>
      'منذ ${_arCount(count, 'ساعة', 'ساعتين', 'ساعات', 'ساعة')}';

  /// Arabic counted noun: يوم، يومين، 3 أيام، 11 يومًا.
  static String _arCount(
          int n, String one, String two, String few, String many) =>
      n == 1
          ? one
          : n == 2
              ? two
              : (n >= 3 && n <= 10)
                  ? '$n $few'
                  : '$n $many';

  // ── Gamification ──
  @override
  String get gamificationAchievementUnlocked => 'تم فتح إنجاز جديد!';

  @override
  String get gamificationAchievementsUnlocked => 'الإنجازات المفتوحة';

  @override
  String get gamificationActivitiesCompleted => 'الأنشطة المكتملة';

  @override
  String get gamificationBadgesEarned => 'الشارات المكتسبة';

  @override
  String get gamificationCurrentStreak => 'التتابع الحالي';

  @override
  String get gamificationLevelLabel => 'المستوى';

  @override
  String gamificationLevelTitle(int level) => 'المستوى $level';

  @override
  String get gamificationLevelUp => 'ترقية مستوى!';

  @override
  String get gamificationNoAchievementsYet =>
      'لا توجد إنجازات حتى الآن — استمر في الاستكشاف!';

  @override
  String get gamificationNoBadgesYet => 'لا توجد شارات حتى الآن — يلا كمّل!';

  @override
  String get gamificationParentSnapshot => 'لقطة سريعة لتقدّم الطفل';

  @override
  String get gamificationParentSnapshotSubtitle =>
      'نظرة عامة على نظام التحفيز لهذا الطفل';

  @override
  String get gamificationProgressSection => 'التقدّم';

  @override
  String get gamificationRecentBadges => 'الشارات الأخيرة';

  @override
  String get gamificationSeeAllAchievements => 'عرض كل الإنجازات';

  @override
  String get gamificationStreakLabel => 'أيام متتالية';

  @override
  String get gamificationSubtitle => 'تابع تقدّمك واكسب جوائز!';

  @override
  String get gamificationTitle => 'إنجازاتي';

  @override
  String get gamificationTotalXp => 'إجمالي نقاط الخبرة';

  @override
  String get gamificationViewAll => 'عرض الكل';

  @override
  String get gamificationXpLabel => 'نقاط الخبرة';

  @override
  String gamificationXpToNext(int xp) => '$xp نقطة خبرة للمستوى التالي';

  @override
  String get inactiveLabel => 'غير نشط';

  @override
  String interactiveFillDisabled(String error) => 'تم تعطيل التفاعل: $error';

  @override
  String get labelId => 'المعرّف';

  // ── Legal Pages ──
  @override
  String get legalCoppaFooterText =>
      'الأهل في السيطرة دايمًا، والأطفال في أمان.';

  @override
  String get legalCoppaHeroSubtitle => 'مصمم للأطفال بعناية وحماية إضافية.';

  @override
  String get legalCoppaHeroTitle => 'الأطفال أولًا';

  @override
  String get legalCoppaSectionTitle => 'الالتزام بمعيار COPPA';

  @override
  String get legalPrivacyFooterText => 'استخدام شفاف للبيانات، دايمًا.';

  @override
  String get legalPrivacyHeroSubtitle =>
      'نجمع فقط ما نحتاجه لمساعدة طفلك على النمو.';

  @override
  String get legalPrivacyHeroTitle => 'بياناتك تحت سيطرتك';

  @override
  String get legalPrivacySectionTitle => 'تفاصيل الخصوصية';

  @override
  String get legalTermsFooterText => 'نحمي عائلتك ونوضّح كل شيء بكل بساطة.';

  @override
  String get legalTermsHeroSubtitle => 'إزاي بنحافظ على عالم كيندر آمن وودود.';

  @override
  String get legalTermsHeroTitle => 'قواعد واضحة وبسيطة';

  @override
  String get legalTermsSectionTitle => 'اتفاقيتك معنا';

  // ── Lesson ──
  @override
  String get lessonAnswerOptionA => 'الإجابة أ';

  @override
  String get lessonAnswerOptionB => 'الإجابة ب';

  @override
  String get lessonAnswerOptionC => 'الإجابة ج';

  @override
  String get lessonContentFallback =>
      'هنا يظهر محتوى الدرس الأساسي، وقد يشمل نصوصًا أو صورًا أو فيديوهات أو أنشطة تفاعلية.';

  @override
  String levelBadge(int level) => 'مستوى $level';

  @override
  String levelBubble(int level) => 'مستوى $level';
  @override
  String get childGoodMorning => 'صباح الخير،';
  @override
  String get childGoodAfternoon => 'مساء الخير،';
  @override
  String get childGoodEvening => 'مساء الخير،';

  @override
  String messageSentToParent(String email) =>
      'أرسلنا رسالة لوالدك/والدتك على\n$email';

  @override
  String minutesShort(int minutes) => '$minutes د';

  @override
  String hoursShort(int hours) => '$hours س';

  @override
  String hoursPerDayShort(int hours) => '$hours س يوميًا';

  @override
  String get accessibilityPreviewLabel => 'معاينة';

  @override
  String get accessibilityPreviewGreeting => 'أهلًا يا عمر! 👋';

  @override
  String get accessibilityPreviewSubtitle => 'هيّا نتعلّم شيئًا جديدًا اليوم';

  @override
  String get accessibilityPreviewAction => 'ابدأ التعلّم';

  @override
  String lessonNeedsFirst(String lesson) => 'أكمل درس "$lesson" أولًا';

  @override
  String videoWatchFirst(String time) => 'شاهد الفيديو أولًا · $time';

  @override
  String get videoGoToQuiz => 'إلى الاختبار';

  @override
  String get notAvailable => 'غير متاح';

  @override
  String planActivated(String planName) => 'تم تفعيل $planName.';

  @override
  String planChildProfiles(int count) => 'حتى $count ملف طفل';

  @override
  String get pleaseEnterChildName => 'من فضلك أدخل اسم طفلك';

  @override
  String resetLinkSentTo(String email) =>
      'أرسلنا رابط إعادة تعيين كلمة المرور إلى\n$email';

  @override
  String skillVideoAdvanced(String skill) => '$skill متقدم';

  @override
  String skillVideoBasics(String skill) => 'أساسيات $skill';

  @override
  String skillVideoFun(String skill) => '$skill بطريقة ممتعة';

  @override
  String skillVideoMastering(String skill) => 'احترف $skill';

  @override
  // Only shown from 3 days up: 3-10 take the plural, 11+ the singular.
  String streakDaysStrong(int streak) => streak <= 10
      ? '⚡ $streak أيام متتالية، واصل!'
      : '⚡ $streak يومًا متتاليًا، واصل!';

  // Arabic counts: 1 and 2 have their own forms, 3-10 take the plural,
  // 11 and above go back to the singular.
  @override
  String streakDaysBadge(int streak) {
    if (streak == 1) return 'يوم واحد';
    if (streak == 2) return 'يومان';
    if (streak <= 10) return '$streak أيام';
    return '$streak يومًا';
  }

  @override
  String streakOnFire(int streak) => '🏆 تتابع 7 أيام أو أكثر — أنت مشتعل!';

  @override
  String versionBuildLabel(String version, String build) =>
      'الإصدار $version (بناء $build)';

  @override
  String versionLabel(String version) => 'الإصدار $version';

  @override
  String xpDisplay(int xp) => '⭐ $xp نقطة خبرة';

  @override
  String xpToNextLevel(int xp) => '$xp للمستوى التالي';

  @override
  String xpValue(int xp) => '$xp نقطة خبرة';
}
