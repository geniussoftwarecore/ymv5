// ============================================================================
// PHASE 14: Engineer Management HTTP Service
// Dio client for API communication with backend services
// ============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/engineer_models_phase14.dart' as models;

class EngineerService {
  late final Dio _dio;
  static const String _baseUrl = 'http://localhost:8001/api/v1';
  static const String _engineersEndpoint = '/engineers';

  EngineerService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        contentType: 'application/json',
      ),
    );

    _setupInterceptors();
  }

  // ============================================================================
  // INTERCEPTORS
  // ============================================================================

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            print('🔵 REQUEST: ${options.method} ${options.path}');
            print('📤 Data: ${options.data}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print(
              '🟢 RESPONSE: ${response.statusCode} ${response.requestOptions.path}',
            );
          }
          return handler.next(response);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            print('🔴 ERROR: ${error.type} ${error.message}');
          }
          return handler.next(error);
        },
      ),
    );
  }

  // ============================================================================
  // ERROR HANDLING
  // ============================================================================

  String _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'انتهاء المهلة الزمنية للاتصال';
        case DioExceptionType.sendTimeout:
          return 'انتهاء المهلة الزمنية للإرسال';
        case DioExceptionType.receiveTimeout:
          return 'انتهاء المهلة الزمنية للاستقبال';
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          if (statusCode == 401) {
            return 'غير مصرح - يرجى تسجيل الدخول';
          } else if (statusCode == 403) {
            return 'ممنوع - لا توجد صلاحيات كافية';
          } else if (statusCode == 404) {
            return 'لم يتم العثور على المورد';
          } else if (statusCode == 400) {
            return 'بيانات غير صحيحة';
          }
          return 'خطأ في السيرفر: $statusCode';
        case DioExceptionType.cancel:
          return 'تم إلغاء الطلب';
        default:
          return 'حدث خطأ غير متوقع: ${error.message}';
      }
    }
    return 'حدث خطأ: $error';
  }

  // ============================================================================
  // ENGINEER PROFILE ENDPOINTS
  // ============================================================================

  Future<List<models.EngineerProfile>> getAllEngineers({
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final response = await _dio.get(
        _engineersEndpoint,
        queryParameters: {'skip': skip, 'limit': limit},
      );
      final data = (response.data as Map<String, dynamic>)['data'] as List;
      return data
          .map(
            (e) => models.EngineerProfile.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<models.EngineerProfile> getEngineerById(int engineerId) async {
    try {
      final response = await _dio.get('$_engineersEndpoint/$engineerId');
      return models.EngineerProfile.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<models.EngineerProfile>> getTopEngineers({int limit = 10}) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/top-performers',
        queryParameters: {'limit': limit},
      );
      final data = response.data as List;
      return data
          .map(
            (e) => models.EngineerProfile.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<models.EngineerProfile>> getAvailableEngineers({
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/available',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      final data = (response.data as Map<String, dynamic>)['data'] as List;
      return data
          .map(
            (e) => models.EngineerProfile.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<models.EngineerProfile>> searchEngineers({
    String? specialization,
    String? expertiseLevel,
    bool? isAvailable,
    double? minRating,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/search',
        queryParameters: {
          if (specialization != null) 'specialization': specialization,
          if (expertiseLevel != null) 'expertise_level': expertiseLevel,
          if (isAvailable != null) 'is_available': isAvailable,
          if (minRating != null) 'min_rating': minRating,
          'skip': skip,
          'limit': limit,
        },
      );
      final data = (response.data as Map<String, dynamic>)['data'] as List;
      return data
          .map(
            (e) => models.EngineerProfile.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<bool> createEngineer({
    required String specialization,
    required String expertiseLevel,
    required int experienceYears,
    String? bioAr,
    String? bioEn,
    String? profilePictureUrl,
  }) async {
    try {
      await _dio.post(
        _engineersEndpoint,
        data: {
          'specialization': specialization,
          'expertise_level': expertiseLevel,
          'experience_years': experienceYears,
          'bio_ar': bioAr,
          'bio_en': bioEn,
          'profile_picture_url': profilePictureUrl,
        },
      );
      return true;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<bool> updateEngineer({
    required int engineerId,
    String? specialization,
    String? expertiseLevel,
    String? bioAr,
    String? bioEn,
    bool? isAvailable,
    int? experienceYears,
  }) async {
    try {
      await _dio.put(
        '$_engineersEndpoint/$engineerId',
        data: {
          if (specialization != null) 'specialization': specialization,
          if (expertiseLevel != null) 'expertise_level': expertiseLevel,
          if (bioAr != null) 'bio_ar': bioAr,
          if (bioEn != null) 'bio_en': bioEn,
          if (isAvailable != null) 'is_available': isAvailable,
          if (experienceYears != null) 'experience_years': experienceYears,
        },
      );
      return true;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<bool> deleteEngineer(int engineerId) async {
    try {
      await _dio.delete('$_engineersEndpoint/$engineerId');
      return true;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // ENGINEER SERVICES ENDPOINTS
  // ============================================================================

  Future<List<models.EngineerService>> getEngineerServices(
    int engineerId,
  ) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/services',
      );
      final data = response.data as List;
      return data
          .map(
            (e) => models.EngineerService.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<bool> assignService({
    required int engineerId,
    required int serviceId,
    required String proficiencyLevel,
  }) async {
    try {
      await _dio.post(
        '$_engineersEndpoint/services/assign',
        data: {
          'engineer_id': engineerId,
          'service_id': serviceId,
          'proficiency_level': proficiencyLevel,
        },
      );
      return true;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<bool> removeService({
    required int engineerId,
    required int serviceId,
  }) async {
    try {
      await _dio.delete('$_engineersEndpoint/$engineerId/services/$serviceId');
      return true;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // ENGINEER RATINGS ENDPOINTS
  // ============================================================================

  Future<List<models.EngineerRating>> getEngineerRatings(
    int engineerId, {
    int skip = 0,
    int limit = 50,
  }) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/ratings',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      final data = response.data as List;
      return data
          .map((e) => models.EngineerRating.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<double> getAverageRating(int engineerId) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/rating/average',
      );
      return (response.data as Map<String, dynamic>)['average_rating']
          .toDouble();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<bool> addRating({
    required int engineerId,
    required double rating,
    String? reviewAr,
    String? reviewEn,
  }) async {
    try {
      await _dio.post(
        '$_engineersEndpoint/$engineerId/ratings',
        data: {
          'engineer_id': engineerId,
          'rating': rating,
          'review_ar': reviewAr,
          'review_en': reviewEn,
        },
      );
      return true;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // ENGINEER PERFORMANCE ENDPOINTS
  // ============================================================================

  Future<models.EngineerPerformance> getPerformance(int engineerId) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/performance',
      );
      return models.EngineerPerformance.fromJson(
        response.data as Map<String, dynamic>,
      );
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<double> getPerformanceScore(int engineerId) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/performance/score',
      );
      return (response.data as Map<String, dynamic>)['performance_score']
          .toDouble();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // ENGINEER AVAILABILITY ENDPOINTS
  // ============================================================================

  Future<List<models.EngineerAvailability>> getAvailabilitySchedule(
    int engineerId,
  ) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/availability',
      );
      final data = response.data as List;
      return data
          .map(
            (e) =>
                models.EngineerAvailability.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<bool> isAvailableOnDay(int engineerId, String dayOfWeek) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/availability/day/$dayOfWeek',
      );
      return (response.data as Map<String, dynamic>)['is_available'] as bool;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<bool> setAvailability({
    required int engineerId,
    required String dayOfWeek,
    required String startTime,
    required String endTime,
    required bool isAvailable,
  }) async {
    try {
      await _dio.post(
        '$_engineersEndpoint/$engineerId/availability',
        data: {
          'day_of_week': dayOfWeek,
          'start_time': startTime,
          'end_time': endTime,
          'is_available': isAvailable,
        },
      );
      return true;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // ENGINEER TASKS ENDPOINTS
  // ============================================================================

  Future<List<models.EngineerTaskAssignment>> getEngineerTasks(
    int engineerId, {
    String? status,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/tasks',
        queryParameters: {
          if (status != null) 'status': status,
          'skip': skip,
          'limit': limit,
        },
      );
      final data = response.data as List;
      return data
          .map(
            (e) => models.EngineerTaskAssignment.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<models.EngineerTaskAssignment>> getPendingTasks(
    int engineerId,
  ) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/tasks/pending',
      );
      final data = response.data as List;
      return data
          .map(
            (e) => models.EngineerTaskAssignment.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<int> getCompletedTasksCount(int engineerId) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/tasks/completed-count',
      );
      return response.data['count'] as int;
    } catch (e) {
      _handleError(e);
      return 0;
    }
  }

  Future<bool> updateTaskStatus({
    required int taskId,
    required String status,
    String? notes,
    String? qualityFeedback,
  }) async {
    try {
      await _dio.put(
        '$_engineersEndpoint/tasks/$taskId/status',
        data: {
          'status': status,
          if (notes != null) 'notes': notes,
          if (qualityFeedback != null) 'quality_feedback': qualityFeedback,
        },
      );
      return true;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // ENGINEER NOTIFICATIONS ENDPOINTS
  // ============================================================================

  Future<List<models.EngineerNotification>> getNotifications(
    int engineerId,
  ) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/notifications',
      );
      final data = (response.data as Map<String, dynamic>)['data'] as List;
      return data
          .map(
            (e) =>
                models.EngineerNotification.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<bool> markNotificationAsRead(int notificationId) async {
    try {
      await _dio.post('$_engineersEndpoint/notifications/$notificationId/read');
      return true;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // ENGINEER CERTIFICATES ENDPOINTS
  // ============================================================================

  Future<List<models.EngineerCertificate>> getCertificates(
    int engineerId,
  ) async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/$engineerId/certificates',
      );
      final data = response.data as List;
      return data
          .map(
            (e) =>
                models.EngineerCertificate.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<bool> addCertificate({
    required int engineerId,
    required String certificateNameAr,
    required String certificateNameEn,
    required DateTime issueDate,
    DateTime? expiryDate,
    String? issuingAuthority,
    String? certificateNumber,
  }) async {
    try {
      await _dio.post(
        '$_engineersEndpoint/$engineerId/certificates',
        data: {
          'engineer_id': engineerId,
          'certificate_name_ar': certificateNameAr,
          'certificate_name_en': certificateNameEn,
          'issue_date': issueDate.toIso8601String(),
          if (expiryDate != null) 'expiry_date': expiryDate.toIso8601String(),
          if (issuingAuthority != null) 'issuing_authority': issuingAuthority,
          if (certificateNumber != null)
            'certificate_number': certificateNumber,
        },
      );
      return true;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // ANALYTICS ENDPOINTS
  // ============================================================================

  Future<Map<String, dynamic>> getStatistics() async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/analytics/statistics',
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getSpecializationStats() async {
    try {
      final response = await _dio.get(
        '$_engineersEndpoint/analytics/by-specialization',
      );
      return (response.data as List)
          .map((e) => e as Map<String, dynamic>)
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }
}

// ============================================================================
// End of Phase 14: Engineer Management Service
// ============================================================================
