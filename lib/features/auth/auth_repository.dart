import '../../core/logging/app_logger.dart';
import '../../core/models/app_models.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import 'models/phone_login_otp_response.dart';

class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  }) : _apiClient = apiClient,
       _tokenStorage = tokenStorage;

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  Future<AuthSession?> restoreSession() async {
    final session = _tokenStorage.readSession();
    AppLogger.info(
      session == null ? 'No stored session found' : 'Stored session found',
      name: 'auth.repository',
    );
    if (session == null) {
      return null;
    }
    return session;
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    AppLogger.info('Attempting login for $email', name: 'auth.repository');
    final data = await _apiClient.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    final session = AuthSession.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
    await _tokenStorage.saveSession(session);
    AppLogger.info(
      'Login succeeded for role ${session.role.apiValue}',
      name: 'auth.repository',
    );
    return session;
  }

  Future<PhoneLoginOtpResponse> requestPhoneLoginOtp({
    required String phone,
  }) async {
    AppLogger.info(
      'Requesting phone login OTP for $phone',
      name: 'auth.repository',
    );
    final data = await _apiClient.post(
      '/auth/login/phone/otp',
      data: {'phone': phone},
    );
    return PhoneLoginOtpResponse.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  Future<AuthSession> loginWithPhone({
    required String phone,
    required String verificationCode,
  }) async {
    AppLogger.info(
      'Attempting phone login for $phone',
      name: 'auth.repository',
    );
    final data = await _apiClient.post(
      '/auth/login/phone',
      data: {'phone': phone, 'verificationCode': verificationCode},
    );
    final session = AuthSession.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
    await _tokenStorage.saveSession(session);
    AppLogger.info(
      'Phone login succeeded for role ${session.role.apiValue}',
      name: 'auth.repository',
    );
    return session;
  }

  Future<AuthSession> signup({
    required UserRole role,
    required String email,
    required String password,
    required String name,
    required String phone,
    String? razorpayLinkedAccountId,
  }) async {
    AppLogger.info(
      'Attempting signup for role ${role.apiValue}',
      name: 'auth.repository',
    );
    final rolePath = switch (role) {
      UserRole.customer => '/auth/signup/customer',
      UserRole.restaurant => '/auth/signup/restaurant',
      UserRole.deliveryPartner => '/auth/signup/delivery-partner',
      UserRole.admin => '/auth/signup/customer',
    };
    final payload = <String, dynamic>{
      'email': email,
      'password': password,
      'name': name,
      'phone': phone,
      if (razorpayLinkedAccountId != null && razorpayLinkedAccountId.isNotEmpty)
        'razorpayLinkedAccountId': razorpayLinkedAccountId,
    };
    await _apiClient.post(rolePath, data: payload);
    return login(email: email, password: password);
  }

  Future<UserProfile> currentUser() async {
    AppLogger.info('Fetching current user profile', name: 'auth.repository');
    final data = await _apiClient.get('/auth/me');
    return UserProfile.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> logout() async {
    AppLogger.info('Logging out current user', name: 'auth.repository');
    final refreshToken = _tokenStorage.refreshToken;
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _apiClient.post(
        '/auth/logout',
        data: {'refreshToken': refreshToken},
      );
    }
    await _tokenStorage.clear();
    AppLogger.info('Local session cleared', name: 'auth.repository');
  }
}
