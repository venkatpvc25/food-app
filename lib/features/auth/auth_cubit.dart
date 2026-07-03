import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/logging/app_logger.dart';
import '../../core/models/app_models.dart';
import '../../core/network/api_exception.dart';
import '../../core/notifications/push_notification_service.dart';
import 'auth_repository.dart';
import 'models/phone_login_otp_response.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.session,
    this.profile,
    this.errorMessage,
  });

  final AuthStatus status;
  final AuthSession? session;
  final UserProfile? profile;
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    UserProfile? profile,
    String? errorMessage,
    bool clearSession = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      profile: profile ?? this.profile,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, session, profile, errorMessage];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository repository,
    required PushNotificationService pushNotificationService,
  }) : _repository = repository,
       _pushNotificationService = pushNotificationService,
       super(const AuthState());

  final AuthRepository _repository;
  final PushNotificationService _pushNotificationService;

  Future<void> restoreSession() async {
    AppLogger.info('Restoring session', name: 'auth.cubit');
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    try {
      final session = await _repository.restoreSession();
      if (session == null) {
        AppLogger.info('No active session restored', name: 'auth.cubit');
        emit(
          state.copyWith(
            status: AuthStatus.unauthenticated,
            clearSession: true,
          ),
        );
        return;
      }
      UserProfile? profile;
      try {
        profile = await _repository.currentUser();
      } catch (_) {}
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          session: session,
          profile: profile,
          errorMessage: null,
        ),
      );
      await _pushNotificationService.registerCurrentDeviceToken();
      AppLogger.info(
        'Session restored for role ${session.role.apiValue}',
        name: 'auth.cubit',
      );
    } on ApiException catch (error) {
      AppLogger.error(
        'Session restore failed',
        name: 'auth.cubit',
        error: error,
      );
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: error.message,
          clearSession: true,
        ),
      );
    } catch (error) {
      AppLogger.error(
        'Unexpected session restore failure',
        name: 'auth.cubit',
        error: error,
      );
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: error.toString(),
          clearSession: true,
        ),
      );
    }
  }

  Future<void> login({required String email, required String password}) async {
    AppLogger.info('Login flow started', name: 'auth.cubit');
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    try {
      final session = await _repository.login(email: email, password: password);
      UserProfile? profile;
      try {
        profile = await _repository.currentUser();
      } catch (_) {}
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          session: session,
          profile: profile,
        ),
      );
      await _pushNotificationService.registerCurrentDeviceToken();
      AppLogger.info(
        'Login flow completed for role ${session.role.apiValue}',
        name: 'auth.cubit',
      );
    } on ApiException catch (error) {
      AppLogger.error('Login failed', name: 'auth.cubit', error: error);
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: error.message,
        ),
      );
    } catch (error) {
      AppLogger.error(
        'Unexpected login failure',
        name: 'auth.cubit',
        error: error,
      );
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<PhoneLoginOtpResponse?> requestPhoneLoginOtp({
    required String phone,
  }) async {
    AppLogger.info('Phone OTP request started', name: 'auth.cubit');
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    try {
      final otp = await _repository.requestPhoneLoginOtp(phone: phone);
      emit(state.copyWith(status: AuthStatus.unauthenticated));
      return otp;
    } on ApiException catch (error) {
      AppLogger.error(
        'Phone OTP request failed',
        name: 'auth.cubit',
        error: error,
      );
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: error.message,
        ),
      );
    } catch (error) {
      AppLogger.error(
        'Unexpected phone OTP request failure',
        name: 'auth.cubit',
        error: error,
      );
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: error.toString(),
        ),
      );
    }
    return null;
  }

  Future<void> loginWithPhone({
    required String phone,
    required String verificationCode,
  }) async {
    AppLogger.info('Phone login flow started', name: 'auth.cubit');
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    try {
      final session = await _repository.loginWithPhone(
        phone: phone,
        verificationCode: verificationCode,
      );
      UserProfile? profile;
      try {
        profile = await _repository.currentUser();
      } catch (_) {}
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          session: session,
          profile: profile,
        ),
      );
      await _pushNotificationService.registerCurrentDeviceToken();
      AppLogger.info(
        'Phone login flow completed for role ${session.role.apiValue}',
        name: 'auth.cubit',
      );
    } on ApiException catch (error) {
      AppLogger.error('Phone login failed', name: 'auth.cubit', error: error);
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: error.message,
        ),
      );
    } catch (error) {
      AppLogger.error(
        'Unexpected phone login failure',
        name: 'auth.cubit',
        error: error,
      );
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> signup({
    required UserRole role,
    required String email,
    required String password,
    required String name,
    required String phone,
    String? razorpayLinkedAccountId,
  }) async {
    AppLogger.info(
      'Signup flow started for role ${role.apiValue}',
      name: 'auth.cubit',
    );
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    try {
      final session = await _repository.signup(
        role: role,
        email: email,
        password: password,
        name: name,
        phone: phone,
        razorpayLinkedAccountId: razorpayLinkedAccountId,
      );
      emit(state.copyWith(status: AuthStatus.authenticated, session: session));
      await _pushNotificationService.registerCurrentDeviceToken();
      AppLogger.info(
        'Signup flow completed for role ${session.role.apiValue}',
        name: 'auth.cubit',
      );
    } on ApiException catch (error) {
      AppLogger.error('Signup failed', name: 'auth.cubit', error: error);
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: error.message,
        ),
      );
    } catch (error) {
      AppLogger.error(
        'Unexpected signup failure',
        name: 'auth.cubit',
        error: error,
      );
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> logout() async {
    AppLogger.info('Logout flow started', name: 'auth.cubit');
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    try {
      await _pushNotificationService.deleteCurrentDeviceToken();
      await _repository.logout();
    } finally {
      AppLogger.info('Logout flow completed', name: 'auth.cubit');
      emit(
        state.copyWith(status: AuthStatus.unauthenticated, clearSession: true),
      );
    }
  }
}
