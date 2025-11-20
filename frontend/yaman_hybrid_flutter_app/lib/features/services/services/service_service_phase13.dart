// ============================================================================
// PHASE 13: Services Management System - Service Client
// HTTP client for API communication
// ============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/service_models_phase13.dart';
import '../../../core/api/api_constants.dart';

class ServiceService {
  // 🔧 UPDATED: Now uses configurable baseUrl from APIConstants
  // Change APIConstants.baseUrl in api_constants.dart for different environments
  late String baseUrl;
  final String token;
  late Dio _dio;

  ServiceService(this.token) {
    baseUrl = '${APIConstants.baseUrl}:8003/api/v1/services';
    _initializeDio();
  }

  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            print('🔵 REQUEST: ${options.method} ${options.path}');
            print('Headers: ${options.headers}');
            print('Data: ${options.data}');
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
            print('🔴 ERROR: ${error.message}');
            print('Status Code: ${error.response?.statusCode}');
            print('Response: ${error.response?.data}');
          }
          return handler.next(error);
        },
      ),
    );
  }

  // ========================================================================
  // CATEGORIES
  // ========================================================================

  Future<List<ServiceCategory>> getCategories() async {
    try {
      final response = await _dio.get('/categories');
      final categories = (response.data as List)
          .map((c) => ServiceCategory.fromJson(c))
          .toList();
      return categories;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<ServiceCategory> createCategory(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/categories', data: data);
      return ServiceCategory.fromJson(response.data);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<ServiceCategory> updateCategory(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.put('/categories/$id', data: data);
      return ServiceCategory.fromJson(response.data);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ========================================================================
  // SERVICES
  // ========================================================================

  Future<List<Service>> getServices({
    String? categoryId,
    bool? isActive,
    bool? isFeatured,
    double? minPrice,
    double? maxPrice,
    String? searchQuery,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final queryParams = {
        'skip': skip,
        'limit': limit,
        if (categoryId != null) 'category_id': categoryId,
        if (isActive != null) 'is_active': isActive,
        if (isFeatured != null) 'is_featured': isFeatured,
        if (minPrice != null) 'min_price': minPrice,
        if (maxPrice != null) 'max_price': maxPrice,
        if (searchQuery != null) 'search_query': searchQuery,
      };

      final response = await _dio.get('/', queryParameters: queryParams);
      final services = (response.data['services'] as List)
          .map((s) => Service.fromJson(s))
          .toList();
      return services;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<Service?> getServiceDetail(String serviceId) async {
    try {
      final response = await _dio.get('/$serviceId');
      return Service.fromJson(response.data);
    } catch (e) {
      _handleError(e);
      return null;
    }
  }

  Future<List<Service>> searchServices(String query) async {
    try {
      final response = await _dio.get(
        '/',
        queryParameters: {'search_query': query},
      );
      final services = (response.data['services'] as List)
          .map((s) => Service.fromJson(s))
          .toList();
      return services;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<Service> createService(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/', data: data);
      return Service.fromJson(response.data);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<Service> updateService(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('/$id', data: data);
      return Service.fromJson(response.data);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<void> deleteService(String id, {String? reason}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (reason != null) queryParams['reason'] = reason;

      await _dio.delete('/$id', queryParameters: queryParams);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<Service> toggleFeatured(String id) async {
    try {
      final response = await _dio.post('/$id/toggle-featured');
      return Service.fromJson(response.data);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ========================================================================
  // SERVICE IMAGES
  // ========================================================================

  Future<List<ServiceImage>> getServiceImages(String serviceId) async {
    try {
      final response = await _dio.get('/$serviceId/images');
      final images = (response.data as List)
          .map((i) => ServiceImage.fromJson(i))
          .toList();
      return images;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<ServiceImage> addServiceImage(Map<String, dynamic> data) async {
    try {
      final serviceId = data['service_id'];
      final imageData = {
        'image_url': data['image_url'],
        'image_base64': data['image_base64'],
        'alt_text_ar': data['alt_text_ar'],
        'alt_text_en': data['alt_text_en'],
        'is_primary': data['is_primary'] ?? false,
        'display_order': data['display_order'] ?? 0,
      };

      final response = await _dio.post('/$serviceId/images', data: imageData);
      return ServiceImage.fromJson(response.data);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<void> deleteImage(String imageId) async {
    try {
      await _dio.delete('/$imageId/images/$imageId');
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ========================================================================
  // VEHICLE COMPATIBILITY
  // ========================================================================

  Future<List<ServiceVehicleCompatibility>> getVehicleCompatibilities(
    String serviceId,
  ) async {
    try {
      final response = await _dio.get('/$serviceId/vehicle-compatibility');
      final compatibilities = (response.data as List)
          .map((c) => ServiceVehicleCompatibility.fromJson(c))
          .toList();
      return compatibilities;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<ServiceVehicleCompatibility> addVehicleCompatibility(
    Map<String, dynamic> data,
  ) async {
    try {
      final serviceId = data['service_id'];
      final compatibilityData = {
        'vehicle_type_id': data['vehicle_type_id'],
        'price_adjustment': data['price_adjustment'] ?? 0,
        'estimated_minutes_adjustment':
            data['estimated_minutes_adjustment'] ?? 0,
        'notes_ar': data['notes_ar'],
        'notes_en': data['notes_en'],
        'is_available': data['is_available'] ?? true,
      };

      final response = await _dio.post(
        '/$serviceId/vehicle-compatibility',
        data: compatibilityData,
      );
      return ServiceVehicleCompatibility.fromJson(response.data);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ========================================================================
  // ENGINEER SPECIALIZATIONS
  // ========================================================================

  Future<List<EngineerSpecialization>> getEngineerSpecializations(
    String engineerId,
  ) async {
    try {
      final response = await _dio.get('/engineers/$engineerId/specializations');
      final specializations = (response.data as List)
          .map((s) => EngineerSpecialization.fromJson(s))
          .toList();
      return specializations;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<EngineerSpecialization>> getAvailableEngineers(
    String serviceId,
  ) async {
    try {
      final response = await _dio.get('/$serviceId/available-engineers');
      final engineers = (response.data as List)
          .map((e) => EngineerSpecialization.fromJson(e))
          .toList();
      return engineers;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<EngineerSpecialization> assignEngineerSpecialization(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.post(
        '/engineers/specializations',
        data: data,
      );
      return EngineerSpecialization.fromJson(response.data);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ========================================================================
  // PRICING
  // ========================================================================

  Future<ServicePricingResponse> calculatePricing({
    required String serviceId,
    String? vehicleTypeId,
    int quantity = 1,
    String? discountCode,
    String userRole = 'customer',
  }) async {
    try {
      final request = {
        'service_id': serviceId,
        if (vehicleTypeId != null) 'vehicle_type_id': vehicleTypeId,
        'quantity': quantity,
        if (discountCode != null) 'discount_code': discountCode,
        'user_role': userRole,
      };

      final response = await _dio.post('/calculate-pricing', data: request);
      return ServicePricingResponse.fromJson(response.data);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<bool> validateDiscountCode(String code) async {
    try {
      final response = await _dio.post(
        '/discount-codes/validate',
        data: {'discount_code': code},
      );
      return response.data['is_valid'] ?? false;
    } catch (e) {
      _handleError(e);
      return false;
    }
  }

  // ========================================================================
  // DISCOUNT CODES
  // ========================================================================

  Future<List<DiscountCode>> getDiscountCodes() async {
    try {
      final response = await _dio.get('/discount-codes');
      final codes = (response.data as List)
          .map((c) => DiscountCode.fromJson(c))
          .toList();
      return codes;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<DiscountCode> createDiscountCode(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/discount-codes', data: data);
      return DiscountCode.fromJson(response.data);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ========================================================================
  // PRICING TIERS
  // ========================================================================

  Future<List<ServicePricingTier>> getPricingTiers(String serviceId) async {
    try {
      // Note: This endpoint might need to be added to the backend
      // For now, we'll return an empty list
      return [];
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ========================================================================
  // CHANGE LOGS
  // ========================================================================

  Future<List<Map<String, dynamic>>> getServiceLogs(String serviceId) async {
    try {
      final response = await _dio.get('/$serviceId/change-logs');
      return (response.data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ========================================================================
  // NOTIFICATIONS
  // ========================================================================

  Future<List<ServiceNotification>> getNotifications() async {
    try {
      final response = await _dio.get('/notifications');
      final notifications = (response.data as List)
          .map((n) => ServiceNotification.fromJson(n))
          .toList();
      return notifications;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _dio.post('/notifications/$notificationId/mark-read');
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ========================================================================
  // ANALYTICS
  // ========================================================================

  Future<Map<String, dynamic>> getAnalytics() async {
    try {
      final response = await _dio.get('/analytics/summary');
      return response.data;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ========================================================================
  // ERROR HANDLING
  // ========================================================================

  void _handleError(dynamic error) {
    String message = 'حدث خطأ غير معروف';

    if (error is DioException) {
      if (error.response != null) {
        final statusCode = error.response!.statusCode;
        final responseData = error.response!.data;

        message = _getErrorMessage(statusCode, responseData);
      } else if (error.type == DioExceptionType.connectionTimeout) {
        message = 'انتهت مهلة الاتصال - تحقق من الإنترنت';
      } else if (error.type == DioExceptionType.receiveTimeout) {
        message = 'انتهت مهلة استقبال البيانات';
      } else if (error.type == DioExceptionType.unknown) {
        message = 'خطأ في الاتصال';
      }
    }

    if (kDebugMode) {
      print('❌ Service Error: $message');
    }
  }

  String _getErrorMessage(int? statusCode, dynamic responseData) {
    switch (statusCode) {
      case 400:
        return responseData['detail'] ?? 'بيانات غير صحيحة';
      case 401:
        return 'لم تتم المصادقة - يرجى تسجيل الدخول';
      case 403:
        return 'ليس لديك صلاحيات كافية';
      case 404:
        return 'الخدمة غير موجودة';
      case 409:
        return 'الخدمة موجودة مسبقاً';
      case 500:
        return 'خطأ في الخادم';
      case 503:
        return 'الخدمة غير متاحة حالياً';
      default:
        return 'حدث خطأ: $statusCode';
    }
  }

  void dispose() {
    _dio.close();
  }
}
