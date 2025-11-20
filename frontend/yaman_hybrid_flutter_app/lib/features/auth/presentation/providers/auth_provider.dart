import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:yaman_hybrid_flutter_app/core/services/biometric_service.dart';
import 'package:yaman_hybrid_flutter_app/core/services/local_auth_storage.dart';
import 'package:yaman_hybrid_flutter_app/core/api/repositories/user_repository.dart';
import 'package:yaman_hybrid_flutter_app/shared/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

/// حالة المصادقة
enum AuthState { initial, loading, authenticated, unauthenticated, error }

/// نموذج حالة المصادقة
class AuthStateData {
  final AuthState state;
  final String? username;
  final String? email;
  final String? fullName;
  final String? phone;
  final UserModel? user;
  final String? errorMessage;
  final bool isBiometricAvailable;
  final bool hasLocalSession;
  final bool isConnected;

  AuthStateData({
    required this.state,
    this.username,
    this.email,
    this.fullName,
    this.phone,
    this.user,
    this.errorMessage,
    this.isBiometricAvailable = false,
    this.hasLocalSession = false,
    this.isConnected = true,
  });

  AuthStateData copyWith({
    AuthState? state,
    String? username,
    String? email,
    String? fullName,
    String? phone,
    UserModel? user,
    String? errorMessage,
    bool? isBiometricAvailable,
    bool? hasLocalSession,
    bool? isConnected,
  }) {
    return AuthStateData(
      state: state ?? this.state,
      username: username ?? this.username,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      user: user ?? this.user,
      errorMessage: errorMessage,
      isBiometricAvailable: isBiometricAvailable ?? this.isBiometricAvailable,
      hasLocalSession: hasLocalSession ?? this.hasLocalSession,
      isConnected: isConnected ?? this.isConnected,
    );
  }
}

/// Provider لـ AuthRepository
final authRepositoryProvider = FutureProvider<AuthRepository>((ref) async {
  final dio = Dio();
  final prefs = await SharedPreferences.getInstance();

  return AuthRepository(UserRepository(dio, prefs), prefs);
});

/// Provider للـ SharedPreferences - NOT USED (use repository_providers version instead)
/// This prevents type casting errors with AsyncValue
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((
  ref,
) async {
  try {
    return await SharedPreferences.getInstance();
  } catch (e) {
    throw Exception('Failed to initialize SharedPreferences: $e');
  }
});

/// Provider للحالة الأولية - استخدام آمن للـ AsyncValue
final authStateProvider = StateNotifierProvider<AuthNotifier, AuthStateData>((
  ref,
) {
  // Create a synchronous AuthNotifier to avoid AsyncValue type casting issues
  // SharedPreferences will be loaded asynchronously within _initializeAsync
  final dio = Dio();

  return AuthNotifier._createSync(dio);
});

/// Notifier لإدارة حالة المصادقة
class AuthNotifier extends StateNotifier<AuthStateData> {
  final AuthRepository _authRepository;
  final _biometricService = BiometricService();
  final _localStorage = LocalAuthStorage();

  AuthNotifier(this._authRepository)
    : super(AuthStateData(state: AuthState.initial)) {
    _initializeAsync();
  }

  /// Synchronous factory method to avoid AsyncValue type casting issues
  static AuthNotifier _createSync(Dio dio) {
    // Create with temporary repository - will be loaded asynchronously
    final tempRepository = AuthRepository(UserRepository(dio, null), null);
    return AuthNotifier(tempRepository);
  }

  /// تهيئة الخدمات بشكل غير متزامن
  Future<void> _initializeAsync() async {
    try {
      // تهيئة التخزين المحلي
      await _localStorage.initialize();

      // التحقق من توفر البصمات
      final biometricAvailable = await _biometricService.canCheckBiometrics();

      // التحقق من الجلسة المحفوظة
      final hasSession = await _localStorage.hasLocalSession();
      final cachedUsername = await _localStorage.getCachedUsername();

      // التحقق من وجود توكن محفوظ
      try {
        final hasActiveSession = await _authRepository.hasActiveSession();
        state = state.copyWith(
          isBiometricAvailable: biometricAvailable,
          hasLocalSession: hasSession || hasActiveSession,
          username: cachedUsername,
          state: hasActiveSession
              ? AuthState.authenticated
              : AuthState.unauthenticated,
        );
      } catch (e) {
        // If repository check fails, just update basic state
        state = state.copyWith(
          isBiometricAvailable: biometricAvailable,
          hasLocalSession: hasSession,
          username: cachedUsername,
          state: AuthState.unauthenticated,
        );
      }
    } catch (e) {
      debugPrint('❌ خطأ في التهيئة: $e');
    }
  }

  /// تسجيل دخول عادي
  Future<bool> login({
    required String username,
    required String password,
    required bool rememberMe,
  }) async {
    state = state.copyWith(state: AuthState.loading);

    try {
      // استدعاء API الحقيقي
      final response = await _authRepository.login(
        username: username,
        password: password,
      );

      // حفظ الجلسة محلياً إذا كان "تذكرني" مفعلاً
      if (rememberMe) {
        final sessionData = LocalSessionData(
          username: response.user.username,
          password: '', // لا نحفظ الكلمة المرورية لأسباب أمان
          email: response.user.email,
          userId: response.user.id.toString(),
          authToken: response.accessToken,
          lastLoginTime: DateTime.now(),
          useBiometric: false,
        );
        await _localStorage.saveSessionData(sessionData);
      }

      state = state.copyWith(
        state: AuthState.authenticated,
        username: response.user.username,
        email: response.user.email,
        fullName: response.user.fullName,
        phone: response.user.phone,
        user: response.user,
        errorMessage: null,
      );

      return true;
    } on AuthException catch (e) {
      state = state.copyWith(state: AuthState.error, errorMessage: e.message);
      debugPrint('❌ خطأ تسجيل الدخول: ${e.message}');
      return false;
    } catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: 'فشل تسجيل الدخول: $e',
      );
      debugPrint('❌ خطأ غير متوقع: $e');
      return false;
    }
  }

  /// تسجيل مستخدم جديد
  Future<bool> register(RegisterRequest request) async {
    state = state.copyWith(state: AuthState.loading);

    try {
      // استدعاء API التسجيل
      final response = await _authRepository.register(request);

      // حفظ الجلسة محلياً تلقائياً بعد التسجيل
      final sessionData = LocalSessionData(
        username: response.user.username,
        password: '', // لا نحفظ الكلمة المرورية
        email: response.user.email,
        userId: response.user.id.toString(),
        authToken: response.accessToken,
        lastLoginTime: DateTime.now(),
        useBiometric: false,
      );
      await _localStorage.saveSessionData(sessionData);

      state = state.copyWith(
        state: AuthState.authenticated,
        username: response.user.username,
        email: response.user.email,
        fullName: response.user.fullName,
        phone: response.user.phone,
        user: response.user,
        errorMessage: null,
      );

      return true;
    } on AuthException catch (e) {
      state = state.copyWith(state: AuthState.error, errorMessage: e.message);
      debugPrint('❌ خطأ التسجيل: ${e.message}');
      return false;
    } catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: 'فشل التسجيل: $e',
      );
      debugPrint('❌ خطأ غير متوقع: $e');
      return false;
    }
  }

  /// تسجيل دخول بالبصمة
  Future<bool> loginWithBiometric() async {
    state = state.copyWith(state: AuthState.loading);

    try {
      // التحقق من وجود جلسة
      final sessionData = await _localStorage.getSessionData();
      if (sessionData == null) {
        throw Exception('لا توجد جلسة محفوظة');
      }

      // المصادقة البيومترية
      final authenticated = await _biometricService.authenticate(
        localizedReason: 'يرجى استخدام البصمة لتسجيل الدخول',
      );

      if (authenticated) {
        // تحديث آخر وقت دخول
        await _localStorage.updateLastLoginTime();

        state = state.copyWith(
          state: AuthState.authenticated,
          username: sessionData.username,
          email: sessionData.email,
          errorMessage: null,
        );

        return true;
      }

      state = state.copyWith(
        state: AuthState.error,
        errorMessage: 'فشلت المصادقة البيومترية',
      );
      return false;
    } on BiometricUserCanceledException {
      state = state.copyWith(
        state: AuthState.unauthenticated,
        errorMessage: 'تم إلغاء المصادقة',
      );
      return false;
    } on BiometricLockedException catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: e.toString(),
      );
      return false;
    } on BiometricNotEnrolledException catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: e.toString(),
      );
      return false;
    } on BiometricNotAvailableException catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: e.toString(),
      );
      return false;
    } catch (e) {
      state = state.copyWith(state: AuthState.error, errorMessage: 'خطأ: $e');
      return false;
    }
  }

  /// تسجيل دخول أوفلاين
  Future<bool> loginOffline() async {
    state = state.copyWith(state: AuthState.loading);

    try {
      final sessionData = await _localStorage.getSessionData();
      if (sessionData == null) {
        throw Exception('لا توجد جلسة محفوظة للدخول الأوفلاين');
      }

      // التحقق من صلاحية الجلسة
      final isValid = await _localStorage.isSessionValid();
      if (!isValid) {
        await _localStorage.clearSessionData();
        throw Exception('انتهت صلاحية الجلسة');
      }

      // تحديث آخر وقت دخول
      await _localStorage.updateLastLoginTime();

      state = state.copyWith(
        state: AuthState.authenticated,
        username: sessionData.username,
        errorMessage: null,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        state: AuthState.error,
        errorMessage: 'فشل الدخول الأوفلاين: $e',
      );
      return false;
    }
  }

  /// تسجيل خروج
  Future<void> logout() async {
    try {
      // استدعاء API logout
      await _authRepository.logout();

      // حذف البيانات المحلية
      await _localStorage.clearSessionData();

      state = state.copyWith(
        state: AuthState.unauthenticated,
        username: null,
        email: null,
        fullName: null,
        phone: null,
        user: null,
        errorMessage: null,
      );
    } catch (e) {
      debugPrint('❌ خطأ في تسجيل الخروج: $e');
      // حذف البيانات المحلية حتى لو فشل الـ API
      state = state.copyWith(state: AuthState.unauthenticated);
    }
  }

  /// تحديث حالة الاتصال
  void updateConnectivityStatus(bool isConnected) {
    state = state.copyWith(isConnected: isConnected);
  }

  /// الحصول على نوع البصمة بصيغة إنسانية
  Future<String> getBiometricTypeName() async {
    return await _biometricService.getBiometricTypeName();
  }

  /// تفعيل/تعطيل البصمة
  Future<void> toggleBiometric(bool enabled) async {
    try {
      await _localStorage.setUseBiometric(enabled);
    } catch (e) {
      debugPrint('❌ خطأ في تحديث إعدادات البصمة: $e');
    }
  }

  /// الحصول على معلومات الجلسة الآمنة
  Future<Map<String, dynamic>?> getSessionInfo() async {
    return await _localStorage.getLastSessionInfo();
  }
}

/// Providers مساعدة
final biometricTypeNameProvider = FutureProvider<String>((ref) async {
  final auth = ref.watch(authStateProvider);
  if (auth.isBiometricAvailable) {
    final authNotifier = ref.read(authStateProvider.notifier);
    return await authNotifier.getBiometricTypeName();
  }
  return 'غير متوفر';
});

final sessionInfoProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final authNotifier = ref.read(authStateProvider.notifier);
  return await authNotifier.getSessionInfo();
});
