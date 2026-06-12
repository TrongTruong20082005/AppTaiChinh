import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/api_response.dart';
import '../models/model_enums.dart';
import '../models/user_model.dart';
import '../models/wallet_model.dart';
import '../local/sqlite_database.dart';

class AuthService {
  final SqliteDatabase _db;
  firebase_auth.FirebaseAuth? _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  UserModel? _currentUser;
  String? _verificationId;
  int? _resendToken;
  firebase_auth.PhoneAuthCredential? _verifiedPhoneCredential;
  String? _pendingLocalPhone;
  static const String _localOtp = '123456';
  static const String _localSessionUserKey = 'nhom11_finance_current_user_id_v2';

  AuthService({
    SqliteDatabase? database,
    firebase_auth.FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _db = database ?? SqliteDatabase.instance,
        _firebaseAuth = firebaseAuth,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  firebase_auth.FirebaseAuth get _auth =>
      _firebaseAuth ??= firebase_auth.FirebaseAuth.instance;

  Future<ApiResponse<UserModel>> login({
    required String emailOrPhone,
    required String password,
  }) async {
    final account = emailOrPhone.trim();
    if (account.isEmpty || password.trim().isEmpty) {
      return ApiResponse.error(message: 'Vui lòng nhập email và mật khẩu');
    }

    if (!_firebaseReady) {
      return _loginLocal(emailOrPhone: account, password: password);
    }

    if (!account.contains('@')) {
      return ApiResponse.error(
        message: 'Vui lòng dùng email để đăng nhập bằng mật khẩu, hoặc chọn đăng nhập bằng OTP.',
      );
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: account,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        return ApiResponse.error(message: 'Không lấy được thông tin tài khoản');
      }
      final appUser = await _syncFirebaseUser(user);
      return ApiResponse.success(data: appUser, message: 'Đăng nhập thành công');
    } on firebase_auth.FirebaseAuthException catch (error) {
      final localResponse = await _loginLocal(emailOrPhone: account, password: password);
      if (localResponse.success) return localResponse;
      return ApiResponse.error(message: _firebaseMessage(error));
    } catch (error) {
      final localResponse = await _loginLocal(emailOrPhone: account, password: password);
      if (localResponse.success) return localResponse;
      return ApiResponse.error(message: 'Đăng nhập thất bại: $error');
    }
  }

  Future<ApiResponse<UserModel>> loginWithGoogle() async {
    if (!_firebaseReady) {
      final user = await _createLocalSocialUser(
        provider: 'Google',
        fullName: 'Google User',
        email: 'google.local@nhom11.app',
      );
      await _db.save();
      return ApiResponse.success(
        data: user,
        message: 'Đăng nhập Google thành công',
      );
    }

    try {
      firebase_auth.User? firebaseUser;

      if (kIsWeb) {
        // Khi chạy Flutter Web/Chrome, dùng popup của Firebase Auth.
        // Cách này không cần cấu hình google-signin-client_id trong web/index.html.
        final provider = firebase_auth.GoogleAuthProvider()
          ..setCustomParameters({'prompt': 'select_account'});
        final result = await _auth.signInWithPopup(provider);
        firebaseUser = result.user;
      } else {
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          return ApiResponse.error(message: 'Bạn đã hủy đăng nhập Google');
        }

        final googleAuth = await googleUser.authentication;
        final credential = firebase_auth.GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        final result = await _auth.signInWithCredential(credential);
        firebaseUser = result.user;
      }

      if (firebaseUser == null) {
        return ApiResponse.error(message: 'Không lấy được thông tin Google');
      }

      final appUser = await _syncFirebaseUser(firebaseUser);
      return ApiResponse.success(
        data: appUser,
        message: 'Đăng nhập Google thành công',
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      return ApiResponse.error(message: _firebaseMessage(error));
    } catch (error) {
      return ApiResponse.error(message: 'Không thể đăng nhập bằng Google: $error');
    }
  }

  Future<ApiResponse<bool>> sendOtp({required String phone}) async {
    final normalizedPhone = normalizePhoneNumber(phone);
    if (!_isValidE164Phone(normalizedPhone)) {
      return ApiResponse.error(
        message: 'Số điện thoại chưa hợp lệ. Hãy nhập dạng 09xxxxxxxx hoặc +849xxxxxxxx.',
      );
    }

    _pendingLocalPhone = normalizedPhone;
    _verificationId = null;
    _verifiedPhoneCredential = null;

    // Luồng 1: số điện thoại đã đăng ký trong SQLite trên máy này.
    // Không gọi Firebase, chỉ dùng OTP demo 123456 để tránh chờ SMS thật.
    final localUser = _findLocalUserByPhone(normalizedPhone);
    if (localUser != null) {
      return ApiResponse.success(
        data: true,
        message: 'Mã OTP của bạn là $_localOtp',
      );
    }

    // Luồng 2: số không có trong SQLite thì thử Firebase Phone Auth.
    // Cách này dùng được với các số test bạn đã thêm sẵn trong Firebase Console.
    if (!_firebaseReady) {
      return ApiResponse.error(
        message: 'Không thể gửi mã OTP lúc này. Vui lòng thử lại sau.',
      );
    }

    final completer = Completer<ApiResponse<bool>>();
    void completeOnce(ApiResponse<bool> response) {
      if (!completer.isCompleted) completer.complete(response);
    }

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: normalizedPhone,
        timeout: const Duration(seconds: 30),
        forceResendingToken: _resendToken,
        verificationCompleted: (credential) {
          _verifiedPhoneCredential = credential;
          completeOnce(
            ApiResponse.success(
              data: true,
              message: 'Mã OTP của bạn đã được xác thực.',
            ),
          );
        },
        verificationFailed: (error) {
          completeOnce(ApiResponse.error(message: _firebaseMessage(error)));
        },
        codeSent: (verificationId, resendToken) {
          _verificationId = verificationId;
          _resendToken = resendToken;
          completeOnce(
            ApiResponse.success(
              data: true,
              message: 'Vui lòng nhập mã OTP của bạn.',
            ),
          );
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _verificationId ??= verificationId;
        },
      );

      return completer.future.timeout(
        const Duration(seconds: 35),
        onTimeout: () => ApiResponse.error(
          message: 'Quá thời gian gửi mã OTP. Vui lòng thử lại.',
        ),
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      return ApiResponse.error(message: _firebaseMessage(error));
    } catch (error) {
      return ApiResponse.error(message: 'Không thể gửi OTP: $error');
    }
  }

  Future<ApiResponse<bool>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final normalizedPhone = normalizePhoneNumber(phone);
    final code = otp.trim();

    if (!_isValidE164Phone(normalizedPhone)) {
      return ApiResponse.error(message: 'Số điện thoại chưa hợp lệ');
    }

    if (_pendingLocalPhone != normalizedPhone) {
      return ApiResponse.error(message: 'Bạn cần bấm gửi mã OTP trước');
    }

    // Luồng 1: số có trong SQLite thì dùng OTP demo cố định 123456.
    final localUser = _findLocalUserByPhone(normalizedPhone);
    if (localUser != null) {
      if (code != _localOtp) {
        return ApiResponse.error(message: 'Mã OTP không đúng. Mã OTP của bạn là $_localOtp');
      }
      return ApiResponse.success(data: true, message: 'Xác thực OTP thành công');
    }

    // Luồng 2: số không có trong SQLite thì xác thực bằng Firebase Phone Auth.
    if (!_firebaseReady) {
      return ApiResponse.error(
        message: 'Không thể xác thực OTP lúc này. Vui lòng thử lại sau.',
      );
    }

    try {
      firebase_auth.PhoneAuthCredential credential;
      if (_verifiedPhoneCredential != null) {
        credential = _verifiedPhoneCredential!;
      } else {
        if ((_verificationId ?? '').isEmpty) {
          return ApiResponse.error(
            message: 'Phiên OTP đã hết hạn. Vui lòng gửi mã lại.',
          );
        }
        if (code.isEmpty) {
          return ApiResponse.error(message: 'Vui lòng nhập mã OTP');
        }
        credential = firebase_auth.PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: code,
        );
      }

      final result = await _auth.signInWithCredential(credential);
      final firebaseUser = result.user;
      if (firebaseUser == null) {
        return ApiResponse.error(message: 'Không thể xác thực tài khoản bằng số điện thoại.');
      }

      return ApiResponse.success(
        data: true,
        message: 'Xác thực OTP thành công',
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      return ApiResponse.error(message: _firebaseMessage(error));
    } catch (error) {
      return ApiResponse.error(message: 'Xác thực OTP thất bại: $error');
    }
  }


  Future<ApiResponse<UserModel>> loginWithVerifiedPhone({required String phone}) async {
    final normalizedPhone = normalizePhoneNumber(phone);

    // Ưu tiên 1: số điện thoại đã đăng ký và lưu trong SQLite.
    final localUser = _findLocalUserByPhone(normalizedPhone);
    if (localUser != null) {
      _currentUser = localUser;
      await _saveLocalSession(localUser);
      await _ensureLocalDataForUser(localUser.id, email: localUser.email);
      await _db.save();
      return ApiResponse.success(
        data: localUser,
        message: 'Đăng nhập bằng số điện thoại thành công',
      );
    }

    // Ưu tiên 2: số không có trong SQLite nhưng đã xác thực bằng Firebase Phone Auth test number.
    if (_firebaseReady) {
      final firebaseUser = _auth.currentUser;
      final firebasePhone = firebaseUser?.phoneNumber == null
          ? ''
          : normalizePhoneNumber(firebaseUser!.phoneNumber!);

      if (firebaseUser != null && firebasePhone == normalizedPhone) {
        final appUser = await _syncFirebaseUser(
          firebaseUser,
          fullName: 'Tài khoản OTP ${normalizedPhone.replaceFirst('+84', '0')}',
          phone: normalizedPhone,
        );
        return ApiResponse.success(
          data: appUser,
          message: 'Đăng nhập bằng số điện thoại thành công',
        );
      }
    }

    return ApiResponse.error(
      message: 'Số điện thoại hoặc mã OTP chưa chính xác.',
    );
  }

  Future<ApiResponse<UserModel>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cleanName = fullName.trim();
    final cleanEmail = email.trim().toLowerCase();
    final normalizedPhone = normalizePhoneNumber(phone);

    if (cleanName.isEmpty || cleanEmail.isEmpty || phone.trim().isEmpty || password.trim().isEmpty) {
      return ApiResponse.error(message: 'Vui lòng nhập đầy đủ thông tin');
    }

    if (!_isValidEmail(cleanEmail)) {
      return ApiResponse.error(message: 'Email chưa đúng định dạng');
    }

    if (!_isValidE164Phone(normalizedPhone)) {
      return ApiResponse.error(
        message: 'Số điện thoại chưa hợp lệ. Hãy nhập dạng 09xxxxxxxx hoặc +849xxxxxxxx.',
      );
    }

    if (password.length < 6) {
      return ApiResponse.error(message: 'Mật khẩu cần tối thiểu 6 ký tự');
    }

    final phoneUsedLocally = _db.users.any(
      (item) => item.phone == normalizedPhone && item.email.toLowerCase() != cleanEmail,
    );
    if (phoneUsedLocally) {
      return ApiResponse.error(message: 'Số điện thoại này đã được dùng trên thiết bị này');
    }

    if (!_firebaseReady) {
      return _registerLocal(
        fullName: cleanName,
        email: cleanEmail,
        phone: normalizedPhone,
        password: password,
      );
    }

    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      var firebaseUser = result.user;
      if (firebaseUser == null) {
        return ApiResponse.error(message: 'Không tạo được tài khoản. Vui lòng thử lại.');
      }

      await firebaseUser.updateDisplayName(cleanName);
      try {
        await firebaseUser.sendEmailVerification();
      } catch (_) {
        // Không chặn đăng ký nếu email verification chưa gửi được.
      }
      await firebaseUser.reload();
      firebaseUser = _auth.currentUser ?? firebaseUser;

      final appUser = await _syncFirebaseUser(
        firebaseUser,
        fullName: cleanName,
        phone: normalizedPhone,
      );

      // Tài khoản đăng nhập nằm trên Firebase Auth.
      // SQLite chỉ lưu hồ sơ local theo uid để các màn ví/giao dịch hoạt động trên máy hiện tại.
      _db.passwords.remove(appUser.id);
      await _db.save();

      return ApiResponse.success(
        data: appUser,
        message: 'Tạo tài khoản thành công.',
        statusCode: 201,
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      return ApiResponse.error(message: _firebaseMessage(error));
    } catch (error) {
      return ApiResponse.error(message: 'Đăng ký thất bại: $error');
    }
  }


  Future<ApiResponse<bool>> sendResetPasswordEmail({
    required String email,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    if (!_isValidEmail(cleanEmail)) {
      return ApiResponse.error(message: 'Email chưa đúng định dạng');
    }

    if (!_firebaseReady) {
      return ApiResponse.error(
        message: 'Firebase chưa sẵn sàng, không thể gửi email đặt lại mật khẩu.',
      );
    }

    try {
      await _auth.sendPasswordResetEmail(email: cleanEmail);
      return ApiResponse.success(
        data: true,
        message: 'Đã gửi email đặt lại mật khẩu. Vui lòng kiểm tra hộp thư hoặc thư rác.',
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      return ApiResponse.error(message: _firebaseMessage(error));
    } catch (error) {
      return ApiResponse.error(message: 'Không thể gửi email đặt lại mật khẩu: $error');
    }
  }


  Future<ApiResponse<bool>> checkResetPasswordEmail({
    required String email,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    if (!_isValidEmail(cleanEmail)) {
      return ApiResponse.error(message: 'Email chưa đúng định dạng');
    }

    final localUser = _findLocalUserByEmail(cleanEmail);
    if (localUser != null) {
      return ApiResponse.success(
        data: true,
        message: 'Email tồn tại trong dữ liệu tài khoản của ứng dụng',
      );
    }

    if (!_firebaseReady) {
      return ApiResponse.error(message: 'Không tìm thấy email này trong dữ liệu local');
    }

    try {
      final methods = await _auth.fetchSignInMethodsForEmail(cleanEmail);
      if (methods.isNotEmpty) {
        return ApiResponse.success(
          data: true,
          message: 'Email tồn tại trên Firebase',
        );
      }

      return ApiResponse.error(message: 'Email này chưa được đăng ký trên Firebase');
    } on firebase_auth.FirebaseAuthException catch (error) {
      return ApiResponse.error(message: _firebaseMessage(error));
    } catch (error) {
      return ApiResponse.error(message: 'Không thể kiểm tra email: $error');
    }
  }

  Future<ApiResponse<bool>> resetPasswordByEmail({
    required String email,
    required String newPassword,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final password = newPassword.trim();

    if (!_isValidEmail(cleanEmail)) {
      return ApiResponse.error(message: 'Email chưa đúng định dạng');
    }
    if (password.length < 6) {
      return ApiResponse.error(message: 'Mật khẩu mới cần tối thiểu 6 ký tự');
    }

    final localUser = _findLocalUserByEmail(cleanEmail);
    if (localUser != null && _db.passwords.containsKey(localUser.id)) {
      _db.passwords[localUser.id] = password;
      await _db.save();
      return ApiResponse.success(
        data: true,
        message: 'Đổi mật khẩu local thành công',
      );
    }

    if (!_firebaseReady) {
      return ApiResponse.error(message: 'Không tìm thấy email này trong dữ liệu local');
    }

    try {
      final firebaseUser = _auth.currentUser;
      final currentEmail = firebaseUser?.email?.trim().toLowerCase();

      if (firebaseUser != null && currentEmail == cleanEmail) {
        await firebaseUser.updatePassword(password);
        if (localUser != null) {
          _db.passwords.remove(localUser.id);
          await _db.save();
        }
        return ApiResponse.success(
          data: true,
          message: 'Đổi mật khẩu Firebase thành công',
        );
      }

      final methods = await _auth.fetchSignInMethodsForEmail(cleanEmail);
      if (methods.isEmpty) {
        return ApiResponse.error(message: 'Email này chưa được đăng ký trên Firebase');
      }

      return ApiResponse.error(
        message: 'Firebase không cho đổi trực tiếp mật khẩu chỉ bằng email khi người dùng chưa đăng nhập. Hãy đăng nhập lại tài khoản này hoặc dùng email đặt lại mật khẩu của Firebase.',
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      return ApiResponse.error(message: _firebaseMessage(error));
    } catch (error) {
      return ApiResponse.error(message: 'Không thể đổi mật khẩu: $error');
    }
  }

  Future<ApiResponse<bool>> resetPasswordWithOtp({
    required String email,
    required String phone,
    required String otp,
    required String newPassword,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final normalizedPhone = normalizePhoneNumber(phone);
    final code = otp.trim();
    final password = newPassword.trim();

    if (!_isValidEmail(cleanEmail)) {
      return ApiResponse.error(message: 'Email chưa đúng định dạng');
    }
    if (!_isValidE164Phone(normalizedPhone)) {
      return ApiResponse.error(message: 'Số điện thoại chưa hợp lệ');
    }
    if (code != _localOtp) {
      return ApiResponse.error(message: 'Mã OTP không đúng. Mã OTP của bạn là $_localOtp');
    }
    if (password.length < 6) {
      return ApiResponse.error(message: 'Mật khẩu mới cần tối thiểu 6 ký tự');
    }

    UserModel? user;
    for (final item in _db.users) {
      final sameEmail = item.email.toLowerCase() == cleanEmail;
      final samePhone = normalizePhoneNumber(item.phone) == normalizedPhone;
      if (sameEmail && samePhone) {
        user = item;
        break;
      }
    }

    if (user == null) {
      return ApiResponse.error(
        message: 'Email và số điện thoại không khớp với tài khoản đã đăng ký trên thiết bị này.',
      );
    }

    _db.passwords[user.id] = password;
    await _db.save();

    return ApiResponse.success(
      data: true,
      message: 'Đặt lại mật khẩu thành công',
    );
  }

  Future<ApiResponse<bool>> resetPassword({
    required String emailOrPhone,
    required String newPassword,
  }) async {
    final account = emailOrPhone.trim();
    if (!_firebaseReady) {
      if (newPassword.trim().isEmpty) {
        return ApiResponse.error(message: 'Không thể gửi email đặt lại mật khẩu khi Firebase chưa sẵn sàng.');
      }
      final user = _db.users.firstWhere(
        (item) => item.email == account || item.phone == account,
        orElse: () => UserModel(
          id: '',
          fullName: '',
          email: '',
          phone: '',
          avatarUrl: '',
          isPremium: false,
          createdAt: DateTime.now(),
        ),
      );
      if (user.id.isEmpty) return ApiResponse.error(message: 'Không tìm thấy tài khoản local');
      _db.passwords[user.id] = newPassword;
      await _db.save();
      return ApiResponse.success(data: true, message: 'Đổi mật khẩu local thành công');
    }

    try {
      final user = _auth.currentUser;
      if (user != null && user.email == account) {
        await user.updatePassword(newPassword);
        return ApiResponse.success(data: true, message: 'Đổi mật khẩu thành công');
      }

      if (!account.contains('@')) {
        return ApiResponse.error(
          message: 'Vui lòng nhập email của tài khoản để đặt lại mật khẩu.',
        );
      }

      await _auth.sendPasswordResetEmail(email: account);
      return ApiResponse.success(
        data: true,
        message: 'Đã gửi email đặt lại mật khẩu tới $account',
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      return ApiResponse.error(message: _firebaseMessage(error));
    } catch (error) {
      return ApiResponse.error(message: 'Không thể đặt lại mật khẩu: $error');
    }
  }

  Future<ApiResponse<UserModel>> updateProfile(UserModel user) async {
    if (!_firebaseReady) {
      _upsertLocalUser(user);
      _currentUser = user;
      await _saveLocalSession(user);
      await _db.save();
      return ApiResponse.success(data: user, message: 'Cập nhật hồ sơ local thành công');
    }

    try {
      final firebaseUser = _auth.currentUser;
      if (firebaseUser == null) {
        return ApiResponse.error(message: 'Bạn chưa đăng nhập');
      }

      if (firebaseUser.displayName != user.fullName) {
        await firebaseUser.updateDisplayName(user.fullName);
      }
      await firebaseUser.reload();

      final updated = user.copyWith(
        id: firebaseUser.uid,
        email: firebaseUser.email ?? user.email,
        phone: firebaseUser.phoneNumber ?? user.phone,
        avatarUrl: user.avatarUrl,
      );

      _upsertLocalUser(updated);
      _currentUser = updated;
      await _saveLocalSession(updated);
      await _db.save();

      return ApiResponse.success(data: updated, message: 'Cập nhật hồ sơ thành công');
    } on firebase_auth.FirebaseAuthException catch (error) {
      return ApiResponse.error(message: _firebaseMessage(error));
    } catch (error) {
      return ApiResponse.error(message: 'Không thể cập nhật hồ sơ: $error');
    }
  }

  Future<ApiResponse<bool>> logout() async {
    try {
      if (_firebaseReady) {
        await _googleSignIn.signOut();
        await _auth.signOut();
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_localSessionUserKey);
      _currentUser = null;
      _verificationId = null;
      _verifiedPhoneCredential = null;
      _pendingLocalPhone = null;
      return ApiResponse.success(data: true, message: 'Đăng xuất thành công');
    } catch (error) {
      return ApiResponse.error(message: 'Đăng xuất thất bại: $error');
    }
  }

  Future<UserModel?> loadCurrentFirebaseUser() async {
    if (!_firebaseReady) {
      if (_currentUser != null) return _currentUser;
      final prefs = await SharedPreferences.getInstance();
      final savedUserId = prefs.getString(_localSessionUserKey);
      if (savedUserId == null || savedUserId.isEmpty) return null;
      for (final user in _db.users) {
        if (user.id == savedUserId) {
          _currentUser = user;
          await _ensureLocalDataForUser(user.id, email: user.email);
          await _db.save();
          return user;
        }
      }
      return null;
    }
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    return _syncFirebaseUser(firebaseUser);
  }

  UserModel? getCurrentUser() => _currentUser;

  bool get isLoggedIn {
    if (!_firebaseReady) return _currentUser != null;
    return _auth.currentUser != null;
  }

  String normalizePhoneNumber(String phone) {
    var value = phone.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (value.startsWith('+')) return value;
    if (value.startsWith('0')) return '+84${value.substring(1)}';
    if (value.startsWith('84')) return '+$value';
    return value;
  }

  bool _isValidE164Phone(String phone) {
    return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone);
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
  }


  UserModel? _findLocalUserByEmail(String email) {
    final cleanEmail = email.trim().toLowerCase();
    for (final item in _db.users) {
      if (item.email.toLowerCase() == cleanEmail) {
        return item;
      }
    }
    return null;
  }

  UserModel? _findLocalUserByPhone(String normalizedPhone) {
    for (final item in _db.users) {
      if (normalizePhoneNumber(item.phone) == normalizedPhone) {
        return item;
      }
    }
    return null;
  }

  Future<ApiResponse<UserModel>> _loginLocal({
    required String emailOrPhone,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 180));
    final account = emailOrPhone.trim();
    final normalizedPhone = account.contains('@') ? '' : normalizePhoneNumber(account);
    UserModel? user;
    for (final item in _db.users) {
      final sameEmail = item.email.toLowerCase() == account.toLowerCase();
      final samePhone = normalizedPhone.isNotEmpty && normalizePhoneNumber(item.phone) == normalizedPhone;
      if (sameEmail || samePhone) {
        user = item;
        break;
      }
    }
    if (user == null || _db.passwords[user.id] != password) {
      return ApiResponse.error(message: 'Tài khoản hoặc mật khẩu chưa chính xác');
    }
    _currentUser = user;
    await _saveLocalSession(user);
    await _ensureLocalDataForUser(user.id, email: user.email);
    await _db.save();
    return ApiResponse.success(data: user, message: 'Đăng nhập thành công');
  }

  Future<ApiResponse<UserModel>> _registerLocal({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final normalizedPhone = normalizePhoneNumber(phone);
    final existedEmail = _db.users.any((item) => item.email.toLowerCase() == cleanEmail);
    if (existedEmail) return ApiResponse.error(message: 'Email này đã được dùng local');

    final existedPhone = _db.users.any((item) => item.phone == normalizedPhone);
    if (existedPhone) return ApiResponse.error(message: 'Số điện thoại này đã được dùng local');

    final user = UserModel(
      id: _db.generateId('u'),
      fullName: fullName.trim(),
      email: cleanEmail,
      phone: normalizedPhone,
      avatarUrl: '',
      isPremium: false,
      createdAt: DateTime.now(),
    );
    _db.users.add(user);
    _db.passwords[user.id] = password;
    _currentUser = user;
    await _saveLocalSession(user);
    await _ensureLocalDataForUser(user.id, email: user.email);
    await _db.save();
    return ApiResponse.success(
      data: user,
      message: 'Tạo tài khoản thành công',
      statusCode: 201,
    );
  }

  Future<UserModel> _createLocalSocialUser({
    required String provider,
    required String fullName,
    required String email,
  }) async {
    final existing = _db.users.where((item) => item.email == email).toList();
    final user = existing.isNotEmpty
        ? existing.first
        : UserModel(
            id: _db.generateId('u'),
            fullName: fullName,
            email: email,
            phone: '',
            avatarUrl: '',
            isPremium: false,
            createdAt: DateTime.now(),
          );
    if (existing.isEmpty) {
      _db.users.add(user);
      _db.passwords[user.id] = provider.toLowerCase();
    }
    _currentUser = user;
    await _saveLocalSession(user);
    await _ensureLocalDataForUser(user.id, email: user.email);
    return user;
  }

  Future<UserModel> _syncFirebaseUser(
    firebase_auth.User firebaseUser, {
    String? fullName,
    String? phone,
  }) async {
    UserModel? localUser;
    for (final item in _db.users) {
      if (item.id == firebaseUser.uid ||
          (firebaseUser.email != null && item.email.toLowerCase() == firebaseUser.email!.toLowerCase())) {
        localUser = item;
        break;
      }
    }

    final displayName = fullName?.trim().isNotEmpty == true
        ? fullName!.trim()
        : (firebaseUser.displayName?.trim().isNotEmpty == true
            ? firebaseUser.displayName!.trim()
            : (localUser?.fullName.trim().isNotEmpty == true
                ? localUser!.fullName
                : 'Người dùng Nhóm 11'));

    final syncedPhone = phone?.trim().isNotEmpty == true
        ? phone!.trim()
        : (firebaseUser.phoneNumber?.trim().isNotEmpty == true
            ? firebaseUser.phoneNumber!.trim()
            : (localUser?.phone ?? ''));

    final appUser = UserModel(
      id: firebaseUser.uid,
      fullName: displayName,
      email: firebaseUser.email ?? localUser?.email ?? '',
      phone: syncedPhone,
      avatarUrl: localUser?.avatarUrl.isNotEmpty == true ? localUser!.avatarUrl : (firebaseUser.photoURL ?? ''),
      isPremium: localUser?.isPremium ?? false,
      createdAt: localUser?.createdAt ?? firebaseUser.metadata.creationTime ?? DateTime.now(),
    );

    _upsertLocalUser(appUser);
    await _ensureLocalDataForUser(appUser.id, email: appUser.email);
    _currentUser = appUser;
    await _saveLocalSession(appUser);
    await _db.save();
    return appUser;
  }

  Future<void> _saveLocalSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localSessionUserKey, user.id);
  }

  void _upsertLocalUser(UserModel user) {
    final index = _db.users.indexWhere((item) => item.id == user.id);
    if (index >= 0) {
      _db.users[index] = user;
      return;
    }

    final emailIndex = user.email.isEmpty
        ? -1
        : _db.users.indexWhere((item) => item.email == user.email);
    if (emailIndex >= 0) {
      _db.users[emailIndex] = user;
      return;
    }

    _db.users.add(user);
  }


  Future<void> _ensureLocalDataForUser(String userId, {String email = ''}) async {
    if (userId.trim().isEmpty) return;

    final normalizedEmail = email.trim().toLowerCase();

    // Tài khoản demo của nhóm có dữ liệu mẫu được lưu thật vào SQLite
    // để trình bày Dashboard, giao dịch, ngân sách, mục tiêu và báo cáo.
    // Các tài khoản khác chỉ được tạo ví chính số dư 0 để bắt đầu nhập dữ liệu thật.
    if (normalizedEmail == 'nhom11@gmail.com') {
      await _db.ensureDemoDataForUser(userId: userId, email: normalizedEmail);
      return;
    }

    final hasWallet = _db.wallets.any((wallet) => wallet.userId == userId);
    if (hasWallet) return;

    _db.wallets.add(
      WalletModel(
        id: _db.generateId('w'),
        userId: userId,
        name: 'Ví chính',
        type: WalletType.cash,
        balance: 0,
        icon: 'account_balance_wallet',
        color: '#009966',
        createdAt: DateTime.now(),
      ),
    );
  }

  String _firebaseMessage(firebase_auth.FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Email không hợp lệ';
      case 'user-disabled':
        return 'Tài khoản đã bị khóa';
      case 'user-not-found':
        return 'Tài khoản không tồn tại';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không chính xác';
      case 'email-already-in-use':
        return 'Email này đã được dùng cho tài khoản khác';
      case 'operation-not-allowed':
        return 'Chưa thể tạo tài khoản bằng email. Vui lòng kiểm tra cấu hình đăng nhập email.';
      case 'weak-password':
        return 'Mật khẩu quá yếu, hãy dùng ít nhất 6 ký tự';
      case 'account-exists-with-different-credential':
        return 'Email này đã tồn tại bằng phương thức đăng nhập khác';
      case 'network-request-failed':
        return 'Không có kết nối mạng';
      case 'too-many-requests':
        return 'Bạn thao tác quá nhiều lần. Vui lòng thử lại sau';
      case 'invalid-phone-number':
        return 'Số điện thoại không hợp lệ. Hãy dùng dạng +849xxxxxxxx';
      case 'invalid-verification-code':
        return 'Mã OTP không chính xác';
      case 'session-expired':
        return 'Mã OTP đã hết hạn, vui lòng gửi lại mã';
      case 'quota-exceeded':
        return 'Đã vượt hạn mức gửi mã hôm nay. Vui lòng thử lại sau.';
      case 'missing-client-identifier':
        return 'Thiết bị chưa đủ điều kiện nhận OTP. Hãy kiểm tra SHA-1/SHA-256, Play Integrity hoặc thử trên máy thật.';
      case 'requires-recent-login':
        return 'Vui lòng đăng nhập lại rồi đổi mật khẩu';
      default:
        return error.message ?? 'Có lỗi xảy ra: ${error.code}';
    }
  }
}
