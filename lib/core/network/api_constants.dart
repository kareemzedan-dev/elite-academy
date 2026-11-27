class ApiConstants {
  ApiConstants._();

  /// Public marketing / share site.
  static const String websiteUrl = 'https://elite-academia.site';

  /// REST + Socket.IO origin (do not include `/health` — that is only a probe).
  static const String baseUrl = 'https://api.elite-academia.site';

  static const String apiPrefix = '/api';

  // Auth
  static const String authLogin = '$apiPrefix/auth/login';
  static const String authRegister = '$apiPrefix/auth/register';
  static const String authGuest = '$apiPrefix/auth/guest';
	static const String authLogout = '$apiPrefix/auth/logout';
  static const String authDeviceTokens = '$apiPrefix/auth/device-tokens';
  static const String authForgotPassword = '$apiPrefix/auth/forgot-password';
  static const String authVerifyOtp = '$apiPrefix/auth/verify-otp';
  static const String authResendOtp = '$apiPrefix/auth/resend-otp';
  static const String authResetPassword = '$apiPrefix/auth/reset-password';
  static const String authMe = '$apiPrefix/auth/me';

  // Guest
  static const String guestCategories = '$apiPrefix/guest/categories';
  static const String guestCourses = '$apiPrefix/guest/courses';
  static String guestCourseById(String id) => '$apiPrefix/guest/courses/$id';
  static String guestCourseReviews(String id) =>
      '$apiPrefix/guest/courses/$id/reviews';
  static const String guestServiceCategories =
      '$apiPrefix/guest/service-categories';
  static const String guestServices = '$apiPrefix/guest/services';
  static String guestServiceById(String id) => '$apiPrefix/guest/services/$id';
  static const String guestFaqs = '$apiPrefix/guest/faqs';
  static String guestStaticPage(String slug) =>
      '$apiPrefix/guest/static-pages/$slug';
  static const String guestContactSettings =
      '$apiPrefix/guest/settings/contact';
  static const String guestPaymentSettings =
      '$apiPrefix/guest/settings/payment';
  static const String guestBanners = '$apiPrefix/guest/banners';
  static const String guestCertificateVerify =
      '$apiPrefix/guest/certificates/verify';

  // Student profile
  static const String studentProfile = '$apiPrefix/student/profile';
  static const String studentProfileAvatar =
      '$apiPrefix/student/profile/avatar';
  static const String studentProfilePassword =
      '$apiPrefix/student/profile/password';
  static const String studentProfileLanguage =
      '$apiPrefix/student/profile/language';
  static const String studentProfileNotificationPrefs =
      '$apiPrefix/student/profile/notification-prefs';
  static const String studentProfileReferral =
      '$apiPrefix/student/profile/referral';

  // Student catalog / learning
  static const String studentCategories = '$apiPrefix/student/categories';
  static const String studentCourses = '$apiPrefix/student/courses';
  static String studentCourseById(String id) =>
      '$apiPrefix/student/courses/$id';
  static String studentCourseReviews(String id) =>
      '$apiPrefix/student/courses/$id/reviews';
  static const String studentEnrollments = '$apiPrefix/student/enrollments';
  static String studentEnrollmentById(String id) =>
      '$apiPrefix/student/enrollments/$id';
  static const String studentFavorites = '$apiPrefix/student/favorites';
  static String studentUnfavorite(String courseId) =>
      '$apiPrefix/student/favorites/$courseId';
  static const String studentCertificates = '$apiPrefix/student/certificates';
  static String studentCertificateById(String id) =>
      '$apiPrefix/student/certificates/$id';

  // Lessons
  static String studentLessonById(String id) =>
      '$apiPrefix/student/lessons/$id';
  static String studentLessonProgress(String id) =>
      '$apiPrefix/student/lessons/$id/progress';
  static String studentLessonNotes(String id) =>
      '$apiPrefix/student/lessons/$id/notes';
  static String studentLessonQuestions(String id) =>
      '$apiPrefix/student/lessons/$id/questions';
  static String studentLessonAttachments(String id) =>
      '$apiPrefix/student/lessons/$id/attachments';

  // Quizzes
  static String studentQuizById(String id) =>
      '$apiPrefix/student/quizzes/$id';
  static String studentQuizAttempts(String id) =>
      '$apiPrefix/student/quizzes/$id/attempts';
  static String studentQuizAttemptById(String id) =>
      '$apiPrefix/student/quiz-attempts/$id';

  // Assignments
  static String studentAssignmentById(String id) =>
      '$apiPrefix/student/assignments/$id';
  static String studentAssignmentSubmissions(String id) =>
      '$apiPrefix/student/assignments/$id/submissions';
  static String studentAssignmentSubmissionById(String id) =>
      '$apiPrefix/student/assignment-submissions/$id';

  // Orders
  static const String studentOrders = '$apiPrefix/student/orders';
  static const String studentOrderRequestFile =
      '$apiPrefix/student/orders/request-file';
  static String studentOrderById(String id) => '$apiPrefix/student/orders/$id';
  static String studentOrderAcceptQuote(String id) =>
      '$apiPrefix/student/orders/$id/accept-quote';
  static String studentOrderRejectQuote(String id) =>
      '$apiPrefix/student/orders/$id/reject-quote';
  static String studentOrderPaymentReceipt(String id) =>
      '$apiPrefix/student/orders/$id/payment-receipt';
  static String studentOrderFreeEditRequests(String id) =>
      '$apiPrefix/student/orders/$id/free-edit-requests';
  static String studentOrderCancel(String id) =>
      '$apiPrefix/student/orders/$id/cancel';

  // Notifications
  static const String studentNotifications =
      '$apiPrefix/student/notifications';
  static const String studentNotificationsUnreadCount =
      '$apiPrefix/student/notifications/unread-count';
  static const String studentNotificationsReadAll =
      '$apiPrefix/student/notifications/read-all';
  static String studentNotificationRead(String id) =>
      '$apiPrefix/student/notifications/$id/read';

  static const String instructorNotifications =
      '$apiPrefix/instructor/notifications';
  static const String instructorNotificationsUnreadCount =
      '$apiPrefix/instructor/notifications/unread-count';
  static const String instructorNotificationsReadAll =
      '$apiPrefix/instructor/notifications/read-all';
  static String instructorNotificationRead(String id) =>
      '$apiPrefix/instructor/notifications/$id/read';

  static const String adminNotifications = '$apiPrefix/admin/notifications';
  static const String adminNotificationsUnreadCount =
      '$apiPrefix/admin/notifications/unread-count';
  static const String adminNotificationsReadAll =
      '$apiPrefix/admin/notifications/read-all';
  static String adminNotificationRead(String id) =>
      '$apiPrefix/admin/notifications/$id/read';

  // Chat
  static const String studentChatConversation =
      '$apiPrefix/student/chat/conversation';
  static const String studentChatMessages =
      '$apiPrefix/student/chat/conversation/messages';
  static const String studentChatRead =
      '$apiPrefix/student/chat/conversation/read';
  static const String studentChatAttachmentImage =
      '$apiPrefix/student/chat/conversation/attachments/image';
  static const String studentChatAttachmentVideo =
      '$apiPrefix/student/chat/conversation/attachments/video';
  static const String studentChatAttachmentDocument =
      '$apiPrefix/student/chat/conversation/attachments/document';
  static const String studentChatAttachmentAudio =
      '$apiPrefix/student/chat/conversation/attachments/audio';
  static const String studentChatVoice =
      '$apiPrefix/student/chat/conversation/voice';
  static const String studentChatInstructorConversations =
      '$apiPrefix/student/chat/instructor-conversations';
  static String studentChatInstructorMessages(String id) =>
      '$studentChatInstructorConversations/$id/messages';
  static String studentChatInstructorRead(String id) =>
      '$studentChatInstructorConversations/$id/read';
  static String studentChatInstructorAttachment(String id, String kind) =>
      '$studentChatInstructorConversations/$id/attachments/$kind';
  static String studentChatInstructorVoice(String id) =>
      '$studentChatInstructorConversations/$id/voice';
  static const String studentChatServiceConversations =
      '$apiPrefix/student/chat/service-conversations';
  static String studentChatServiceMessages(String id) =>
      '$studentChatServiceConversations/$id/messages';
  static String studentChatServiceRead(String id) =>
      '$studentChatServiceConversations/$id/read';
  static String studentChatServiceAttachment(String id, String kind) =>
      '$studentChatServiceConversations/$id/attachments/$kind';
  static String studentChatServiceVoice(String id) =>
      '$studentChatServiceConversations/$id/voice';

  /// Socket.IO origin (no `/api` prefix).
  static String get socketBaseUrl {
    final uri = Uri.parse(baseUrl);
    return uri.origin;
  }

  // Services
  static const String studentServices = '$apiPrefix/student/services';
  static String studentServiceById(String id) =>
      '$apiPrefix/student/services/$id';

  // Instructor analytics
  static const String instructorAnalyticsOverview =
      '$apiPrefix/instructor/analytics/overview';
  static const String instructorAnalyticsCourses =
      '$apiPrefix/instructor/analytics/courses';
  static const String instructorAnalyticsEngagement =
      '$apiPrefix/instructor/analytics/engagement';
  static const String instructorAnalyticsAssessments =
      '$apiPrefix/instructor/analytics/assessments';
}
