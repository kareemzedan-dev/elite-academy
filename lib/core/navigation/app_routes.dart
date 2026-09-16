import 'package:flutter/material.dart';
import 'package:elite_academy/core/auth/auth_gate.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/features/assignment/presentation/views/assignment_view.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/authentication/presentation/views/forgot_password_view.dart';
import 'package:elite_academy/features/authentication/presentation/views/login_view.dart';
import 'package:elite_academy/features/authentication/presentation/views/new_password_view.dart';
import 'package:elite_academy/features/authentication/presentation/views/otp_verification_view.dart';
import 'package:elite_academy/features/authentication/presentation/views/register_view.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/auth_form_states.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/otp_args.dart';
import 'package:elite_academy/features/catalog/presentation/views/categories_view.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificate_view.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/presentation/views/chat_inbox_view.dart';
import 'package:elite_academy/features/chat/presentation/views/chat_view.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/views/order_summary_view.dart';
import 'package:elite_academy/features/checkout/presentation/views/upload_receipt_view.dart';
import 'package:elite_academy/features/course_details/presentation/views/course_details_view.dart';
import 'package:elite_academy/features/course_details/presentation/views/pdf_viewer_view.dart';
import 'package:elite_academy/features/course_home/presentation/views/course_home_view.dart';
import 'package:elite_academy/features/home/presentation/views/main_shell_view.dart';
import 'package:elite_academy/features/lesson_player/presentation/views/lesson_player_view.dart';
import 'package:elite_academy/features/notifications/presentation/views/notifications_view.dart';
import 'package:elite_academy/features/quiz/presentation/views/course_completion_view.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_intro_view.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_question_view.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_result_view.dart';
import 'package:elite_academy/features/quiz/presentation/views/quiz_review_view.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificates_view.dart';
import 'package:elite_academy/features/favorites/presentation/views/favorites_view.dart';
import 'package:elite_academy/features/profile/presentation/views/change_password_view.dart';
import 'package:elite_academy/features/profile/presentation/views/edit_profile_view.dart';
import 'package:elite_academy/features/profile/presentation/views/referral_view.dart';
import 'package:elite_academy/features/search/presentation/views/search_view.dart';
import 'package:elite_academy/features/support/presentation/views/contact_us_view.dart';
import 'package:elite_academy/features/support/presentation/views/faqs_view.dart';
import 'package:elite_academy/features/support/presentation/views/privacy_view.dart';
import 'package:elite_academy/features/support/presentation/views/terms_view.dart';

class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  static const String newPassword = '/new-password';
  static const String home = '/home';
  static const String chat = ChatInboxView.routeName;
  static const String chatThread = ChatView.routeName;
  static const String notifications = NotificationsView.routeName;
  static const String search = SearchView.routeName;
  static const String categories = CategoriesView.routeName;
  static const String courseDetails = CourseDetailsView.routeName;
  static const String courseHome = CourseHomeView.routeName;
  static const String lessonPlayer = LessonPlayerView.routeName;
  static const String pdfViewer = PdfViewerView.routeName;
  static const String orderSummary = OrderSummaryView.routeName;
  static const String uploadReceipt = UploadReceiptView.routeName;
  static const String quizIntro = QuizIntroView.routeName;
  static const String quizQuestion = QuizQuestionView.routeName;
  static const String quizResult = QuizResultView.routeName;
  static const String quizReview = QuizReviewView.routeName;
  static const String courseCompletion = CourseCompletionView.routeName;
  static const String certificate = CertificateView.routeName;
  static const String assignment = AssignmentView.routeName;
  static const String editProfile = EditProfileView.routeName;
  static const String changePassword = ChangePasswordView.routeName;
  static const String favorites = FavoritesView.routeName;
  static const String certificates = CertificatesView.routeName;
  static const String referral = ReferralView.routeName;
  static const String faqs = FaqsView.routeName;
  static const String terms = TermsView.routeName;
  static const String privacy = PrivacyView.routeName;
  static const String contactUs = ContactUsView.routeName;

  static Future<void> openHome(
    BuildContext context, {
    int tab = 0,
  }) {
    return Navigator.of(context).pushNamedAndRemoveUntil(
      home,
      (_) => false,
      arguments: tab,
    );
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginView());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterView());
      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordView());
      case otpVerification:
        final args = settings.arguments as OtpVerificationArgs?;
        return MaterialPageRoute(
          builder: (_) => OtpVerificationView(
            args: args ??
                const OtpVerificationArgs(
                  email: '',
                  flow: OtpFlow.resetPassword,
                ),
          ),
        );
      case newPassword:
        final args = settings.arguments as NewPasswordArgs?;
        return MaterialPageRoute(
          builder: (_) => NewPasswordView(
            resetToken: args?.resetToken ?? '',
          ),
        );
      case home:
        final tab = switch (settings.arguments) {
          int value => value,
          Map args => int.tryParse('${args['tab']}') ?? 0,
          _ => 0,
        };
        return MaterialPageRoute(
          builder: (_) => MainShellView(initialTab: tab),
        );
      case chat:
        return authGuardedRoute(
          reason: AuthPromptReason.chat,
          builder: (_) => const ChatInboxView(),
        );
      case chatThread:
        final target = settings.arguments is ChatThreadTarget
            ? settings.arguments as ChatThreadTarget
            : const ChatThreadTarget.support();
        return authGuardedRoute(
          reason: AuthPromptReason.chat,
          builder: (_) => ChatView(target: target),
        );
      case notifications:
        return authGuardedRoute(
          reason: AuthPromptReason.notifications,
          builder: (_) => const NotificationsView(),
        );
      case search:
        return MaterialPageRoute(builder: (_) => const SearchView());
      case categories:
        return MaterialPageRoute(builder: (_) => const CategoriesView());
      case courseDetails:
        return MaterialPageRoute(builder: (_) => const CourseDetailsView());
      case courseHome:
        final args = settings.arguments;
        String? enrollmentId;
        String? courseId;
        String? orderId;
        if (args is Map) {
          enrollmentId = args['enrollmentId']?.toString();
          courseId = args['courseId']?.toString();
          orderId = args['orderId']?.toString();
        }
        return authGuardedRoute(
          reason: AuthPromptReason.learning,
          builder: (_) => CourseHomeView(
            enrollmentId: enrollmentId,
            courseId: courseId,
            orderId: orderId,
          ),
        );
      case lessonPlayer:
        return authGuardedRoute(
          reason: AuthPromptReason.lesson,
          builder: (_) => const LessonPlayerView(),
        );
      case pdfViewer:
        return MaterialPageRoute(builder: (_) => const PdfViewerView());
      case orderSummary:
        return authGuardedRoute(
          reason: AuthPromptReason.checkout,
          builder: (_) => OrderSummaryView(
            data: OrderSummaryData(
              titleKey: '',
              imageAsset: '',
              price: '0',
              rating: 0,
              maxRating: 5,
              lecturesCount: 0,
              hoursCount: 0,
              payment: OrderSummaryData.pendingPayment,
            ),
          ),
        );
      case uploadReceipt:
        return authGuardedRoute(
          reason: AuthPromptReason.checkout,
          builder: (_) => UploadReceiptView(
            draft: OrderSummaryData(
              titleKey: '',
              imageAsset: '',
              price: '0',
              rating: 0,
              maxRating: 5,
              lecturesCount: 0,
              hoursCount: 0,
              payment: OrderSummaryData.pendingPayment,
            ),
          ),
        );
      case quizIntro:
        return authGuardedRoute(
          reason: AuthPromptReason.quiz,
          builder: (_) => const QuizIntroView(quizId: ''),
        );
      case courseCompletion:
        return authGuardedRoute(
          reason: AuthPromptReason.learning,
          builder: (_) => const CourseCompletionView(),
        );
      case certificate:
        return authGuardedRoute(
          reason: AuthPromptReason.certificates,
          builder: (_) => const CertificateView(),
        );
      case assignment:
        return authGuardedRoute(
          reason: AuthPromptReason.assignment,
          builder: (_) => const AssignmentView(),
        );
      case editProfile:
        return authGuardedRoute(
          reason: AuthPromptReason.profile,
          builder: (_) => const EditProfileView(
            user: UserEntity(
              id: '',
              fullName: '',
              email: '',
              role: '',
            ),
          ),
        );
      case changePassword:
        return authGuardedRoute(
          reason: AuthPromptReason.profile,
          builder: (_) => const ChangePasswordView(),
        );
      case favorites:
        return authGuardedRoute(
          reason: AuthPromptReason.favorites,
          builder: (_) => const FavoritesView(),
        );
      case certificates:
        return authGuardedRoute(
          reason: AuthPromptReason.certificates,
          builder: (_) => const CertificatesView(),
        );
      case referral:
        return authGuardedRoute(
          reason: AuthPromptReason.referral,
          builder: (_) => const ReferralView(),
        );
      case faqs:
        return MaterialPageRoute(builder: (_) => const FaqsView());
      case terms:
        return MaterialPageRoute(builder: (_) => const TermsView());
      case privacy:
        return MaterialPageRoute(builder: (_) => const PrivacyView());
      case contactUs:
        return MaterialPageRoute(builder: (_) => const ContactUsView());
      default:
        return null;
    }
  }
}
