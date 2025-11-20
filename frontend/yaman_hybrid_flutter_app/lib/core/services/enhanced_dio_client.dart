// ============================================================================
// Enhanced Dio Client - Phase 19
// Dio محسّن مع معالجة الأخطاء والـ Retry و Logging
// ============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../error/app_exception.dart';
import 'retry_handler.dart';

/// Enhanced Dio Client
class EnhancedDioClient {
  late Dio _dio;
  final String baseUrl;
  final String? authToken;
  final RetryConfig retryConfig;

  EnhancedDioClient({
    required this.baseUrl,
    this.authToken,
    this.retryConfig = const RetryConfig(),
    Duration connectTimeout = const Duration(seconds: 15),
    Duration receiveTimeout = const Duration(seconds: 15),
  }) {
    _initializeDio(connectTimeout, receiveTimeout);
  }

  void _initializeDio(Duration connectTimeout, Duration receiveTimeout) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Accept-Language': 'ar,en',
          if (authToken != null) 'Authorization': 'Bearer $authToken',
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.add(_LoggingInterceptor());
    _dio.interceptors.add(_ErrorHandlingInterceptor());
  }

  /// Update auth token
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Clear auth token
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  /// GET request مع retry
  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    RetryConfig? customRetryConfig,
  }) async {
    return _executeWithRetry<T>(
      () => _dio.get(path, queryParameters: queryParameters, options: options),
      customRetryConfig,
    );
  }

  /// POST request مع retry
  Future<T> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    RetryConfig? customRetryConfig,
  }) async {
    return _executeWithRetry<T>(
      () => _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      customRetryConfig,
    );
  }

  /// PUT request مع retry
  Future<T> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    RetryConfig? customRetryConfig,
  }) async {
    return _executeWithRetry<T>(
      () => _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      customRetryConfig,
    );
  }

  /// PATCH request مع retry
  Future<T> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    RetryConfig? customRetryConfig,
  }) async {
    return _executeWithRetry<T>(
      () => _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      customRetryConfig,
    );
  }

  /// DELETE request مع retry
  Future<T> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    RetryConfig? customRetryConfig,
  }) async {
    return _executeWithRetry<T>(
      () => _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
      customRetryConfig,
    );
  }

  /// تنفيذ مع إعادة محاولة
  Future<T> _executeWithRetry<T>(
    Future<Response> Function() request,
    RetryConfig? customRetryConfig,
  ) async {
    final config = customRetryConfig ?? retryConfig;
    final handler = RetryHandlerNotifier(config);
    int lastAttemptCount = 0;

    try {
      final response = await handler.execute(
        () => request(),
        onRetry: (attempt) {
          lastAttemptCount = attempt;
          if (kDebugMode) {
            print('🔄 Retrying request... (Attempt $attempt)');
          }
        },
        onFailed: (error) {
          if (kDebugMode) {
            print('❌ Request failed after $lastAttemptCount attempts: $error');
          }
        },
      );

      return response.data as T;
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException.fromException(e);
    }
  }

  /// إغلاق Dio
  void close() {
    _dio.close();
  }
}

// ============================================================================
// INTERCEPTORS
// ============================================================================

class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      print('➡️  REQUEST: ${options.method} ${options.path}');
      print('   Headers: ${options.headers}');
      if (options.data != null) {
        print('   Data: ${options.data}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      print(
        '⬅️  RESPONSE: ${response.statusCode} ${response.requestOptions.path}',
      );
      if (kDebugMode && response.data is! String) {
        print('   Data: ${response.data}');
      }
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      print('❌ ERROR: ${err.type} - ${err.message}');
      if (err.response != null) {
        print('   Status: ${err.response?.statusCode}');
        print('   Data: ${err.response?.data}');
      }
    }
    handler.next(err);
  }
}

class _ErrorHandlingInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // تحويل DioException إلى AppException
    // Conversion happens in the retry handler
    handler.reject(err);
  }
}

// ============================================================================
// RIVERPOD PROVIDER
// ============================================================================

final enhancedDioProvider = Provider<EnhancedDioClient>((ref) {
  return EnhancedDioClient(
    baseUrl: 'http://localhost:8001',
    retryConfig: RetryConfig.defaultConfig,
  );
});

/// Factory for creating dio client with custom config
class DioClientFactory {
  static EnhancedDioClient create({
    required String baseUrl,
    String? authToken,
    RetryConfig retryConfig = const RetryConfig(),
    Duration connectTimeout = const Duration(seconds: 15),
    Duration receiveTimeout = const Duration(seconds: 15),
  }) {
    return EnhancedDioClient(
      baseUrl: baseUrl,
      authToken: authToken,
      retryConfig: retryConfig,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
    );
  }

  /// Create for specific service
  static EnhancedDioClient createForService(
    String serviceName, {
    String? authToken,
    RetryConfig retryConfig = const RetryConfig(),
  }) {
    final ports = {
      'auth': 8001,
      'catalog': 8002,
      'workorder': 8003,
      'chat': 8004,
      'ai': 8005,
      'reporting': 8006,
      'inspection': 8007,
      'quotes': 8008,
      'guidance': 8009,
    };

    final port = ports[serviceName] ?? 8001;
    final baseUrl = 'http://localhost:$port';

    return create(
      baseUrl: baseUrl,
      authToken: authToken,
      retryConfig: retryConfig,
    );
  }
}
