class AssetsManager {
  AssetsManager._();

  static const String _images = 'assets/images';
  static const String _icons = 'assets/icons';

  // Brand / images
  static const String languageLogo = '$_images/language_logo.svg';
  static const String appLogo = '$_images/logo.png';
  static const String splashLogo = '$_images/logo.svg';
  static const String splashLogoMark =
      '$_images/april__Instagram_Post__45____1_-removebg-preview.png';
  static const String splashBackground =
      '$_images/ChatGPT Image Aug 16, 2026, 12_48_05 AM.png';
  static const String splashIntro = '$_images/Intro.png';
  static const String academicLogo = '$_images/academic.png';
  static const String chevronIcon = '$_images/chevron_icon.svg';
  static const String emailIllustration = '$_images/email.png';
  static const String onboarding1 = '$_images/onboarding1.png';
  static const String onboarding2 = '$_images/onboarding2.png';
  static const String onboarding3 = '$_images/onboarding3.png';
  static const String homeBanner = '$_images/banner.png';
  static const String avatar = '$_images/avatar.png';

  /// Legacy key — aliases the clean education default (not digital marketing).
  static const String courseThumbnail = coursePlaceholderDefault;

  /// Category-aware course cover fallbacks (local assets only).
  static const String coursePlaceholderDefault = '$_images/service1.png';
  static const String coursePlaceholderProgramming = '$_images/service5.png';
  static const String coursePlaceholderDesign = '$_icons/course_image_1.png';
  static const String coursePlaceholderBusiness = '$_icons/course_image_2.png';
  static const String coursePlaceholderLanguages = '$_images/service3.png';
  static const String coursePlaceholderMathematics = '$_images/service2.png';

  // Flags (Arabic language uses the Jordan flag — الأردن)
  static const String flagArabic = '$_icons/flag_arabic.svg';
  static const String flagJordan = flagArabic;
  static const String flagEnglish = '$_icons/flag_english.svg';

  // Auth / shared icons
  static const String emailIcon = '$_icons/email_icon.svg';
  static const String passwordIcon = '$_icons/password_icon.svg';
  static const String hidePasswordIcon = '$_icons/hide_password_icon.svg';
  static const String phoneIcon = '$_icons/phone_icon.svg';
  static const String profileIcon = '$_icons/profile_icon.svg';
  static const String editIcon = '$_icons/edit_icon.svg';
  static const String homeIcon = '$_icons/home_icon.svg';
  static const String bottomFlower = '$_icons/bottom_flower.png';

  // Home / navigation
  static const String notificationIcon = '$_icons/notification_icon.svg';
  static const String supportIcon = '$_icons/support_icon.svg';
  static const String chatIcon = '$_icons/chat.svg';
  static const String searchIcon = '$_icons/search_icon.svg';
  static const String heartIcon = '$_icons/heart_icon.svg';
  static const String starIcon = '$_icons/star_icon.svg';
  static const String playIcon = '$_icons/play_icon.svg';
  static const String briefcaseIcon = '$_icons/briefcase_icon.svg';
  static const String checklistIcon = '$_icons/checklist_icon.svg';
  static const String bookIcon = '$_icons/book_icon.svg';
  static const String penIcon = '$_icons/pen_icon.svg';
  static const String draftingIcon = '$_icons/drafting_icon.svg';
  static const String navActiveIndicator = '$_icons/nav_active_indicator.png';
  static const String courseImage1 = '$_icons/course_image_1.png';
  static const String courseImage2 = '$_icons/course_image_2.png';

  // Chat / support
  static const String chatEmptyIllustration =
      '$_images/chat_empty_illustration.png';
  static const String sendIcon = '$_icons/send_icon.svg';
  static const String attachmentIcon = '$_icons/attachment_icon.svg';
  static const String micIcon = '$_icons/mic_icon.svg';

  // Notifications
  static const String notificationsEmptyIllustration =
      '$_images/notifications_empty_illustration.png';

  // Course details
  static const String shareIcon = '$_icons/share_icon.svg';
  static const String playFillIcon = '$_icons/play_fill_icon.svg';
  static const String pdfIcon = '$_icons/pdf_icon.svg';
  static const String pdfPage1 = '$_icons/pdf1.png';
  static const String pdfPage2 = '$_icons/pdf2.png';
  static const String pdfPage3 = '$_icons/pdf3.png';
  static const String pdfPage4 = '$_icons/pdf4.png';
  static const String documentIcon = '$_icons/document_icon.svg';
  static const String medalStarIcon = '$_icons/medal_star_icon.svg';
  static const String videoIcon = '$_icons/video_icon.svg';
  static const String videoBadgeIcon = '$_icons/video.svg';
  static const String videoPlayIcon = '$_icons/video_play_icon.svg';
  static const String eyeIcon = '$_icons/eye_icon.svg';
  static const String clockIcon = '$_icons/clock_icon.svg';
  static const String lockIcon = '$_icons/lock_icon.svg';
  static const String checkOneIcon = '$_icons/icon-park-solid_check-one.svg';
  static const String quizChecklistIcon = '$_icons/checklist_9741176 1.svg';
  static const String assignmentUploadIcon = '$_icons/upload_16116800 3.svg';
  static const String playFillMingcute = '$_icons/mingcute_play-fill.svg';
  static const String skip15BackIcon = '$_icons/load_16787676 1.svg';
  static const String skip15ForwardIcon = '$_icons/load_16787676 2.svg';
  static const String fullscreenIcon = '$_icons/maximize_10513531 1.svg';
  static const String downloadIcon = '$_icons/ci_download.svg';
  static const String teacherAvatar = '$_images/teacher_avatar.png';
  static const String userAvatar = '$_images/user_avatar.png';
  /// Default poster when a lesson/chat video has no API or Bunny thumbnail.
  static const String videoThum = coursePlaceholderDesign;

  // Checkout / orders
  static const String uploadIcon = '$_icons/upload.svg';
  static const String copyIcon = '$_icons/solar_copy-linear.svg';
  static const String orderSuccessIllustration =
      '$_images/order_success_illustration.png';
  static const String learningEmptyIllustration =
      '$_images/learning_empty_illustration.png';

  // Quiz / course completion
  static const String quizIntroIllustration =
      '$_images/quiz_intro_illustration.png';
  static const String quizResultIllustration =
      '$_images/quiz_result_illustration.png';
  static const String courseCompletionIllustration =
      '$_images/course_completion_illustration.png';
  static const String ratingThanksIllustration =
      '$_images/rating_thanks_illustration.png';
  static const String certificateImage = '$_images/certificate.png';
  static const String assignmentGradedIllustration =
      '$_images/assignment_graded_illustration.png';
  static const String shareNodesIcon = '$_icons/share_nodes_icon.svg';

  // Payment methods
  static const String cliqLogo = '$_images/cliq.png';
  static const String zainLogo = '$_images/zein.png';

  // Services
  static const String serviceUniversityProjects = '$_images/service1.png';
  static const String serviceThesisProofreading = '$_images/service2.png';
  static const String servicePrivateLessons = '$_images/service3.png';
  static const String servicePowerpoint = '$_images/service4.png';
  static const String serviceVariousCourses = '$_images/service5.png';
  static const String serviceStudentRegistration = '$_images/service6.png';
  static const String ordersEmptyIllustration =
      '$_images/orders_empty_illustration.png';

  // Profile / account
  static const String languageSolidIcon = '$_icons/clarity_language-solid.svg';
  static const String favoritesIcon = '$_icons/heart_16118322 1.svg';
  static const String awardIcon = '$_icons/award.svg';
  static const String giftIcon = '$_icons/gift_9446424 1.svg';
  static const String notificationBellIcon =
      '$_icons/notification_9622771 2.svg';
  static const String faqQuestionIcon = '$_icons/question_10520709 1.svg';
  static const String termsDocumentIcon = '$_icons/solar_document-bold.svg';
  static const String privacyShieldIcon = '$_icons/shield_10520724 1.svg';
  static const String contactMailIcon = '$_icons/mail_9446662 1.svg';
  static const String instagramIcon = '$_icons/instagram_4817699 1.svg';
  static const String whatsappIcon = '$_icons/ri_whatsapp-fill.svg';
  static const String universityIcon = '$_icons/basil_university-solid.svg';
  static const String deleteAccountIcon = '$_icons/remove-friend_9432261 1.svg';
  static const String biznaLogo = '$_icons/belive.svg';
  static const String logoutIcon = '$_icons/majesticons_logout-half-circle.svg';
  static const String logoutIllustration = '$_icons/exxit.png';
  static const String deleteAccountIllustration =
      '$_icons/Frame 1984080436.png';
  static const String favoritesEmptyIllustration =
      '$_icons/ChatGPT Image Aug 7, 2026, 04_02_15 AM (3) 1.png';
  static const String certificateCapIllustration =
      '$_icons/ChatGPT Image Aug 7, 2026, 04_03_38 AM (1) 1.png';
  static const String referralIllustration =
      '$_icons/ChatGPT Image Aug 7, 2026, 04_03_39 AM (5) 1.png';
  static const String termsIllustration = '$_icons/terms.png';
  static const String contactIllustration =
      '$_icons/Rectangle 34625790.png';
  static const String faqsIllustration = '$_icons/Rectangle 34625791.png';
  static const String privacyIllustration =
      '$_icons/Rectangle 34625792.png';
}
