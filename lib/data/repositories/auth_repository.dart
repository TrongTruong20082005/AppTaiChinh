import '../models/api_response.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _authService;

  AuthRepository(this._authService);

  Future<ApiResponse<UserModel>> login({
    required String emailOrPhone,
    required String password,
  }) {
    return _authService.login(
      emailOrPhone: emailOrPhone,
      password: password,
    );
  }

  Future<ApiResponse<UserModel>> loginWithGoogle() {
    return _authService.loginWithGoogle();
  }

  Future<ApiResponse<UserModel>> loginWithVerifiedPhone({required String phone}) {
    return _authService.loginWithVerifiedPhone(phone: phone);
  }

  Future<ApiResponse<bool>> sendOtp({required String phone}) {
    return _authService.sendOtp(phone: phone);
  }

  Future<ApiResponse<UserModel>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return _authService.register(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
  }

  Future<ApiResponse<bool>> verifyOtp({
    required String phone,
    required String otp,
  }) {
    return _authService.verifyOtp(
      phone: phone,
      otp: otp,
    );
  }


  Future<ApiResponse<bool>> sendResetPasswordEmail({required String email}) {
    return _authService.sendResetPasswordEmail(email: email);
  }


  Future<ApiResponse<bool>> checkResetPasswordEmail({required String email}) {
    return _authService.checkResetPasswordEmail(email: email);
  }

  Future<ApiResponse<bool>> resetPasswordByEmail({
    required String email,
    required String newPassword,
  }) {
    return _authService.resetPasswordByEmail(
      email: email,
      newPassword: newPassword,
    );
  }

  Future<ApiResponse<bool>> resetPassword({
    required String emailOrPhone,
    required String newPassword,
  }) {
    return _authService.resetPassword(
      emailOrPhone: emailOrPhone,
      newPassword: newPassword,
    );
  }

  Future<ApiResponse<bool>> resetPasswordWithOtp({
    required String email,
    required String phone,
    required String otp,
    required String newPassword,
  }) {
    return _authService.resetPasswordWithOtp(
      email: email,
      phone: phone,
      otp: otp,
      newPassword: newPassword,
    );
  }

  Future<ApiResponse<UserModel>> updateProfile(UserModel user) {
    return _authService.updateProfile(user);
  }

  Future<ApiResponse<bool>> logout() {
    return _authService.logout();
  }

  Future<UserModel?> loadCurrentFirebaseUser() {
    return _authService.loadCurrentFirebaseUser();
  }

  UserModel? getCurrentUser() {
    return _authService.getCurrentUser();
  }

  bool get isLoggedIn {
    return _authService.isLoggedIn;
  }
}
