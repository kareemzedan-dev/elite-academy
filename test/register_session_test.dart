import 'package:elite_academy/core/auth/session_access.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';
import 'package:elite_academy/features/authentication/domain/usecases/get_current_user_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/login_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/resend_otp_usecase.dart';
import 'package:elite_academy/features/authentication/domain/usecases/verify_otp_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/login_state.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/otp_args.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/otp_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repo extends Fake implements AuthRepository {
  @override
  Future<Result<UserEntity>> getCurrentUser() async {
    return const Success(
      UserEntity(
        id: 'u1',
        fullName: 'New Student',
        email: 'new@test.com',
        role: 'student',
      ),
    );
  }
}

class _VerifyOtp extends VerifyOtpUseCase {
  _VerifyOtp() : super(_Repo());

  OtpVerificationResultEntity result = const OtpVerificationResultEntity();
  int calls = 0;

  @override
  Future<Result<OtpVerificationResultEntity>> call({
    required String email,
    required String code,
    required String purpose,
  }) async {
    calls++;
    lastPurpose = purpose;
    return Success(result);
  }

  String? lastPurpose;
}

class _ResendOtp extends ResendOtpUseCase {
  _ResendOtp() : super(_Repo());
}

class _Login extends LoginUseCase {
  _Login(this.storage) : super(_Repo());

  final TokenStorage storage;
  int calls = 0;

  @override
  Future<Result<AuthSessionEntity>> call({
    required String email,
    required String password,
  }) async {
    calls++;
    await storage.saveToken('signup-login-jwt');
    return const Success(
      AuthSessionEntity(
        token: 'signup-login-jwt',
        user: UserEntity(
          id: 'u1',
          fullName: 'New Student',
          email: 'new@test.com',
          role: 'student',
        ),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TokenStorage storage;
  late _VerifyOtp verifyOtp;
  late _Login login;
  late OtpCubit cubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = TokenStorage();
    verifyOtp = _VerifyOtp();
    login = _Login(storage);
    cubit = OtpCubit(
      email: 'new@test.com',
      flow: OtpFlow.register,
      verifyOtpUseCase: verifyOtp,
      resendOtpUseCase: _ResendOtp(),
      loginUseCase: login,
      tokenStorage: storage,
      password: 'Password1',
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  Future<void> replaceCubit({
    OtpFlow flow = OtpFlow.register,
    String? password = 'Password1',
  }) async {
    await cubit.close();
    cubit = OtpCubit(
      email: 'new@test.com',
      flow: flow,
      verifyOtpUseCase: verifyOtp,
      resendOtpUseCase: _ResendOtp(),
      loginUseCase: login,
      tokenStorage: storage,
      password: password,
    );
  }

  test('register OTP without JWT uses the existing Login use case', () async {
    cubit.onCodeChanged('123456');

    final ok = await cubit.submit();

    expect(ok, isTrue);
    expect(verifyOtp.calls, 1);
    expect(verifyOtp.lastPurpose, 'register');
    expect(login.calls, 1);
    expect(storage.token, 'signup-login-jwt');
    expect(storage.isGuest, isFalse);
    expect(cubit.state.status, AuthStatus.success);
    expect(cubit.state.user?.email, 'new@test.com');
  });

  test(
    'register OTP that already persisted a JWT does not login again',
    () async {
      await storage.saveToken('otp-jwt');
      verifyOtp.result = const OtpVerificationResultEntity(
        token: 'otp-jwt',
        user: UserEntity(
          id: 'u1',
          fullName: 'New Student',
          email: 'new@test.com',
          role: 'student',
        ),
      );
      cubit.onCodeChanged('123456');

      final ok = await cubit.submit();

      expect(ok, isTrue);
      expect(login.calls, 0);
      expect(storage.token, 'otp-jwt');
    },
  );

  test('reset-password OTP never calls login', () async {
    verifyOtp.result = const OtpVerificationResultEntity(resetToken: 'reset');
    await replaceCubit(flow: OtpFlow.resetPassword, password: null);
    cubit.onCodeChanged('123456');

    final ok = await cubit.submit();

    expect(ok, isTrue);
    expect(login.calls, 0);
    expect(verifyOtp.lastPurpose, 'reset');
    expect(cubit.state.resetToken, 'reset');
  });

  test('reset-password OTP without resetToken does not continue', () async {
    verifyOtp.result = const OtpVerificationResultEntity();
    await replaceCubit(flow: OtpFlow.resetPassword, password: null);
    cubit.onCodeChanged('123456');

    final ok = await cubit.submit();

    expect(ok, isFalse);
    expect(cubit.state.status, AuthStatus.error);
    expect(cubit.state.resetToken, isNull);
  });

  test('Sign Up then session is authenticated like Login', () async {
    cubit.onCodeChanged('123456');
    await cubit.submit();

    final session = SessionCubit(
      getCurrentUserUseCase: GetCurrentUserUseCase(_Repo()),
      tokenStorage: storage,
    );
    await session.applyAuthenticatedSession(
      AuthSessionEntity(token: storage.token ?? '', user: cubit.state.user),
    );

    expect(session.state.status, SessionStatus.authenticated);
    expect(session.state.canUseStudentApis, isTrue);
    expect(session.state.isGuest, isFalse);
    await session.close();
  });
}
