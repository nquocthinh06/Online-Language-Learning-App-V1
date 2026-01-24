import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

/// Authentication result
class AuthResult {
  final bool success;
  final String? message;
  final String? userId;
  final Map<String, dynamic>? data;

  AuthResult({required this.success, this.message, this.userId, this.data});

  // Alias for backward compatibility
  String? get error => message;
}

/// Authentication service using backend API
class AuthService extends ChangeNotifier {
  String? _userId;
  String? _email;
  String? _displayName;
  String? _photoUrl;
  String? _role;
  bool _isLoading = false;

  // Getters
  String get userId => _userId ?? '';
  String? get currentUserEmail => _email;
  String? get currentUserName => _displayName;
  String? get currentUserPhotoUrl => _photoUrl;
  String? get currentUserRole => _role;
  bool get isLoggedIn => _userId != null;
  bool get isLoading => _isLoading;

  /// Initialize auth service - check for saved session
  Future<void> init() async {
    await ApiService.init();

    if (ApiService.isAuthenticated) {
      await _loadProfile();
    }
  }

  /// Load user profile from API
  Future<void> _loadProfile() async {
    final response = await ApiService.get('/auth/profile');

    if (response.success && response.data != null) {
      _userId = response.data['id'];
      _email = response.data['email'];
      _displayName = response.data['displayName'];
      _photoUrl = response.data['photoUrl'];
      _role = response.data['role'];
      notifyListeners();
    } else {
      // Token expired or invalid
      await signOut();
    }
  }

  /// Sign up with email and password
  Future<AuthResult> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String dateOfBirth,
    required String gender,
    required String primaryLanguage,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post('/auth/register', {
        'email': email,
        'password': password,
        'displayName': displayName,
        'dateOfBirth': dateOfBirth,
        'gender': gender,
        'primaryLanguage': primaryLanguage,
      });

      if (response.success && response.data != null) {
        // Save token
        await ApiService.setAuthToken(response.data['token']);

        // Set user data
        final user = response.data['user'];
        _userId = user['id'];
        _email = user['email'];
        _displayName = user['displayName'];
        _role = user['role'] ?? 'student';

        notifyListeners();
        return AuthResult(
          success: true,
          message: 'Đăng ký thành công!',
          userId: _userId,
        );
      } else {
        return AuthResult(
          success: false,
          message: response.message ?? 'Đăng ký thất bại',
        );
      }
    } catch (e) {
      return AuthResult(success: false, message: 'Lỗi: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sign in with email and password
  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post('/auth/login', {
        'email': email,
        'password': password,
      });

      if (response.success && response.data != null) {
        // Save token
        await ApiService.setAuthToken(response.data['token']);

        // Set user data
        final user = response.data['user'];
        _userId = user['id'];
        _email = user['email'];
        _displayName = user['displayName'];
        _photoUrl = user['photoUrl'];
        _role = user['role'] ?? 'student';

        notifyListeners();
        return AuthResult(
          success: true,
          message: 'Đăng nhập thành công!',
          userId: _userId,
        );
      } else {
        return AuthResult(
          success: false,
          message: response.message ?? 'Email hoặc mật khẩu không đúng',
        );
      }
    } catch (e) {
      return AuthResult(success: false, message: 'Lỗi kết nối: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sign in with Google (not implemented - requires separate setup)
  Future<AuthResult> signInWithGoogle() async {
    return AuthResult(
      success: false,
      message: 'Google Sign-In chưa được hỗ trợ với MySQL backend',
    );
  }

  /// Sign out
  Future<void> signOut() async {
    await ApiService.setAuthToken(null);

    // Clear local storage
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('user_email');
    await prefs.remove('user_name');

    _userId = null;
    _email = null;
    _displayName = null;
    _photoUrl = null;
    _role = null;

    notifyListeners();
  }

  /// Reset password
  Future<AuthResult> resetPassword(String email) async {
    try {
      final response = await ApiService.post('/auth/reset-password-request', {
        'email': email,
      });

      if (response.success) {
        return AuthResult(
          success: true,
          message:
              response.message ??
              'Nếu email tồn tại, chúng tôi đã gửi hướng dẫn đặt lại mật khẩu',
          data: response.data is Map<String, dynamic>
              ? response.data
              : null,
        );
      }

      return AuthResult(
        success: false,
        message: response.message ?? 'Không thể gửi yêu cầu đặt lại mật khẩu',
      );
    } catch (e) {
      return AuthResult(success: false, message: 'Lỗi: $e');
    }
  }

  /// Refresh profile data from backend
  Future<void> refreshProfile() async {
    if (!ApiService.isAuthenticated) return;
    await _loadProfile();
  }

  /// Update profile info
  Future<AuthResult> updateProfile({
    String? displayName,
    String? dateOfBirth,
    String? gender,
    String? primaryLanguage,
    String? photoUrl,
    String? phoneNumber,
    String? location,
  }) async {
    try {
      final response = await ApiService.put('/auth/profile', {
        if (displayName != null) 'displayName': displayName,
        if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
        if (gender != null) 'gender': gender,
        if (primaryLanguage != null) 'primaryLanguage': primaryLanguage,
        if (photoUrl != null) 'photoUrl': photoUrl,
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        if (location != null) 'location': location,
      });

      if (response.success) {
        await refreshProfile();
        return AuthResult(
          success: true,
          message: response.message ?? 'Cập nhật hồ sơ thành công',
        );
      }

      return AuthResult(
        success: false,
        message: response.message ?? 'Không thể cập nhật hồ sơ',
      );
    } catch (e) {
      return AuthResult(success: false, message: 'Lỗi: $e');
    }
  }

  /// Confirm reset password with token
  Future<AuthResult> confirmResetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      final response = await ApiService.post('/auth/reset-password', {
        'token': token,
        'newPassword': newPassword,
      });

      if (response.success) {
        return AuthResult(
          success: true,
          message: response.message ?? 'Đặt lại mật khẩu thành công',
        );
      }

      return AuthResult(
        success: false,
        message: response.message ?? 'Không thể đặt lại mật khẩu',
      );
    } catch (e) {
      return AuthResult(success: false, message: 'Lỗi: $e');
    }
  }
}
