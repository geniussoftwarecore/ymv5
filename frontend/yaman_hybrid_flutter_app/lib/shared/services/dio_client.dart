import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dio Client Provider
final dioClientProvider = Provider<Dio>((ref) {
  return DioClient.instance;
});

/// Dio Client Singleton
class DioClient {
  static late Dio _instance;

  static Dio get instance {
    _initializeIfNeeded();
    return _instance;
  }

  static void _initializeIfNeeded() {
    if (!_isInitialized()) {
      _instance = Dio(_getBaseOptions());
      _setupInterceptors();
    }
  }

  static bool _isInitialized() {
    try {
      _instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  static BaseOptions _getBaseOptions() {
    return BaseOptions(
      baseUrl: 'http://localhost:8001', // Update with your API base URL
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    );
  }

  static void _setupInterceptors() {
    // Add request interceptor
    _instance.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token if available
          final token = await _getAuthToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          if (kDebugMode) {
            print('🚀 [Request] ${options.method} ${options.path}');
            print('   Data: ${options.data}');
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print(
              '✅ [Response] ${response.statusCode} ${response.requestOptions.path}',
            );
          }
          return handler.next(response);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            print(
              '❌ [Error] ${error.requestOptions.method} ${error.requestOptions.path}',
            );
            print('   Status: ${error.response?.statusCode}');
            print('   Message: ${error.message}');
          }
          return handler.next(error);
        },
      ),
    );
  }

  static Future<String?> _getAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null && token.isNotEmpty) {
        return token;
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('❌ [Auth Token] Error retrieving auth token: $e');
      }
      return null;
    }
  }

  // Static method to initialize with custom base URL
  static void setBaseUrl(String baseUrl) {
    _instance.options.baseUrl = baseUrl;
  }

  // Static method to set auth token
  static void setAuthToken(String token) {
    _instance.options.headers['Authorization'] = 'Bearer $token';
  }

  // Static method to clear auth token
  static void clearAuthToken() {
    _instance.options.headers.remove('Authorization');
  }
}
