import 'package:flutter/material.dart';
import 'package:elite_academy/features/assignment/presentation/views/assignment_view.dart';
import 'package:elite_academy/features/authentication/presentation/views/forgot_password_view.dart';
import 'package:elite_academy/features/authentication/presentation/views/login_view.dart';
import 'package:elite_academy/features/authentication/presentation/views/new_password_view.dart';
import 'package:elite_academy/features/authentication/presentation/views/otp_verification_view.dart';
import 'package:elite_academy/features/authentication/presentation/views/register_view.dart';
import 'package:elite_academy/features/authentication/presentation/view_models/otp_view_model.dart';
import 'package:elite_academy/features/catalog/presentation/views/categories_view.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificate_view.dart';
import 'package:elite_academy/features/chat/presentation/views/chat_view.dart';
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
  static const String chat = ChatView.routeName;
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
        return MaterialPageRoute(builder: (_) => const NewPasswordView());
      case home:
        return MaterialPageRoute(builder: (_) => const MainShellView());
      case chat:
        return MaterialPageRoute(builder: (_) => const ChatView());
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsView());
      case search:
        return MaterialPageRoute(builder: (_) => const SearchView());
      case categories:
        return MaterialPageRoute(builder: (_) => const CategoriesView());
      case courseDetails:
        return MaterialPageRoute(builder: (_) => const CourseDetailsView());
      case courseHome:
        return MaterialPageRoute(builder: (_) => const CourseHomeView());
      case lessonPlayer:
        return MaterialPageRoute(builder: (_) => const LessonPlayerView());
      case pdfViewer:
        return MaterialPageRoute(builder: (_) => const PdfViewerView());
      case orderSummary:
        return MaterialPageRoute(builder: (_) => const OrderSummaryView());
      case uploadReceipt:
        return MaterialPageRoute(builder: (_) => const UploadReceiptView());
      case quizIntro:
        return MaterialPageRoute(builder: (_) => const QuizIntroView());
      case courseCompletion:
        return MaterialPageRoute(builder: (_) => const CourseCompletionView());
      case certificate:
        return MaterialPageRoute(builder: (_) => const CertificateView());
      case assignment:
        return MaterialPageRoute(builder: (_) => const AssignmentView());
      case editProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileView());
      case changePassword:
        return MaterialPageRoute(builder: (_) => const ChangePasswordView());
      case favorites:
        return MaterialPageRoute(builder: (_) => const FavoritesView());
      case certificates:
        return MaterialPageRoute(builder: (_) => const CertificatesView());
      case referral:
        return MaterialPageRoute(builder: (_) => const ReferralView());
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
