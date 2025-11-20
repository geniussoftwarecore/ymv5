// خدمة الفحص - التعامل مع API
// Inspection Service - API Communication

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/inspection_models.dart';

class InspectionService {
  static const String baseUrl = 'http://inspection:8007/api/v1/inspections';
  late final Dio _dio;

  InspectionService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Accept-Language': 'ar-SA,ar;q=0.9,en;q=0.8',
        },
      ),
    );

    // إضافة Interceptor لـ Logging
    _dio.interceptors.add(LoggingInterceptor());
  }

  // =========================================================================
  // Inspection Types
  // =========================================================================

  /// الحصول على أنواع الفحص
  Future<List<InspectionType>> getInspectionTypes() async {
    try {
      final response = await _dio.get('/types');
      final data = response.data as List;
      return data
          .map((item) => InspectionType.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching inspection types: $e');
      rethrow;
    }
  }

  /// إنشاء نوع فحص جديد
  Future<InspectionType> createInspectionType(
    String code,
    String nameAr,
    String nameEn, {
    String? descriptionAr,
    String? descriptionEn,
    String? icon,
    String? colorCode,
  }) async {
    try {
      final response = await _dio.post(
        '/types',
        data: {
          'code': code,
          'name_ar': nameAr,
          'name_en': nameEn,
          'description_ar': descriptionAr,
          'description_en': descriptionEn,
          'icon': icon,
          'color_code': colorCode,
        },
      );
      return InspectionType.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error creating inspection type: $e');
      rethrow;
    }
  }

  // =========================================================================
  // Templates
  // =========================================================================

  /// الحصول على قوالب الفحص
  Future<List<InspectionTemplate>> getTemplatesByType(int typeId) async {
    try {
      final response = await _dio.get(
        '/templates',
        queryParameters: {'inspection_type_id': typeId},
      );
      final data = response.data as List;
      return data
          .map(
            (item) => InspectionTemplate.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      debugPrint('Error fetching templates: $e');
      rethrow;
    }
  }

  // =========================================================================
  // Inspections
  // =========================================================================

  /// إنشاء فحص جديد
  Future<Inspection> createInspection(
    int typeId,
    int customerId,
    int vehicleId, {
    int? templateId,
    int priorityLevel = 1,
    String? internalNotes,
    String? customerNotes,
    double? estimatedCost,
    int? estimatedDurationHours,
  }) async {
    try {
      final response = await _dio.post(
        '',
        data: {
          'inspection_type_id': typeId,
          'template_id': templateId,
          'customer_id': customerId,
          'vehicle_id': vehicleId,
          'priority_level': priorityLevel,
          'estimated_cost': estimatedCost,
          'estimated_duration_hours': estimatedDurationHours,
          'internal_notes': internalNotes,
          'customer_notes': customerNotes,
        },
      );
      return Inspection.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error creating inspection: $e');
      rethrow;
    }
  }

  /// قائمة الفحوصات
  Future<(List<Inspection>, int)> listInspections({
    String? status,
    int? customerId,
    int skip = 0,
    int limit = 50,
  }) async {
    try {
      final queryParams = <String, dynamic>{'skip': skip, 'limit': limit};

      if (status != null) queryParams['status'] = status;
      if (customerId != null) queryParams['customer_id'] = customerId;

      final response = await _dio.get('', queryParameters: queryParams);
      final data = response.data as Map<String, dynamic>;

      final items = (data['items'] as List)
          .map((item) => Inspection.fromJson(item as Map<String, dynamic>))
          .toList();
      final total = data['total'] as int;

      return (items, total);
    } catch (e) {
      debugPrint('Error listing inspections: $e');
      rethrow;
    }
  }

  /// الحصول على تفاصيل فحص
  Future<Inspection> getInspection(int inspectionId) async {
    try {
      final response = await _dio.get('/$inspectionId');
      return Inspection.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error fetching inspection: $e');
      rethrow;
    }
  }

  /// تحديث الفحص
  Future<Inspection> updateInspection(
    int inspectionId,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.put('/$inspectionId', data: data);
      return Inspection.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error updating inspection: $e');
      rethrow;
    }
  }

  /// إكمال الفحص
  Future<Inspection> completeInspection(
    int inspectionId,
    CompleteInspectionRequest request,
  ) async {
    try {
      final response = await _dio.post(
        '/$inspectionId/complete',
        data: request.toJson(),
      );
      return Inspection.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error completing inspection: $e');
      rethrow;
    }
  }

  /// نقل الفحص للمبيعات
  Future<Inspection> transferToSales(int inspectionId, [String? reason]) async {
    try {
      final response = await _dio.post(
        '/$inspectionId/transfer-to-sales',
        data: {'reason': reason},
      );
      return Inspection.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error transferring inspection: $e');
      rethrow;
    }
  }

  // =========================================================================
  // Problems
  // =========================================================================

  /// إضافة مشكلة
  Future<InspectionProblem> addProblem(
    int inspectionId, {
    required int categoryId,
    required String titleAr,
    required String titleEn,
    String? descriptionAr,
    String? descriptionEn,
    String severity = 'low',
    double? repairCost,
    int? estimatedRepairTime,
  }) async {
    try {
      final response = await _dio.post(
        '/$inspectionId/problems',
        data: {
          'problem_category_id': categoryId,
          'title_ar': titleAr,
          'title_en': titleEn,
          'description_ar': descriptionAr,
          'description_en': descriptionEn,
          'severity': severity,
          'repair_cost': repairCost,
          'estimated_repair_time': estimatedRepairTime,
        },
      );
      return InspectionProblem.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error adding problem: $e');
      rethrow;
    }
  }

  /// الحصول على مشاكل الفحص
  Future<List<InspectionProblem>> getProblems(int inspectionId) async {
    try {
      final response = await _dio.get('/$inspectionId/problems');
      final data = response.data as List;
      return data
          .map(
            (item) => InspectionProblem.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      debugPrint('Error fetching problems: $e');
      rethrow;
    }
  }

  // =========================================================================
  // Recommended Services
  // =========================================================================

  /// إضافة خدمة مقترحة
  Future<RecommendedService> addRecommendedService(
    int inspectionId, {
    required int serviceId,
    required int quantity,
    required double unitPrice,
    int priority = 1,
    String urgency = 'normal',
    String? notesAr,
    String? notesEn,
  }) async {
    try {
      final response = await _dio.post(
        '/$inspectionId/recommended-services',
        data: {
          'service_id': serviceId,
          'quantity': quantity,
          'unit_price': unitPrice,
          'priority': priority,
          'urgency': urgency,
          'notes_ar': notesAr,
          'notes_en': notesEn,
        },
      );
      return RecommendedService.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error adding recommended service: $e');
      rethrow;
    }
  }

  /// الحصول على الخدمات المقترحة
  Future<List<RecommendedService>> getRecommendedServices(
    int inspectionId,
  ) async {
    try {
      final response = await _dio.get('/$inspectionId/recommended-services');
      final data = response.data as List;
      return data
          .map(
            (item) => RecommendedService.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      debugPrint('Error fetching recommended services: $e');
      rethrow;
    }
  }

  // =========================================================================
  // Attachments
  // =========================================================================

  /// رفع مرفق
  Future<Attachment> uploadAttachment(
    int inspectionId,
    String filePath, {
    required String uploadCategory,
    String? descriptionAr,
    String? descriptionEn,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        'upload_category': uploadCategory,
        'description_ar': descriptionAr,
        'description_en': descriptionEn,
      });

      final response = await _dio.post(
        '/$inspectionId/attachments',
        data: formData,
      );
      return Attachment.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error uploading attachment: $e');
      rethrow;
    }
  }

  /// الحصول على المرفقات
  Future<List<Attachment>> getAttachments(int inspectionId) async {
    try {
      final response = await _dio.get('/$inspectionId/attachments');
      final data = response.data as List;
      return data
          .map((item) => Attachment.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching attachments: $e');
      rethrow;
    }
  }

  // =========================================================================
  // Ratings
  // =========================================================================

  /// إضافة تقييم
  Future<InspectionRating> addRating(
    int inspectionId,
    CreateRatingRequest request,
  ) async {
    try {
      final response = await _dio.post(
        '/$inspectionId/ratings',
        data: request.toJson(),
      );
      return InspectionRating.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error adding rating: $e');
      rethrow;
    }
  }

  /// الحصول على التقييمات
  Future<List<InspectionRating>> getRatings(int inspectionId) async {
    try {
      final response = await _dio.get('/$inspectionId/ratings');
      final data = response.data as List;
      return data
          .map(
            (item) => InspectionRating.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      debugPrint('Error fetching ratings: $e');
      rethrow;
    }
  }

  // =========================================================================
  // Statistics
  // =========================================================================

  /// إحصائيات المهندس
  Future<InspectorStats> getInspectorStats() async {
    try {
      final response = await _dio.get('/statistics/inspector/me');
      return InspectorStats.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('Error fetching inspector stats: $e');
      rethrow;
    }
  }

  // =========================================================================
  // History
  // =========================================================================

  /// الحصول على سجل الفحص
  Future<List<InspectionHistory>> getInspectionHistory(int inspectionId) async {
    try {
      final response = await _dio.get('/$inspectionId/history');
      final data = response.data as List;
      return data
          .map(
            (item) => InspectionHistory.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      debugPrint('Error fetching inspection history: $e');
      rethrow;
    }
  }
}

// =========================================================================
// Logging Interceptor
// =========================================================================

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('📤 [API REQUEST] ${options.method} ${options.path}');
    debugPrint('📋 Headers: ${options.headers}');
    if (options.data != null) {
      debugPrint('📦 Data: ${options.data}');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint(
      '📥 [API RESPONSE] ${response.statusCode} ${response.requestOptions.path}',
    );
    debugPrint('📄 Body: ${response.data}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint(
      '❌ [API ERROR] ${err.response?.statusCode} ${err.requestOptions.path}',
    );
    debugPrint('⚠️ Error: ${err.message}');
    debugPrint('📄 Response: ${err.response?.data}');
    super.onError(err, handler);
  }
}
