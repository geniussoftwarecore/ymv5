// ============================================================================
// PHASE 18: Digital Guidance - HTTP Service Layer
// Dio-based API communication with error handling and validation
// ============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/guidance_models_phase18.dart';

class GuidanceService {
  late final Dio _dio;
  final String baseUrl;

  GuidanceService({this.baseUrl = 'http://localhost:8001'}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Accept-Language': 'ar', 'Content-Type': 'application/json'},
      ),
    );

    // Add logging interceptor
    _dio.interceptors.add(LoggingInterceptor());
  }

  /// Set authentication token
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Clear authentication token
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  // ============================================================================
  // GUIDANCE INSTRUCTION OPERATIONS
  // ============================================================================

  /// Create new guidance instruction
  Future<GuidanceInstruction> createGuidance(
    String title,
    String? description,
    String instructionType,
    String priority,
    int? workOrderId,
    int? inspectionId,
    List<String> targetRoles,
    int? durationMinutes,
    bool isRequired,
    List<Map<String, dynamic>> steps,
  ) async {
    try {
      final response = await _dio.post(
        '/api/v1/guidance/instructions',
        data: {
          'title': title,
          'description': description,
          'instruction_type': instructionType,
          'priority': priority,
          'work_order_id': workOrderId,
          'inspection_id': inspectionId,
          'target_roles': targetRoles,
          'duration_minutes': durationMinutes,
          'is_required': isRequired,
          'steps': steps,
        },
      );
      return GuidanceInstruction.fromJson(response.data);
    } catch (e) {
      _handleError(e, 'Failed to create guidance');
      rethrow;
    }
  }

  /// Get guidance by ID
  Future<GuidanceInstruction> getGuidance(int guidanceId) async {
    try {
      final response = await _dio.get(
        '/api/v1/guidance/instructions/$guidanceId',
      );
      return GuidanceInstruction.fromJson(response.data);
    } catch (e) {
      _handleError(e, 'Failed to fetch guidance');
      rethrow;
    }
  }

  /// Get guidance by work order
  Future<List<GuidanceInstruction>> getGuidanceByWorkOrder(
    int workOrderId, {
    int skip = 0,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/guidance/instructions/work-order/$workOrderId',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      final data = response.data as Map<String, dynamic>;
      final list = data['data'] as List;
      return list.map((e) => GuidanceInstruction.fromJson(e)).toList();
    } catch (e) {
      _handleError(e, 'Failed to fetch guidance by work order');
      rethrow;
    }
  }

  /// Get guidance by inspection
  Future<List<GuidanceInstruction>> getGuidanceByInspection(
    int inspectionId, {
    int skip = 0,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/guidance/instructions/inspection/$inspectionId',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      final data = response.data as Map<String, dynamic>;
      final list = data['data'] as List;
      return list.map((e) => GuidanceInstruction.fromJson(e)).toList();
    } catch (e) {
      _handleError(e, 'Failed to fetch guidance by inspection');
      rethrow;
    }
  }

  /// Update guidance instruction
  Future<GuidanceInstruction> updateGuidance(
    int guidanceId,
    String? title,
    String? description,
    String? priority,
    List<String>? targetRoles,
    int? durationMinutes,
    bool? isRequired,
  ) async {
    try {
      final response = await _dio.patch(
        '/api/v1/guidance/instructions/$guidanceId',
        data: {
          'title': title,
          'description': description,
          'priority': priority,
          'target_roles': targetRoles,
          'duration_minutes': durationMinutes,
          'is_required': isRequired,
        },
      );
      return GuidanceInstruction.fromJson(response.data);
    } catch (e) {
      _handleError(e, 'Failed to update guidance');
      rethrow;
    }
  }

  /// Archive guidance
  Future<void> archiveGuidance(int guidanceId) async {
    try {
      await _dio.post('/api/v1/guidance/instructions/$guidanceId/archive');
    } catch (e) {
      _handleError(e, 'Failed to archive guidance');
      rethrow;
    }
  }

  /// Search guidance
  Future<List<GuidanceInstruction>> searchGuidance(
    String query, {
    String? priority,
    String? instructionType,
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/guidance/instructions/search',
        queryParameters: {
          'query': query,
          'priority': priority,
          'instruction_type': instructionType,
          'skip': skip,
          'limit': limit,
        },
      );
      final data = response.data as Map<String, dynamic>;
      final list = data['data'] as List;
      return list.map((e) => GuidanceInstruction.fromJson(e)).toList();
    } catch (e) {
      _handleError(e, 'Failed to search guidance');
      rethrow;
    }
  }

  // ============================================================================
  // GUIDANCE SESSION OPERATIONS
  // ============================================================================

  /// Assign guidance to user
  Future<GuidanceSession> assignGuidance(
    int guidanceId,
    int assignedToId, {
    int? workOrderId,
    int? inspectionId,
  }) async {
    try {
      final response = await _dio.post(
        '/api/v1/guidance/sessions/assign',
        data: {
          'guidance_id': guidanceId,
          'assigned_to_id': assignedToId,
          'work_order_id': workOrderId,
          'inspection_id': inspectionId,
        },
      );
      return GuidanceSession.fromJson(response.data);
    } catch (e) {
      _handleError(e, 'Failed to assign guidance');
      rethrow;
    }
  }

  /// Get guidance session
  Future<GuidanceSession> getSession(int sessionId) async {
    try {
      final response = await _dio.get('/api/v1/guidance/sessions/$sessionId');
      return GuidanceSession.fromJson(response.data);
    } catch (e) {
      _handleError(e, 'Failed to fetch session');
      rethrow;
    }
  }

  /// Get active sessions for user
  Future<List<GuidanceSession>> getActiveUserSessions({
    int skip = 0,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/guidance/sessions/user/active',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      final data = response.data as Map<String, dynamic>;
      final list = data['data'] as List;
      return list.map((e) => GuidanceSession.fromJson(e)).toList();
    } catch (e) {
      _handleError(e, 'Failed to fetch active sessions');
      rethrow;
    }
  }

  /// Get overdue sessions (supervisor)
  Future<List<GuidanceSession>> getOverdueSessions({
    int skip = 0,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/guidance/sessions/overdue',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      final data = response.data as Map<String, dynamic>;
      final list = data['data'] as List;
      return list.map((e) => GuidanceSession.fromJson(e)).toList();
    } catch (e) {
      _handleError(e, 'Failed to fetch overdue sessions');
      rethrow;
    }
  }

  // ============================================================================
  // STEP EXECUTION OPERATIONS
  // ============================================================================

  /// Start executing a step
  Future<GuidanceStepExecution> startStep(int sessionId, int stepId) async {
    try {
      final response = await _dio.post(
        '/api/v1/guidance/steps/start',
        data: {'session_id': sessionId, 'step_id': stepId},
      );
      return GuidanceStepExecution.fromJson(response.data);
    } catch (e) {
      _handleError(e, 'Failed to start step');
      rethrow;
    }
  }

  /// Complete step execution
  Future<GuidanceStepExecution> completeStep(
    int executionId, {
    String? comment,
    String? evidencePhoto,
    String? evidenceVideo,
  }) async {
    try {
      final response = await _dio.post(
        '/api/v1/guidance/steps/complete',
        data: {
          'execution_id': executionId,
          'comment': comment,
          'evidence_photo': evidencePhoto,
          'evidence_video': evidenceVideo,
        },
      );
      return GuidanceStepExecution.fromJson(response.data);
    } catch (e) {
      _handleError(e, 'Failed to complete step');
      rethrow;
    }
  }

  /// Fail step execution
  Future<GuidanceStepExecution> failStep(int executionId, String reason) async {
    try {
      final response = await _dio.post(
        '/api/v1/guidance/steps/fail',
        data: {'execution_id': executionId, 'reason': reason},
      );
      return GuidanceStepExecution.fromJson(response.data);
    } catch (e) {
      _handleError(e, 'Failed to fail step');
      rethrow;
    }
  }

  /// Skip step execution
  Future<GuidanceStepExecution> skipStep(int executionId, String reason) async {
    try {
      final response = await _dio.post(
        '/api/v1/guidance/steps/skip',
        data: {'execution_id': executionId, 'reason': reason},
      );
      return GuidanceStepExecution.fromJson(response.data);
    } catch (e) {
      _handleError(e, 'Failed to skip step');
      rethrow;
    }
  }

  /// Validate step (supervisor)
  Future<GuidanceStepExecution> validateStep(
    int executionId,
    String validationNotes,
  ) async {
    try {
      final response = await _dio.post(
        '/api/v1/guidance/steps/validate',
        data: {
          'execution_id': executionId,
          'validation_notes': validationNotes,
        },
      );
      return GuidanceStepExecution.fromJson(response.data);
    } catch (e) {
      _handleError(e, 'Failed to validate step');
      rethrow;
    }
  }

  // ============================================================================
  // NOTIFICATION OPERATIONS
  // ============================================================================

  /// Get unread notifications
  Future<List<GuidanceNotification>> getUnreadNotifications({
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/guidance/notifications/unread',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      final data = response.data as Map<String, dynamic>;
      final list = data['data'] as List;
      return list.map((e) => GuidanceNotification.fromJson(e)).toList();
    } catch (e) {
      _handleError(e, 'Failed to fetch notifications');
      rethrow;
    }
  }

  /// Mark notification as read
  Future<void> markNotificationRead(int notificationId) async {
    try {
      await _dio.post('/api/v1/guidance/notifications/$notificationId/read');
    } catch (e) {
      _handleError(e, 'Failed to mark notification as read');
      rethrow;
    }
  }

  // ============================================================================
  // AUDIT LOG OPERATIONS
  // ============================================================================

  /// Get session audit logs (supervisor)
  Future<List<Map<String, dynamic>>> getSessionAuditLogs(
    int sessionId, {
    int skip = 0,
    int limit = 50,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/guidance/audit/session/$sessionId',
        queryParameters: {'skip': skip, 'limit': limit},
      );
      final data = response.data as Map<String, dynamic>;
      final list = data['data'] as List;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      _handleError(e, 'Failed to fetch audit logs');
      rethrow;
    }
  }

  // ============================================================================
  // UTILITY OPERATIONS
  // ============================================================================

  /// Health check
  Future<bool> healthCheck() async {
    try {
      final response = await _dio.get('/api/v1/guidance/health');
      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) print('Health check failed: $e');
      return false;
    }
  }

  // ============================================================================
  // PRIVATE HELPERS
  // ============================================================================

  void _handleError(Object error, String message) {
    if (kDebugMode) {
      print('$message: $error');
    }
    if (error is DioException) {
      final response = error.response;
      if (response != null) {
        if (kDebugMode) {
          print('Error response: ${response.data}');
        }
      }
    }
  }
}

// ============================================================================
// LOGGING INTERCEPTOR
// ============================================================================

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      print('>>> REQUEST: ${options.method} ${options.path}');
      print('Headers: ${options.headers}');
      if (options.data != null) {
        print('Body: ${options.data}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      print('<<< RESPONSE: ${response.statusCode}');
      print('Data: ${response.data}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      print('!!! ERROR: ${err.message}');
      if (err.response != null) {
        print('Response: ${err.response?.data}');
      }
    }
    handler.next(err);
  }
}

// ============================================================================
// END OF SERVICE
// ============================================================================
