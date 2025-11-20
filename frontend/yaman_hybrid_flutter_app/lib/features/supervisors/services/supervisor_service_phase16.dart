// ============================================================================
// PHASE 16: SUPERVISOR MANAGEMENT SERVICE
// HTTP client for supervisor API communication
// ============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/supervisor_models_phase16.dart';

class SupervisorService {
  final Dio _dio;
  static const String _baseUrl = 'http://localhost:8002/api/v1/supervisors';

  SupervisorService(this._dio) {
    _setupInterceptors();
  }

  /// Setup interceptors for request/response handling
  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            print('[REQUEST] ${options.method} ${options.path}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print(
              '[RESPONSE] ${response.statusCode} ${response.requestOptions.path}',
            );
          }
          return handler.next(response);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            print('[ERROR] ${error.message}');
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// Get supervisor by ID
  Future<SupervisorProfile> getSupervisor(int supervisorId) async {
    try {
      final response = await _dio.get('$_baseUrl/$supervisorId');
      return SupervisorProfile.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get supervisor by user ID
  Future<SupervisorProfile> getSupervisorByUserId(int userId) async {
    try {
      final response = await _dio.get('$_baseUrl/user/$userId');
      return SupervisorProfile.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get all supervisors
  Future<List<SupervisorProfile>> getAllSupervisors({
    int skip = 0,
    int limit = 100,
    String? status,
  }) async {
    try {
      final params = {
        'skip': skip,
        'limit': limit,
        if (status != null) 'status': status,
      };

      final response = await _dio.get(
        '$_baseUrl/list/all',
        queryParameters: params,
      );

      final data = response.data as Map<String, dynamic>;
      final supervisors = (data['supervisors'] as List)
          .map((s) => SupervisorProfile.fromJson(s))
          .toList();

      return supervisors;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Create new supervisor
  Future<SupervisorProfile> createSupervisor({
    required int userId,
    required String phone,
    String? department,
    String? signatureBase64,
    String? profileImageUrl,
  }) async {
    try {
      final data = {
        'user_id': userId,
        'phone': phone,
        'department': department,
        'digital_signature_base64': signatureBase64,
        'profile_image_url': profileImageUrl,
        'is_verified': false,
      };

      final response = await _dio.post('$_baseUrl/create', data: data);
      return SupervisorProfile.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Update supervisor
  Future<SupervisorProfile> updateSupervisor(
    int supervisorId, {
    String? phone,
    String? department,
    String? status,
    String? signatureBase64,
    String? profileImageUrl,
  }) async {
    try {
      final data = <String, dynamic>{
        if (phone != null) 'phone': phone,
        if (department != null) 'department': department,
        if (status != null) 'status': status,
        if (signatureBase64 != null)
          'digital_signature_base64': signatureBase64,
        if (profileImageUrl != null) 'profile_image_url': profileImageUrl,
      };

      final response = await _dio.put('$_baseUrl/$supervisorId', data: data);
      return SupervisorProfile.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Suspend supervisor
  Future<SupervisorProfile> suspendSupervisor(int supervisorId) async {
    try {
      final response = await _dio.post('$_baseUrl/$supervisorId/suspend');
      return SupervisorProfile.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Activate supervisor
  Future<SupervisorProfile> activateSupervisor(int supervisorId) async {
    try {
      final response = await _dio.post('$_baseUrl/$supervisorId/activate');
      return SupervisorProfile.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Assign engineer to supervisor
  Future<SupervisorAssignment> assignEngineer(
    int supervisorId, {
    required int engineerId,
    required String assignmentType,
    String? description,
  }) async {
    try {
      final data = {
        'supervisor_id': supervisorId,
        'engineer_id': engineerId,
        'assignment_type': assignmentType,
        'description': description,
      };

      final response = await _dio.post(
        '$_baseUrl/$supervisorId/assign-engineer',
        data: data,
      );
      return SupervisorAssignment.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get supervisor team
  Future<List<SupervisorAssignment>> getSupervisorTeam(int supervisorId) async {
    try {
      final response = await _dio.get('$_baseUrl/$supervisorId/team');
      final assignments = (response.data as List)
          .map((a) => SupervisorAssignment.fromJson(a))
          .toList();
      return assignments;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get team size
  Future<int> getTeamSize(int supervisorId) async {
    try {
      final response = await _dio.get('$_baseUrl/$supervisorId/team-size');
      return response.data['team_size'] ?? 0;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Assign task to supervisor
  Future<SupervisorTaskAssignment> assignTask(
    int supervisorId, {
    required int workOrderId,
    required String taskType,
    int? inspectionId,
    String? notes,
  }) async {
    try {
      final data = {
        'supervisor_id': supervisorId,
        'work_order_id': workOrderId,
        'task_type': taskType,
        'inspection_id': inspectionId,
        'notes': notes,
      };

      final response = await _dio.post(
        '$_baseUrl/$supervisorId/assign-task',
        data: data,
      );
      return SupervisorTaskAssignment.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get supervisor tasks
  Future<List<SupervisorTaskAssignment>> getSupervisorTasks(
    int supervisorId, {
    String? status,
    String? taskType,
  }) async {
    try {
      final params = <String, dynamic>{
        if (status != null) 'status': status,
        if (taskType != null) 'task_type': taskType,
      };

      final response = await _dio.get(
        '$_baseUrl/$supervisorId/tasks',
        queryParameters: params,
      );

      final tasks = (response.data as List)
          .map((t) => SupervisorTaskAssignment.fromJson(t))
          .toList();
      return tasks;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get pending tasks
  Future<List<SupervisorTaskAssignment>> getPendingTasks(
    int supervisorId,
  ) async {
    try {
      final response = await _dio.get('$_baseUrl/$supervisorId/tasks/pending');
      final tasks = (response.data as List)
          .map((t) => SupervisorTaskAssignment.fromJson(t))
          .toList();
      return tasks;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Update task status
  Future<SupervisorTaskAssignment> updateTaskStatus(
    int taskId,
    String status,
  ) async {
    try {
      final response = await _dio.put(
        '$_baseUrl/tasks/$taskId/status',
        queryParameters: {'status': status},
      );
      return SupervisorTaskAssignment.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Approve task
  Future<SupervisorTaskAssignment> approveTask(
    int taskId, {
    String? signatureBase64,
  }) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/tasks/$taskId/approve',
        data: signatureBase64,
      );
      return SupervisorTaskAssignment.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Create approval request
  Future<SupervisorApproval> createApproval(
    int supervisorId, {
    required String approvalType,
    int? workOrderId,
    int? inspectionId,
    String? comments,
  }) async {
    try {
      final data = {
        'supervisor_id': supervisorId,
        'approval_type': approvalType,
        'work_order_id': workOrderId,
        'inspection_id': inspectionId,
        'comments': comments,
      };

      final response = await _dio.post(
        '$_baseUrl/$supervisorId/approvals/create',
        data: data,
      );
      return SupervisorApproval.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get pending approvals
  Future<List<SupervisorApproval>> getPendingApprovals(int supervisorId) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/$supervisorId/approvals/pending',
      );
      final approvals = (response.data as List)
          .map((a) => SupervisorApproval.fromJson(a))
          .toList();
      return approvals;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Approve request
  Future<SupervisorApproval> approveRequest(
    int approvalId, {
    String? signatureBase64,
    String? comments,
  }) async {
    try {
      final data = {'signature_base64': signatureBase64, 'comments': comments};

      final response = await _dio.post(
        '$_baseUrl/approvals/$approvalId/approve',
        data: data,
      );
      return SupervisorApproval.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Reject request
  Future<SupervisorApproval> rejectRequest(
    int approvalId, {
    required String rejectionReason,
  }) async {
    try {
      final data = {'rejection_reason': rejectionReason};

      final response = await _dio.post(
        '$_baseUrl/approvals/$approvalId/reject',
        data: data,
      );
      return SupervisorApproval.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get today performance
  Future<SupervisorPerformanceMetrics> getTodayPerformance(
    int supervisorId,
  ) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/$supervisorId/performance/today',
      );
      return SupervisorPerformanceMetrics.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get monthly performance
  Future<List<SupervisorPerformanceMetrics>> getMonthlyPerformance(
    int supervisorId, {
    required int year,
    required int month,
  }) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/$supervisorId/performance/monthly',
        queryParameters: {'year': year, 'month': month},
      );

      final metrics = (response.data as List)
          .map((m) => SupervisorPerformanceMetrics.fromJson(m))
          .toList();
      return metrics;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get audit logs
  Future<List<Map<String, dynamic>>> getAuditLogs(
    int supervisorId, {
    int days = 30,
    String? actionType,
  }) async {
    try {
      final params = {
        'days': days,
        if (actionType != null) 'action_type': actionType,
      };

      final response = await _dio.get(
        '$_baseUrl/$supervisorId/audit-logs',
        queryParameters: params,
      );

      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get recent activities
  Future<List<Map<String, dynamic>>> getRecentActivities(
    int supervisorId, {
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/$supervisorId/activities',
        queryParameters: {'limit': limit},
      );

      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get supervisor dashboard
  Future<Map<String, dynamic>> getSupervisorDashboard(int supervisorId) async {
    try {
      final response = await _dio.get('$_baseUrl/$supervisorId/dashboard');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Health check
  Future<bool> healthCheck() async {
    try {
      final response = await _dio.get('$_baseUrl/health');
      return response.statusCode == 200;
    } on DioException {
      return false;
    }
  }

  /// Error handler
  String _handleError(DioException error) {
    if (error.response != null) {
      final data = error.response!.data;
      if (data is Map<String, dynamic>) {
        return data['error_ar'] ?? data['error'] ?? 'خطأ غير معروف';
      }
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout => 'انتهت مهلة الاتصال',
      DioExceptionType.receiveTimeout => 'انتهت مهلة الاستقبال',
      DioExceptionType.sendTimeout => 'انتهت مهلة الإرسال',
      DioExceptionType.badResponse => 'استجابة خادم غير صحيحة',
      DioExceptionType.unknown => 'خطأ غير معروف: ${error.message}',
      _ => 'حدث خطأ في الاتصال',
    };
  }
}
