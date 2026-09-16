import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/auth/auth_session_cleanup.dart';
import 'package:elite_academy/core/network/api_client.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/storage/assessment_progress_store.dart';
import 'package:elite_academy/features/assignment/data/datasources/assignment_remote_data_source.dart';
import 'package:elite_academy/features/assignment/data/datasources/assignment_remote_data_source_impl.dart';
import 'package:elite_academy/features/assignment/data/repositories/assignment_repository_impl.dart';
import 'package:elite_academy/features/assignment/domain/repositories/assignment_repository.dart';
import 'package:elite_academy/features/assignment/domain/usecases/get_assignment_submission_usecase.dart';
import 'package:elite_academy/features/assignment/domain/usecases/get_assignment_usecase.dart';
import 'package:elite_academy/features/assignment/domain/usecases/submit_assignment_usecase.dart';
import 'package:elite_academy/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:elite_academy/features/authentication/data/datasources/auth_remote_data_source_impl.dart';
import 'package:elite_academy/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';
import 'package:elite_academy/features/authentication/domain/usecases/forgot_password_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/get_current_user_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/guest_session_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/login_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/logout_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/register_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/resend_otp_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/reset_password_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/verify_otp_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:elite_academy/features/catalog/data/datasources/catalog_remote_data_source_impl.dart';
import 'package:elite_academy/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:elite_academy/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_banners_usecase.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_categories_usecase.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_course_by_id_usecase.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_course_reviews_usecase.dart';
import 'package:elite_academy/features/catalog/domain/usecases/get_courses_usecase.dart';
import 'package:elite_academy/features/certificate/data/datasources/certificates_remote_data_source.dart';
import 'package:elite_academy/features/certificate/data/datasources/certificates_remote_data_source_impl.dart';
import 'package:elite_academy/features/certificate/data/repositories/certificates_repository_impl.dart';
import 'package:elite_academy/features/certificate/domain/repositories/certificates_repository.dart';
import 'package:elite_academy/features/certificate/domain/usecases/get_certificate_by_id_usecase.dart';
import 'package:elite_academy/features/certificate/domain/usecases/get_certificates_usecase.dart';
import 'package:elite_academy/features/certificate/domain/usecases/verify_certificate_usecase.dart';
import 'package:elite_academy/features/instructor/data/datasources/instructor_remote_data_source.dart';
import 'package:elite_academy/features/instructor/data/datasources/instructor_remote_data_source_impl.dart';
import 'package:elite_academy/features/instructor/data/repositories/instructor_repository_impl.dart';
import 'package:elite_academy/features/instructor/domain/repositories/instructor_repository.dart';
import 'package:elite_academy/features/instructor/domain/usecases/get_instructor_analytics_usecase.dart';
import 'package:elite_academy/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:elite_academy/features/chat/data/datasources/chat_remote_data_source_impl.dart';
import 'package:elite_academy/features/chat/data/datasources/chat_socket_data_source.dart';
import 'package:elite_academy/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:elite_academy/features/chat/domain/repositories/chat_repository.dart';
import 'package:elite_academy/features/chat/domain/usecases/ensure_chat_conversation_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/ensure_instructor_chat_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/ensure_service_chat_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/get_chat_inbox_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/get_chat_messages_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/mark_chat_read_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/send_chat_message_usecase.dart';
import 'package:elite_academy/features/chat/domain/usecases/upload_chat_attachment_usecase.dart';
import 'package:elite_academy/features/chat/services/chat_audio_player_service.dart';
import 'package:elite_academy/features/chat/services/chat_voice_recorder_service.dart';
import 'package:elite_academy/features/favorites/data/datasources/favorites_remote_data_source.dart';
import 'package:elite_academy/features/favorites/data/datasources/favorites_remote_data_source_impl.dart';
import 'package:elite_academy/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:elite_academy/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:elite_academy/features/favorites/domain/usecases/add_favorite_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/get_favorites_usecase.dart';
import 'package:elite_academy/features/favorites/domain/usecases/remove_favorite_usecase.dart';
import 'package:elite_academy/features/learning/data/datasources/learning_remote_data_source.dart';
import 'package:elite_academy/features/learning/data/datasources/learning_remote_data_source_impl.dart';
import 'package:elite_academy/features/learning/data/repositories/learning_repository_impl.dart';
import 'package:elite_academy/features/learning/domain/repositories/learning_repository.dart';
import 'package:elite_academy/features/learning/domain/usecases/create_lesson_note_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/create_lesson_question_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollment_detail_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_enrollments_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_lesson_notes_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_lesson_questions_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/get_lesson_usecase.dart';
import 'package:elite_academy/features/learning/domain/usecases/report_lesson_progress_usecase.dart';
import 'package:elite_academy/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:elite_academy/features/notifications/data/datasources/notifications_remote_data_source_impl.dart';
import 'package:elite_academy/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:elite_academy/features/notifications/data/services/push_notification_service.dart';
import 'package:elite_academy/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:elite_academy/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:elite_academy/features/notifications/domain/usecases/get_unread_notifications_count_usecase.dart';
import 'package:elite_academy/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:elite_academy/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:elite_academy/features/notifications/presentation/cubits/unread_notifications_cubit.dart';
import 'package:elite_academy/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:elite_academy/features/orders/data/datasources/orders_remote_data_source_impl.dart';
import 'package:elite_academy/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:elite_academy/features/orders/domain/repositories/orders_repository.dart';
import 'package:elite_academy/features/orders/domain/usecases/accept_order_quote_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/create_free_edit_request_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/create_order_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/get_order_by_id_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/get_orders_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/reject_order_quote_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/upload_order_payment_receipt_usecase.dart';
import 'package:elite_academy/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:elite_academy/features/profile/data/datasources/profile_remote_data_source_impl.dart';
import 'package:elite_academy/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:elite_academy/features/profile/domain/repositories/profile_repository.dart';
import 'package:elite_academy/features/profile/domain/usecases/change_password_usecase.dart';
import 'package:elite_academy/features/profile/domain/usecases/delete_account_usecase.dart';
import 'package:elite_academy/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:elite_academy/features/profile/domain/usecases/get_referral_usecase.dart';
import 'package:elite_academy/features/profile/domain/usecases/update_notification_prefs_usecase.dart';
import 'package:elite_academy/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:elite_academy/features/profile/domain/usecases/upload_avatar_usecase.dart';
import 'package:elite_academy/features/quiz/data/datasources/quiz_remote_data_source.dart';
import 'package:elite_academy/features/quiz/data/datasources/quiz_remote_data_source_impl.dart';
import 'package:elite_academy/features/quiz/data/repositories/quiz_repository_impl.dart';
import 'package:elite_academy/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:elite_academy/features/quiz/domain/usecases/get_quiz_attempt_usecase.dart';
import 'package:elite_academy/features/quiz/domain/usecases/get_quiz_usecase.dart';
import 'package:elite_academy/features/quiz/domain/usecases/submit_quiz_attempt_usecase.dart';
import 'package:elite_academy/features/services/data/datasources/services_remote_data_source.dart';
import 'package:elite_academy/features/services/data/datasources/services_remote_data_source_impl.dart';
import 'package:elite_academy/features/services/data/repositories/services_repository_impl.dart';
import 'package:elite_academy/features/services/domain/repositories/services_repository.dart';
import 'package:elite_academy/features/services/domain/usecases/get_service_by_id_usecase.dart';
import 'package:elite_academy/features/services/domain/usecases/get_services_usecase.dart';
import 'package:elite_academy/features/support/data/datasources/support_remote_data_source.dart';
import 'package:elite_academy/features/support/data/datasources/support_remote_data_source_impl.dart';
import 'package:elite_academy/features/support/data/repositories/support_repository_impl.dart';
import 'package:elite_academy/features/support/domain/repositories/support_repository.dart';
import 'package:elite_academy/features/support/domain/usecases/get_contact_settings_usecase.dart';
import 'package:elite_academy/features/support/domain/usecases/get_faqs_usecase.dart';
import 'package:elite_academy/features/support/domain/usecases/get_payment_settings_usecase.dart';
import 'package:elite_academy/features/support/domain/usecases/get_static_page_usecase.dart';

/// App-wide DI using flutter_bloc [RepositoryProvider] (no Provider/ChangeNotifier).
class AppDependencies {
  AppDependencies._({
    required this.tokenStorage,
    required this.apiClient,
    required this.assessmentProgressStore,
    required this.authRepository,
    required this.catalogRepository,
    required this.profileRepository,
    required this.supportRepository,
    required this.learningRepository,
    required this.favoritesRepository,
    required this.notificationsRepository,
    required this.chatRepository,
    required this.chatSocketDataSource,
    required this.chatAudioPlayerService,
    required this.chatVoiceRecorderService,
    required this.ordersRepository,
    required this.servicesRepository,
    required this.assignmentRepository,
    required this.quizRepository,
    required this.certificatesRepository,
    required this.loginUseCase,
    required this.registerUseCase,
    required this.forgotPasswordUseCase,
    required this.verifyOtpUseCase,
    required this.resendOtpUseCase,
    required this.resetPasswordUseCase,
    required this.logoutUseCase,
    required this.guestSessionUseCase,
    required this.getCurrentUserUseCase,
    required this.sessionCubit,
    required this.authSessionCleanup,
    required this.getCategoriesUseCase,
    required this.getBannersUseCase,
    required this.getCoursesUseCase,
    required this.getCourseByIdUseCase,
    required this.getCourseReviewsUseCase,
    required this.getProfileUseCase,
    required this.updateProfileUseCase,
    required this.uploadAvatarUseCase,
    required this.changePasswordUseCase,
    required this.deleteAccountUseCase,
    required this.updateNotificationPrefsUseCase,
    required this.getReferralUseCase,
    required this.getFaqsUseCase,
    required this.getStaticPageUseCase,
    required this.getContactSettingsUseCase,
    required this.getPaymentSettingsUseCase,
    required this.getEnrollmentsUseCase,
    required this.getEnrollmentDetailUseCase,
    required this.getLessonUseCase,
    required this.reportLessonProgressUseCase,
    required this.getLessonQuestionsUseCase,
    required this.createLessonQuestionUseCase,
    required this.getLessonNotesUseCase,
    required this.createLessonNoteUseCase,
    required this.getFavoritesUseCase,
    required this.addFavoriteUseCase,
    required this.removeFavoriteUseCase,
    required this.getNotificationsUseCase,
    required this.markNotificationReadUseCase,
    required this.markAllNotificationsReadUseCase,
    required this.getUnreadNotificationsCountUseCase,
    required this.pushNotificationService,
    required this.unreadNotificationsCubit,
    required this.ensureChatConversationUseCase,
    required this.ensureInstructorChatUseCase,
    required this.ensureServiceChatUseCase,
    required this.getChatInboxUseCase,
    required this.getChatMessagesUseCase,
    required this.sendChatMessageUseCase,
    required this.uploadChatAttachmentUseCase,
    required this.markChatReadUseCase,
    required this.getOrdersUseCase,
    required this.getOrderByIdUseCase,
    required this.createOrderUseCase,
    required this.acceptOrderQuoteUseCase,
    required this.rejectOrderQuoteUseCase,
    required this.uploadOrderPaymentReceiptUseCase,
    required this.createFreeEditRequestUseCase,
    required this.getServicesUseCase,
    required this.getServiceByIdUseCase,
    required this.getAssignmentUseCase,
    required this.submitAssignmentUseCase,
    required this.getAssignmentSubmissionUseCase,
    required this.getQuizUseCase,
    required this.submitQuizAttemptUseCase,
    required this.getQuizAttemptUseCase,
    required this.getCertificatesUseCase,
    required this.getCertificateByIdUseCase,
    required this.verifyCertificateUseCase,
    required this.getInstructorAnalyticsUseCase,
  });

  final TokenStorage tokenStorage;
  final ApiClient apiClient;
  final AssessmentProgressStore assessmentProgressStore;
  final AuthRepository authRepository;
  final CatalogRepository catalogRepository;
  final ProfileRepository profileRepository;
  final SupportRepository supportRepository;
  final LearningRepository learningRepository;
  final FavoritesRepository favoritesRepository;
  final NotificationsRepository notificationsRepository;
  final ChatRepository chatRepository;
  final ChatSocketDataSource chatSocketDataSource;
  final ChatAudioPlayerService chatAudioPlayerService;
  final ChatVoiceRecorderService chatVoiceRecorderService;
  final OrdersRepository ordersRepository;
  final ServicesRepository servicesRepository;
  final AssignmentRepository assignmentRepository;
  final QuizRepository quizRepository;
  final CertificatesRepository certificatesRepository;

  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final VerifyOtpUseCase verifyOtpUseCase;
  final ResendOtpUseCase resendOtpUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final LogoutUseCase logoutUseCase;
  final GuestSessionUseCase guestSessionUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final SessionCubit sessionCubit;
  final AuthSessionCleanup authSessionCleanup;
  final GetCategoriesUseCase getCategoriesUseCase;
  final GetBannersUseCase getBannersUseCase;
  final GetCoursesUseCase getCoursesUseCase;
  final GetCourseByIdUseCase getCourseByIdUseCase;
  final GetCourseReviewsUseCase getCourseReviewsUseCase;
  final GetProfileUseCase getProfileUseCase;
  final UpdateProfileUseCase updateProfileUseCase;
  final UploadAvatarUseCase uploadAvatarUseCase;
  final ChangePasswordUseCase changePasswordUseCase;
  final DeleteAccountUseCase deleteAccountUseCase;
  final UpdateNotificationPrefsUseCase updateNotificationPrefsUseCase;
  final GetReferralUseCase getReferralUseCase;
  final GetFaqsUseCase getFaqsUseCase;
  final GetStaticPageUseCase getStaticPageUseCase;
  final GetContactSettingsUseCase getContactSettingsUseCase;
  final GetPaymentSettingsUseCase getPaymentSettingsUseCase;
  final GetEnrollmentsUseCase getEnrollmentsUseCase;
  final GetEnrollmentDetailUseCase getEnrollmentDetailUseCase;
  final GetLessonUseCase getLessonUseCase;
  final ReportLessonProgressUseCase reportLessonProgressUseCase;
  final GetLessonQuestionsUseCase getLessonQuestionsUseCase;
  final CreateLessonQuestionUseCase createLessonQuestionUseCase;
  final GetLessonNotesUseCase getLessonNotesUseCase;
  final CreateLessonNoteUseCase createLessonNoteUseCase;
  final GetFavoritesUseCase getFavoritesUseCase;
  final AddFavoriteUseCase addFavoriteUseCase;
  final RemoveFavoriteUseCase removeFavoriteUseCase;
  final GetNotificationsUseCase getNotificationsUseCase;
  final MarkNotificationReadUseCase markNotificationReadUseCase;
  final MarkAllNotificationsReadUseCase markAllNotificationsReadUseCase;
  final GetUnreadNotificationsCountUseCase getUnreadNotificationsCountUseCase;
  final PushNotificationService pushNotificationService;
  final UnreadNotificationsCubit unreadNotificationsCubit;
  final EnsureChatConversationUseCase ensureChatConversationUseCase;
  final EnsureInstructorChatUseCase ensureInstructorChatUseCase;
  final EnsureServiceChatUseCase ensureServiceChatUseCase;
  final GetChatInboxUseCase getChatInboxUseCase;
  final GetChatMessagesUseCase getChatMessagesUseCase;
  final SendChatMessageUseCase sendChatMessageUseCase;
  final UploadChatAttachmentUseCase uploadChatAttachmentUseCase;
  final MarkChatReadUseCase markChatReadUseCase;
  final GetOrdersUseCase getOrdersUseCase;
  final GetOrderByIdUseCase getOrderByIdUseCase;
  final CreateOrderUseCase createOrderUseCase;
  final AcceptOrderQuoteUseCase acceptOrderQuoteUseCase;
  final RejectOrderQuoteUseCase rejectOrderQuoteUseCase;
  final UploadOrderPaymentReceiptUseCase uploadOrderPaymentReceiptUseCase;
  final CreateFreeEditRequestUseCase createFreeEditRequestUseCase;
  final GetServicesUseCase getServicesUseCase;
  final GetServiceByIdUseCase getServiceByIdUseCase;
  final GetAssignmentUseCase getAssignmentUseCase;
  final SubmitAssignmentUseCase submitAssignmentUseCase;
  final GetAssignmentSubmissionUseCase getAssignmentSubmissionUseCase;
  final GetQuizUseCase getQuizUseCase;
  final SubmitQuizAttemptUseCase submitQuizAttemptUseCase;
  final GetQuizAttemptUseCase getQuizAttemptUseCase;
  final GetCertificatesUseCase getCertificatesUseCase;
  final GetCertificateByIdUseCase getCertificateByIdUseCase;
  final VerifyCertificateUseCase verifyCertificateUseCase;
  final GetInstructorAnalyticsUseCase getInstructorAnalyticsUseCase;

  static Future<AppDependencies> create() async {
    final tokenStorage = TokenStorage();
    await tokenStorage.load();
    final apiClient = ApiClient(tokenStorage: tokenStorage);
    final assessmentProgressStore =
        AssessmentProgressStore(tokenStorage: tokenStorage);

    final AuthRemoteDataSource authRemote = AuthRemoteDataSourceImpl(apiClient);
    final authRepository = AuthRepositoryImpl(
      remote: authRemote,
      tokenStorage: tokenStorage,
    );
    final getCurrentUserUseCase = GetCurrentUserUseCase(authRepository);

    final CatalogRemoteDataSource catalogRemote =
        CatalogRemoteDataSourceImpl(apiClient);
    final catalogRepository = CatalogRepositoryImpl(remote: catalogRemote);

    final ProfileRemoteDataSource profileRemote =
        ProfileRemoteDataSourceImpl(apiClient);
    final profileRepository = ProfileRepositoryImpl(remote: profileRemote);

    final SupportRemoteDataSource supportRemote =
        SupportRemoteDataSourceImpl(apiClient);
    final supportRepository = SupportRepositoryImpl(remote: supportRemote);

    final LearningRemoteDataSource learningRemote =
        LearningRemoteDataSourceImpl(apiClient);
    final learningRepository = LearningRepositoryImpl(remote: learningRemote);

    final FavoritesRemoteDataSource favoritesRemote =
        FavoritesRemoteDataSourceImpl(apiClient);
    final favoritesRepository =
        FavoritesRepositoryImpl(remote: favoritesRemote);

    final ChatRemoteDataSource chatRemote = ChatRemoteDataSourceImpl(apiClient);
    final chatSocketDataSource = ChatSocketDataSource(tokenStorage);
    final chatRepository = ChatRepositoryImpl(
      remote: chatRemote,
      socket: chatSocketDataSource,
    );
    final chatAudioPlayerService = ChatAudioPlayerService();
    final chatVoiceRecorderService = ChatVoiceRecorderService();

    final NotificationsRemoteDataSource notificationsRemote =
        NotificationsRemoteDataSourceImpl(apiClient, tokenStorage);
    final notificationsRepository = NotificationsRepositoryImpl(
      remote: notificationsRemote,
      socket: chatSocketDataSource,
    );
    final pushNotificationService = PushNotificationService(
      authRepository: authRepository,
      tokenStorage: tokenStorage,
    );
    final getUnreadNotificationsCountUseCase =
        GetUnreadNotificationsCountUseCase(notificationsRepository);

    final OrdersRemoteDataSource ordersRemote =
        OrdersRemoteDataSourceImpl(apiClient);
    final ordersRepository = OrdersRepositoryImpl(remote: ordersRemote);

    final ServicesRemoteDataSource servicesRemote =
        ServicesRemoteDataSourceImpl(apiClient);
    final servicesRepository = ServicesRepositoryImpl(remote: servicesRemote);

    final AssignmentRemoteDataSource assignmentRemote =
        AssignmentRemoteDataSourceImpl(apiClient);
    final assignmentRepository = AssignmentRepositoryImpl(
      remote: assignmentRemote,
      progressStore: assessmentProgressStore,
    );

    final QuizRemoteDataSource quizRemote = QuizRemoteDataSourceImpl(apiClient);
    final quizRepository = QuizRepositoryImpl(
      remote: quizRemote,
      progressStore: assessmentProgressStore,
    );

    final CertificatesRemoteDataSource certificatesRemote =
        CertificatesRemoteDataSourceImpl(apiClient);
    final certificatesRepository =
        CertificatesRepositoryImpl(remote: certificatesRemote);

    final InstructorRemoteDataSource instructorRemote =
        InstructorRemoteDataSourceImpl(apiClient);
    final InstructorRepository instructorRepository =
        InstructorRepositoryImpl(remote: instructorRemote);

    final logoutUseCase = LogoutUseCase(authRepository);
    final sessionCubit = SessionCubit(
      getCurrentUserUseCase: getCurrentUserUseCase,
      tokenStorage: tokenStorage,
    );
    final unreadNotificationsCubit = UnreadNotificationsCubit(
      getUnreadCountUseCase: getUnreadNotificationsCountUseCase,
      sessionCubit: sessionCubit,
      notificationsRepository: notificationsRepository,
      chatRepository: chatRepository,
      pushNotificationService: pushNotificationService,
    );
    final authSessionCleanup = AuthSessionCleanup(
      tokenStorage: tokenStorage,
      sessionCubit: sessionCubit,
      chatRepository: chatRepository,
      pushNotificationService: pushNotificationService,
      logoutUseCase: logoutUseCase,
    );
    apiClient.setUnauthorizedHandler(authSessionCleanup.handleUnauthorized);

    return AppDependencies._(
      tokenStorage: tokenStorage,
      apiClient: apiClient,
      assessmentProgressStore: assessmentProgressStore,
      authRepository: authRepository,
      catalogRepository: catalogRepository,
      profileRepository: profileRepository,
      supportRepository: supportRepository,
      learningRepository: learningRepository,
      favoritesRepository: favoritesRepository,
      notificationsRepository: notificationsRepository,
      chatRepository: chatRepository,
      chatSocketDataSource: chatSocketDataSource,
      chatAudioPlayerService: chatAudioPlayerService,
      chatVoiceRecorderService: chatVoiceRecorderService,
      ordersRepository: ordersRepository,
      servicesRepository: servicesRepository,
      assignmentRepository: assignmentRepository,
      quizRepository: quizRepository,
      certificatesRepository: certificatesRepository,
      loginUseCase: LoginUseCase(authRepository),
      registerUseCase: RegisterUseCase(authRepository),
      forgotPasswordUseCase: ForgotPasswordUseCase(authRepository),
      verifyOtpUseCase: VerifyOtpUseCase(authRepository),
      resendOtpUseCase: ResendOtpUseCase(authRepository),
      resetPasswordUseCase: ResetPasswordUseCase(authRepository),
      logoutUseCase: logoutUseCase,
      guestSessionUseCase: GuestSessionUseCase(authRepository),
      getCurrentUserUseCase: getCurrentUserUseCase,
      sessionCubit: sessionCubit,
      authSessionCleanup: authSessionCleanup,
      getCategoriesUseCase: GetCategoriesUseCase(catalogRepository),
      getBannersUseCase: GetBannersUseCase(catalogRepository),
      getCoursesUseCase: GetCoursesUseCase(catalogRepository),
      getCourseByIdUseCase: GetCourseByIdUseCase(catalogRepository),
      getCourseReviewsUseCase: GetCourseReviewsUseCase(catalogRepository),
      getProfileUseCase: GetProfileUseCase(profileRepository),
      updateProfileUseCase: UpdateProfileUseCase(profileRepository),
      uploadAvatarUseCase: UploadAvatarUseCase(profileRepository),
      changePasswordUseCase: ChangePasswordUseCase(profileRepository),
      deleteAccountUseCase: DeleteAccountUseCase(profileRepository),
      updateNotificationPrefsUseCase:
          UpdateNotificationPrefsUseCase(profileRepository),
      getReferralUseCase: GetReferralUseCase(profileRepository),
      getFaqsUseCase: GetFaqsUseCase(supportRepository),
      getStaticPageUseCase: GetStaticPageUseCase(supportRepository),
      getContactSettingsUseCase: GetContactSettingsUseCase(supportRepository),
      getPaymentSettingsUseCase: GetPaymentSettingsUseCase(supportRepository),
      getEnrollmentsUseCase: GetEnrollmentsUseCase(learningRepository),
      getEnrollmentDetailUseCase:
          GetEnrollmentDetailUseCase(learningRepository),
      getLessonUseCase: GetLessonUseCase(learningRepository),
      reportLessonProgressUseCase:
          ReportLessonProgressUseCase(learningRepository),
      getLessonQuestionsUseCase:
          GetLessonQuestionsUseCase(learningRepository),
      createLessonQuestionUseCase:
          CreateLessonQuestionUseCase(learningRepository),
      getLessonNotesUseCase: GetLessonNotesUseCase(learningRepository),
      createLessonNoteUseCase: CreateLessonNoteUseCase(learningRepository),
      getFavoritesUseCase: GetFavoritesUseCase(favoritesRepository),
      addFavoriteUseCase: AddFavoriteUseCase(favoritesRepository),
      removeFavoriteUseCase: RemoveFavoriteUseCase(favoritesRepository),
      getNotificationsUseCase:
          GetNotificationsUseCase(notificationsRepository),
      markNotificationReadUseCase:
          MarkNotificationReadUseCase(notificationsRepository),
      markAllNotificationsReadUseCase:
          MarkAllNotificationsReadUseCase(notificationsRepository),
      getUnreadNotificationsCountUseCase: getUnreadNotificationsCountUseCase,
      pushNotificationService: pushNotificationService,
      unreadNotificationsCubit: unreadNotificationsCubit,
      ensureChatConversationUseCase:
          EnsureChatConversationUseCase(chatRepository),
      ensureInstructorChatUseCase: EnsureInstructorChatUseCase(chatRepository),
      ensureServiceChatUseCase: EnsureServiceChatUseCase(chatRepository),
      getChatInboxUseCase: GetChatInboxUseCase(chatRepository),
      getChatMessagesUseCase: GetChatMessagesUseCase(chatRepository),
      sendChatMessageUseCase: SendChatMessageUseCase(chatRepository),
      uploadChatAttachmentUseCase:
          UploadChatAttachmentUseCase(chatRepository),
      markChatReadUseCase: MarkChatReadUseCase(chatRepository),
      getOrdersUseCase: GetOrdersUseCase(ordersRepository),
      getOrderByIdUseCase: GetOrderByIdUseCase(ordersRepository),
      createOrderUseCase: CreateOrderUseCase(ordersRepository),
      acceptOrderQuoteUseCase: AcceptOrderQuoteUseCase(ordersRepository),
      rejectOrderQuoteUseCase: RejectOrderQuoteUseCase(ordersRepository),
      uploadOrderPaymentReceiptUseCase:
          UploadOrderPaymentReceiptUseCase(ordersRepository),
      createFreeEditRequestUseCase:
          CreateFreeEditRequestUseCase(ordersRepository),
      getServicesUseCase: GetServicesUseCase(servicesRepository),
      getServiceByIdUseCase: GetServiceByIdUseCase(servicesRepository),
      getAssignmentUseCase: GetAssignmentUseCase(assignmentRepository),
      submitAssignmentUseCase: SubmitAssignmentUseCase(assignmentRepository),
      getAssignmentSubmissionUseCase:
          GetAssignmentSubmissionUseCase(assignmentRepository),
      getQuizUseCase: GetQuizUseCase(quizRepository),
      submitQuizAttemptUseCase: SubmitQuizAttemptUseCase(quizRepository),
      getQuizAttemptUseCase: GetQuizAttemptUseCase(quizRepository),
      getCertificatesUseCase: GetCertificatesUseCase(certificatesRepository),
      getCertificateByIdUseCase:
          GetCertificateByIdUseCase(certificatesRepository),
      verifyCertificateUseCase:
          VerifyCertificateUseCase(certificatesRepository),
      getInstructorAnalyticsUseCase:
          GetInstructorAnalyticsUseCase(instructorRepository),
    );
  }

  List<RepositoryProvider<dynamic>> repositoryProviders() {
    return [
      RepositoryProvider<TokenStorage>.value(value: tokenStorage),
      RepositoryProvider<AssessmentProgressStore>.value(
        value: assessmentProgressStore,
      ),
      RepositoryProvider<ApiClient>.value(value: apiClient),
      RepositoryProvider<AuthRepository>.value(value: authRepository),
      RepositoryProvider<CatalogRepository>.value(value: catalogRepository),
      RepositoryProvider<ProfileRepository>.value(value: profileRepository),
      RepositoryProvider<SupportRepository>.value(value: supportRepository),
      RepositoryProvider<LearningRepository>.value(value: learningRepository),
      RepositoryProvider<FavoritesRepository>.value(value: favoritesRepository),
      RepositoryProvider<NotificationsRepository>.value(
        value: notificationsRepository,
      ),
      RepositoryProvider<PushNotificationService>.value(
        value: pushNotificationService,
      ),
      RepositoryProvider<ChatRepository>.value(value: chatRepository),
      RepositoryProvider<ChatSocketDataSource>.value(
        value: chatSocketDataSource,
      ),
      RepositoryProvider<ChatAudioPlayerService>.value(
        value: chatAudioPlayerService,
      ),
      RepositoryProvider<ChatVoiceRecorderService>.value(
        value: chatVoiceRecorderService,
      ),
      RepositoryProvider<OrdersRepository>.value(value: ordersRepository),
      RepositoryProvider<ServicesRepository>.value(value: servicesRepository),
      RepositoryProvider<AssignmentRepository>.value(
        value: assignmentRepository,
      ),
      RepositoryProvider<QuizRepository>.value(value: quizRepository),
      RepositoryProvider<CertificatesRepository>.value(
        value: certificatesRepository,
      ),
      RepositoryProvider<LoginUseCase>.value(value: loginUseCase),
      RepositoryProvider<RegisterUseCase>.value(value: registerUseCase),
      RepositoryProvider<ForgotPasswordUseCase>.value(
        value: forgotPasswordUseCase,
      ),
      RepositoryProvider<VerifyOtpUseCase>.value(value: verifyOtpUseCase),
      RepositoryProvider<ResendOtpUseCase>.value(value: resendOtpUseCase),
      RepositoryProvider<ResetPasswordUseCase>.value(
        value: resetPasswordUseCase,
      ),
      RepositoryProvider<LogoutUseCase>.value(value: logoutUseCase),
      RepositoryProvider<AuthSessionCleanup>.value(value: authSessionCleanup),
      RepositoryProvider<GuestSessionUseCase>.value(value: guestSessionUseCase),
      RepositoryProvider<GetCurrentUserUseCase>.value(
        value: getCurrentUserUseCase,
      ),
      RepositoryProvider<GetCategoriesUseCase>.value(
        value: getCategoriesUseCase,
      ),
      RepositoryProvider<GetBannersUseCase>.value(value: getBannersUseCase),
      RepositoryProvider<GetCoursesUseCase>.value(value: getCoursesUseCase),
      RepositoryProvider<GetCourseByIdUseCase>.value(
        value: getCourseByIdUseCase,
      ),
      RepositoryProvider<GetCourseReviewsUseCase>.value(
        value: getCourseReviewsUseCase,
      ),
      RepositoryProvider<GetProfileUseCase>.value(value: getProfileUseCase),
      RepositoryProvider<UpdateProfileUseCase>.value(
        value: updateProfileUseCase,
      ),
      RepositoryProvider<UploadAvatarUseCase>.value(
        value: uploadAvatarUseCase,
      ),
      RepositoryProvider<ChangePasswordUseCase>.value(
        value: changePasswordUseCase,
      ),
      RepositoryProvider<DeleteAccountUseCase>.value(
        value: deleteAccountUseCase,
      ),
      RepositoryProvider<UpdateNotificationPrefsUseCase>.value(
        value: updateNotificationPrefsUseCase,
      ),
      RepositoryProvider<GetReferralUseCase>.value(value: getReferralUseCase),
      RepositoryProvider<GetFaqsUseCase>.value(value: getFaqsUseCase),
      RepositoryProvider<GetStaticPageUseCase>.value(
        value: getStaticPageUseCase,
      ),
      RepositoryProvider<GetContactSettingsUseCase>.value(
        value: getContactSettingsUseCase,
      ),
      RepositoryProvider<GetPaymentSettingsUseCase>.value(
        value: getPaymentSettingsUseCase,
      ),
      RepositoryProvider<GetEnrollmentsUseCase>.value(
        value: getEnrollmentsUseCase,
      ),
      RepositoryProvider<GetEnrollmentDetailUseCase>.value(
        value: getEnrollmentDetailUseCase,
      ),
      RepositoryProvider<GetLessonUseCase>.value(value: getLessonUseCase),
      RepositoryProvider<ReportLessonProgressUseCase>.value(
        value: reportLessonProgressUseCase,
      ),
      RepositoryProvider<GetLessonQuestionsUseCase>.value(
        value: getLessonQuestionsUseCase,
      ),
      RepositoryProvider<CreateLessonQuestionUseCase>.value(
        value: createLessonQuestionUseCase,
      ),
      RepositoryProvider<GetLessonNotesUseCase>.value(
        value: getLessonNotesUseCase,
      ),
      RepositoryProvider<CreateLessonNoteUseCase>.value(
        value: createLessonNoteUseCase,
      ),
      RepositoryProvider<GetFavoritesUseCase>.value(value: getFavoritesUseCase),
      RepositoryProvider<AddFavoriteUseCase>.value(value: addFavoriteUseCase),
      RepositoryProvider<RemoveFavoriteUseCase>.value(
        value: removeFavoriteUseCase,
      ),
      RepositoryProvider<GetNotificationsUseCase>.value(
        value: getNotificationsUseCase,
      ),
      RepositoryProvider<MarkNotificationReadUseCase>.value(
        value: markNotificationReadUseCase,
      ),
      RepositoryProvider<MarkAllNotificationsReadUseCase>.value(
        value: markAllNotificationsReadUseCase,
      ),
      RepositoryProvider<GetUnreadNotificationsCountUseCase>.value(
        value: getUnreadNotificationsCountUseCase,
      ),
      RepositoryProvider<EnsureChatConversationUseCase>.value(
        value: ensureChatConversationUseCase,
      ),
      RepositoryProvider<EnsureInstructorChatUseCase>.value(
        value: ensureInstructorChatUseCase,
      ),
      RepositoryProvider<EnsureServiceChatUseCase>.value(
        value: ensureServiceChatUseCase,
      ),
      RepositoryProvider<GetChatInboxUseCase>.value(
        value: getChatInboxUseCase,
      ),
      RepositoryProvider<GetChatMessagesUseCase>.value(
        value: getChatMessagesUseCase,
      ),
      RepositoryProvider<SendChatMessageUseCase>.value(
        value: sendChatMessageUseCase,
      ),
      RepositoryProvider<UploadChatAttachmentUseCase>.value(
        value: uploadChatAttachmentUseCase,
      ),
      RepositoryProvider<MarkChatReadUseCase>.value(
        value: markChatReadUseCase,
      ),
      RepositoryProvider<GetOrdersUseCase>.value(value: getOrdersUseCase),
      RepositoryProvider<GetOrderByIdUseCase>.value(value: getOrderByIdUseCase),
      RepositoryProvider<CreateOrderUseCase>.value(value: createOrderUseCase),
      RepositoryProvider<AcceptOrderQuoteUseCase>.value(
        value: acceptOrderQuoteUseCase,
      ),
      RepositoryProvider<RejectOrderQuoteUseCase>.value(
        value: rejectOrderQuoteUseCase,
      ),
      RepositoryProvider<UploadOrderPaymentReceiptUseCase>.value(
        value: uploadOrderPaymentReceiptUseCase,
      ),
      RepositoryProvider<CreateFreeEditRequestUseCase>.value(
        value: createFreeEditRequestUseCase,
      ),
      RepositoryProvider<GetServicesUseCase>.value(value: getServicesUseCase),
      RepositoryProvider<GetServiceByIdUseCase>.value(
        value: getServiceByIdUseCase,
      ),
      RepositoryProvider<GetAssignmentUseCase>.value(
        value: getAssignmentUseCase,
      ),
      RepositoryProvider<SubmitAssignmentUseCase>.value(
        value: submitAssignmentUseCase,
      ),
      RepositoryProvider<GetAssignmentSubmissionUseCase>.value(
        value: getAssignmentSubmissionUseCase,
      ),
      RepositoryProvider<GetQuizUseCase>.value(value: getQuizUseCase),
      RepositoryProvider<SubmitQuizAttemptUseCase>.value(
        value: submitQuizAttemptUseCase,
      ),
      RepositoryProvider<GetQuizAttemptUseCase>.value(
        value: getQuizAttemptUseCase,
      ),
      RepositoryProvider<GetCertificatesUseCase>.value(
        value: getCertificatesUseCase,
      ),
      RepositoryProvider<GetCertificateByIdUseCase>.value(
        value: getCertificateByIdUseCase,
      ),
      RepositoryProvider<VerifyCertificateUseCase>.value(
        value: verifyCertificateUseCase,
      ),
      RepositoryProvider<GetInstructorAnalyticsUseCase>.value(
        value: getInstructorAnalyticsUseCase,
      ),
    ];
  }
}
