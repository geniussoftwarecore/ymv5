import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaman_hybrid_flutter_app/core/api/repositories/user_repository.dart';
import 'package:yaman_hybrid_flutter_app/shared/models/user_model.dart';

/// نموذج بيانات تسجيل المستخدم الجديد
class RegisterRequest {
  final String username;
  final String email;
  final String password;
  final String fullName;
  final String phone;

  RegisterRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.fullName,
    required this.phone,
  });

  Map<String, dynamic> toJson() => {
    'username': username,
    'email': email,
    'password': password,
    'full_name': fullName,
    'phone': phone,
  };
}

/// Auth Repository - يتعامل مع جميع عمليات المصادقة
class AuthRepository {
  final UserRepository _userRepository;
  final SharedPreferences? _prefs;

  AuthRepository(this._userRepository, this._prefs);

  /// تسجيل دخول المستخدم
  Future<TokenResponse> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _userRepository.login(username, password);

      // حفظ البيانات محلياً
      await _saveTokenData(response);
      await _saveUserData(response.user);

      return response;
    } catch (e) {
      throw AuthException(message: _parseErrorMessage(e), originalError: e);
    }
  }

  /// تسجيل مستخدم جديد
  Future<TokenResponse> register(RegisterRequest request) async {
    try {
      final response = await _userRepository.register(request.toJson());

      // حفظ البيانات محلياً
      await _saveTokenData(response);
      await _saveUserData(response.user);

      return response;
    } catch (e) {
      throw AuthException(message: _parseErrorMessage(e), originalError: e);
    }
  }

  /// التحقق من توفر اسم المستخدم
  Future<bool> isUsernameAvailable(String username) async {
    try {
      // يمكن إضافة endpoint للتحقق من توفر اسم المستخدم
      // في الوقت الحالي نعتبره متوفر دائماً
      return true;
    } catch (e) {
      throw AuthException(message: _parseErrorMessage(e), originalError: e);
    }
  }

  /// التحقق من توفر البريد الإلكتروني
  Future<bool> isEmailAvailable(String email) async {
    try {
      // يمكن إضافة endpoint للتحقق من توفر البريد
      // في الوقت الحالي نعتبره متوفر دائماً
      return true;
    } catch (e) {
      throw AuthException(message: _parseErrorMessage(e), originalError: e);
    }
  }

  /// تحديث التوكن
  Future<TokenResponse> refreshAccessToken() async {
    try {
      final response = await _userRepository.refreshToken();

      // تحديث التوكن المحفوظ
      if (_prefs != null) {
        await _prefs.setString('access_token', response.accessToken);
      }

      return response;
    } catch (e) {
      throw AuthException(message: _parseErrorMessage(e), originalError: e);
    }
  }

  /// تسجيل خروج
  Future<void> logout() async {
    try {
      await _userRepository.logout();

      // حذف البيانات المحفوظة
      await _clearAllData();
    } catch (e) {
      // على الرغم من الخطأ، نحذف البيانات المحلية
      await _clearAllData();
    }
  }

  /// الحصول على التوكن المحفوظ
  String? getStoredAccessToken() => _userRepository.getStoredToken();

  /// الحصول على بيانات المستخدم المحفوظة
  UserModel? getStoredUser() {
    if (_prefs == null) return null;

    final userJson = _prefs.getString('user_data');
    if (userJson == null) return null;

    try {
      // يمكن فك تشفير البيانات هنا إذا لزم الأمر
      return UserModel.fromJson(Map<String, dynamic>.from(userJson as Map));
    } catch (e) {
      return null;
    }
  }

  /// التحقق من وجود جلسة نشطة
  Future<bool> hasActiveSession() async {
    final token = getStoredAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// حفظ بيانات التوكن
  Future<void> _saveTokenData(TokenResponse response) async {
    if (_prefs == null) return;

    await _prefs.setString('access_token', response.accessToken);
    await _prefs.setString('refresh_token', response.refreshToken);
    await _prefs.setInt('token_expires_in', response.expiresIn);
    await _prefs.setString(
      'token_generated_at',
      DateTime.now().toIso8601String(),
    );
  }

  /// حفظ بيانات المستخدم
  Future<void> _saveUserData(UserModel user) async {
    if (_prefs == null) return;

    await _prefs.setString('user_id', user.id.toString());
    await _prefs.setString('user_username', user.username);
    await _prefs.setString('user_email', user.email);
    await _prefs.setString('user_full_name', user.fullName);
    if (user.phone case final phone?) {
      await _prefs.setString('user_phone', phone);
    }
  }

  /// حذف جميع البيانات المحفوظة
  Future<void> _clearAllData() async {
    if (_prefs == null) return;

    await _prefs.remove('access_token');
    await _prefs.remove('refresh_token');
    await _prefs.remove('token_expires_in');
    await _prefs.remove('token_generated_at');
    await _prefs.remove('user_id');
    await _prefs.remove('user_username');
    await _prefs.remove('user_email');
    await _prefs.remove('user_full_name');
    await _prefs.remove('user_phone');
    await _prefs.remove('user_data');
  }

  /// معالجة رسالة الخطأ
  String _parseErrorMessage(Object error) {
    final errorStr = error.toString();

    if (errorStr.contains('401')) {
      return 'البيانات غير صحيحة';
    } else if (errorStr.contains('400')) {
      return 'طلب غير صحيح';
    } else if (errorStr.contains('409')) {
      return 'المستخدم موجود بالفعل';
    } else if (errorStr.contains('404')) {
      return 'المستخدم غير موجود';
    } else if (errorStr.contains('timeout')) {
      return 'انتهت مهلة الاتصال';
    } else if (errorStr.contains('Connection refused')) {
      return 'فشل الاتصال بالخادم';
    }

    return 'خطأ غير متوقع';
  }
}

/// استثناء المصادقة المخصص
class AuthException implements Exception {
  final String message;
  final Object? originalError;

  AuthException({required this.message, this.originalError});

  @override
  String toString() => message;
}
