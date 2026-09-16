import 'package:elite_academy/core/auth/session_access.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/error/result.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/features/authentication/domain/entities/auth_session_entity.dart';
import 'package:elite_academy/features/authentication/domain/entities/user_entity.dart';
import 'package:elite_academy/features/authentication/domain/repositories/auth_repository.dart';
import 'package:elite_academy/features/authentication/domain/usecases/get_current_user_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AuthRepo extends Fake implements AuthRepository {
  Result<UserEntity> meResult = const Err(NetworkFailure());
  int meCalls = 0;

  @override
  Future<Result<UserEntity>> getCurrentUser() async {
    meCalls++;
    return meResult;
  }
}

const _alice = UserEntity(
  id: 'user-1',
  fullName: 'Alice Student',
  email: 'alice@test.com',
  role: 'student',
);

const _bob = UserEntity(
  id: 'user-2',
  fullName: 'Bob Student',
  email: 'bob@test.com',
  role: 'student',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TokenStorage tokenStorage;
  late _AuthRepo authRepo;
  late SessionCubit sessionCubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tokenStorage = TokenStorage();
    authRepo = _AuthRepo();
    sessionCubit = SessionCubit(
      getCurrentUserUseCase: GetCurrentUserUseCase(authRepo),
      tokenStorage: tokenStorage,
    );
  });

  tearDown(() async {
    await sessionCubit.close();
  });

  Future<void> simulateLoginSuccess({
    required String token,
    UserEntity? user,
  }) async {
    await tokenStorage.saveToken(token);
    await sessionCubit.applyAuthenticatedSession(
      AuthSessionEntity(token: token, user: user),
    );
  }

  test('successful login updates auth state immediately without /me', () async {
    final events = <String>[];

    await tokenStorage.saveToken('login-jwt');
    events.add('token-ready:${tokenStorage.token}');

    await sessionCubit.applyAuthenticatedSession(
      const AuthSessionEntity(token: 'login-jwt', user: _alice),
    );
    events.add('session:${sessionCubit.state.canUseStudentApis}');

    expect(events, ['token-ready:login-jwt', 'session:true']);
    expect(authRepo.meCalls, 0);
    expect(sessionCubit.state.status, SessionStatus.authenticated);
    expect(sessionCubit.state.user, _alice);
    expect(sessionCubit.state.isGuest, isFalse);
    expect(tokenStorage.isGuest, isFalse);
  });

  test('token is in memory before authenticated navigation/API would run',
      () async {
    var canCallAuthenticatedApi = false;

    await tokenStorage.saveToken('api-jwt');
    canCallAuthenticatedApi =
        tokenStorage.hasToken && (tokenStorage.token?.isNotEmpty ?? false);

    expect(canCallAuthenticatedApi, isTrue);
    expect(sessionCubit.state.canUseStudentApis, isFalse);

    await sessionCubit.applyAuthenticatedSession(
      const AuthSessionEntity(token: 'api-jwt', user: _alice),
    );

    expect(sessionCubit.state.canUseStudentApis, isTrue);
    expect(tokenStorage.token, 'api-jwt');
  });

  test('login without user hydrates via /me like restore-session', () async {
    authRepo.meResult = const Success(_alice);

    await simulateLoginSuccess(token: 'jwt-no-user', user: null);

    expect(authRepo.meCalls, 1);
    expect(sessionCubit.state.canUseStudentApis, isTrue);
    expect(sessionCubit.state.user, _alice);
  });

  test(
      'student token stays authenticated if /me fails with a non-401 after login',
      () async {
    authRepo.meResult = const Err(NetworkFailure());

    await simulateLoginSuccess(token: 'jwt-me-down', user: null);

    expect(tokenStorage.token, 'jwt-me-down');
    expect(sessionCubit.state.status, SessionStatus.authenticated);
    expect(sessionCubit.state.canUseStudentApis, isTrue);
    expect(sessionCubit.state.isGuest, isFalse);
  });

  test('restore uses the same stored token as login', () async {
    await simulateLoginSuccess(token: 'persisted-jwt', user: _alice);
    await sessionCubit.close();

    authRepo.meResult = const Success(_alice);
    final restored = SessionCubit(
      getCurrentUserUseCase: GetCurrentUserUseCase(authRepo),
      tokenStorage: TokenStorage(),
    );
    await restored.restore();

    expect(restored.state.canUseStudentApis, isTrue);
    expect(restored.state.user, _alice);
    await restored.close();
  });

  test('guest then login clears guest flags immediately', () async {
    await tokenStorage.saveToken('guest-jwt', isGuest: true);
    sessionCubit.setGuest();
    expect(sessionCubit.state.status, SessionStatus.guest);
    expect(sessionCubit.state.canUseStudentApis, isFalse);

    await simulateLoginSuccess(token: 'student-jwt', user: _alice);

    expect(tokenStorage.isGuest, isFalse);
    expect(tokenStorage.token, 'student-jwt');
    expect(sessionCubit.state.canUseStudentApis, isTrue);
    expect(sessionCubit.state.isGuest, isFalse);
  });

  test('logout stops using the old token and session', () async {
    await simulateLoginSuccess(token: 'old-jwt', user: _alice);

    await tokenStorage.clear();
    sessionCubit.clear();

    expect(tokenStorage.hasToken, isFalse);
    expect(tokenStorage.token, isNull);
    expect(sessionCubit.state.canUseStudentApis, isFalse);
    expect(sessionCubit.state.status, SessionStatus.unauthenticated);
    expect(sessionCubit.state.user, isNull);
  });

  test('login after logout does not reuse the previous user', () async {
    await simulateLoginSuccess(token: 'alice-jwt', user: _alice);
    await tokenStorage.clear();
    sessionCubit.clear();

    await simulateLoginSuccess(token: 'bob-jwt', user: _bob);

    expect(tokenStorage.token, 'bob-jwt');
    expect(sessionCubit.state.user, _bob);
    expect(sessionCubit.state.user, isNot(_alice));
  });

  test('in-flight load does not overwrite a token saved during login',
      () async {
    SharedPreferences.setMockInitialValues({});
    final storage = TokenStorage();

    final load = storage.load();
    await storage.saveToken('race-jwt');
    await load;

    expect(storage.token, 'race-jwt');
    expect(storage.isGuest, isFalse);
  });

  testWidgets(
      'Home does not show unauthenticated immediately after login',
      (tester) async {
    await simulateLoginSuccess(token: 'home-jwt', user: _alice);

    await tester.pumpWidget(
      BlocProvider<SessionCubit>.value(
        value: sessionCubit,
        child: MaterialApp(
          home: BlocBuilder<SessionCubit, SessionState>(
            builder: (context, session) {
              if (session.needsAuth) {
                return const Text('unauthenticated-home');
              }
              return Text(
                session.displayName.isEmpty
                    ? 'authenticated-home'
                    : session.displayName,
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('unauthenticated-home'), findsNothing);
    expect(find.text('Alice Student'), findsOneWidget);
  });
}
