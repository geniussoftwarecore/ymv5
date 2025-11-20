// ============================================================================
// PHASE 12: Work Order Service - HTTP & WebSocket
// المرحلة 12: خدمة أوامر العمل
// ============================================================================

import 'dart:async';
import 'dart:convert' show jsonDecode, jsonEncode;
import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import '../models/work_order_models_phase12.dart';
import '../../../core/api/api_constants.dart';

class WorkOrderService {
  final Dio dio;
  final String baseUrl;
  final String token;

  WebSocketChannel? _webSocketChannel;
  StreamController<WebSocketMessage>? _messageController;

  // 🔧 UPDATED: Now uses configurable APIConstants
  static String getBaseServiceUrl() =>
      '${APIConstants.baseUrl}:8003/api/v1/work-orders';
  static String getWebSocketUrl() =>
      '${APIConstants.baseUrl.replaceFirst('http', 'ws')}:8003/api/v1/work-orders/ws';

  WorkOrderService({
    required this.dio,
    required this.baseUrl,
    required this.token,
  });

  // ============================================================================
  // SUBTASKS OPERATIONS
  // ============================================================================

  /// Get all subtasks for a work order
  Future<List<Subtask>> getWorkOrderSubtasks(
    int workOrderId, {
    String? statusFilter,
  }) async {
    try {
      final response = await dio.get(
        '$baseUrl/$workOrderId/subtasks',
        queryParameters: {if (statusFilter != null) 'status': statusFilter},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final data = response.data as List;
      return data
          .map((item) => Subtask.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get single subtask with details
  Future<Subtask> getSubtaskDetails(int subtaskId) async {
    try {
      final response = await dio.get(
        '$baseUrl/subtasks/$subtaskId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return Subtask.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Create new subtask
  Future<Subtask> createSubtask(
    int workOrderId, {
    required String title,
    String? description,
    required int assignedTo,
    required DateTime dueDate,
    required SubtaskPriority priority,
    int? estimatedDuration,
    String? notes,
  }) async {
    try {
      final response = await dio.post(
        '$baseUrl/$workOrderId/subtasks',
        data: {
          'title': title,
          'description': description,
          'assigned_to': assignedTo,
          'due_date': dueDate.toIso8601String(),
          'priority': priority.value,
          'estimated_duration': estimatedDuration,
          'notes': notes,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return Subtask.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Update subtask status
  Future<Subtask> updateSubtaskStatus(
    int subtaskId, {
    required SubtaskStatus newStatus,
    String? reason,
    int? actualDuration,
    Map<String, dynamic>? findings,
    String? postponementReason,
    DateTime? postponedUntil,
  }) async {
    try {
      final response = await dio.patch(
        '$baseUrl/subtasks/$subtaskId/status',
        data: {
          'new_status': newStatus.value,
          'reason': reason,
          'actual_duration': actualDuration,
          'findings': findings,
          'postponement_reason': postponementReason,
          'postponed_until': postponedUntil?.toIso8601String(),
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return Subtask.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get engineer's subtasks
  Future<List<Subtask>> getEngineerSubtasks(
    int engineerId, {
    String? statusFilter,
  }) async {
    try {
      final response = await dio.get(
        '$baseUrl/engineer/$engineerId/subtasks',
        queryParameters: {if (statusFilter != null) 'status': statusFilter},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final data = response.data as List;
      return data
          .map((item) => Subtask.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get overdue subtasks
  Future<List<Subtask>> getOverdueSubtasks({int? engineerId}) async {
    try {
      final response = await dio.get(
        '$baseUrl/overdue',
        queryParameters: {if (engineerId != null) 'engineer_id': engineerId},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final data = response.data as List;
      return data
          .map((item) => Subtask.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get postponed subtasks
  Future<List<Subtask>> getPostponedSubtasks() async {
    try {
      final response = await dio.get(
        '$baseUrl/postponed',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final data = response.data as List;
      return data
          .map((item) => Subtask.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ============================================================================
  // SIGNATURES OPERATIONS
  // ============================================================================

  /// Get all signatures for a work order
  Future<List<Signature>> getWorkOrderSignatures(
    int workOrderId, {
    String? signatureType,
  }) async {
    try {
      final response = await dio.get(
        '$baseUrl/$workOrderId/signatures',
        queryParameters: {
          if (signatureType != null) 'signature_type': signatureType,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final data = response.data as List;
      return data
          .map((item) => Signature.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Create digital signature
  Future<Signature> createSignature(
    int workOrderId, {
    required String signerRole,
    required SignatureType type,
    String? signatureImageUrl,
    Map<String, dynamic>? signatureData,
    Map<String, dynamic>? deviceInfo,
    Map<String, dynamic>? locationData,
    String? notes,
  }) async {
    try {
      final response = await dio.post(
        '$baseUrl/$workOrderId/signatures',
        data: {
          'signer_role': signerRole,
          'signature_type': type.value,
          'signature_image_url': signatureImageUrl,
          'signature_data': signatureData,
          'device_info': deviceInfo,
          'location_data': locationData,
          'notes': notes,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return Signature.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Verify signature
  Future<Signature> verifySignature(
    int signatureId, {
    required VerificationMethod method,
    String? verificationCode,
    Map<String, dynamic>? biometricData,
    String? password,
    String? notes,
  }) async {
    try {
      final response = await dio.post(
        '$baseUrl/signatures/$signatureId/verify',
        data: {
          'verification_method': method.value,
          'verification_code': verificationCode,
          'biometric_data': biometricData,
          'password': password,
          'notes': notes,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return Signature.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ============================================================================
  // WORK ORDER STATUS OPERATIONS
  // ============================================================================

  /// Get work order completion status
  Future<WorkOrderCompletionStatus> getCompletionStatus(int workOrderId) async {
    try {
      final response = await dio.get(
        '$baseUrl/$workOrderId/completion-status',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return WorkOrderCompletionStatus.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Check if work order can be closed
  Future<bool> canCloseWorkOrder(int workOrderId) async {
    try {
      final response = await dio.get(
        '$baseUrl/$workOrderId/can-close',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.data['can_close'] ?? false;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get work order history
  Future<List<SubtaskStatusHistory>> getWorkOrderHistory(
    int workOrderId,
  ) async {
    try {
      final response = await dio.get(
        '$baseUrl/$workOrderId/history',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final data = response.data as List;
      return data
          .map(
            (item) =>
                SubtaskStatusHistory.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ============================================================================
  // ENGINEER WORKLOAD OPERATIONS
  // ============================================================================

  /// Get engineer workload
  Future<EngineerWorkload> getEngineerWorkload(int engineerId) async {
    try {
      final response = await dio.get(
        '$baseUrl/engineer/$engineerId/workload',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return EngineerWorkload.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ============================================================================
  // WEBSOCKET OPERATIONS
  // ============================================================================

  /// Connect to WebSocket for real-time updates
  Stream<WebSocketMessage> connectToWebSocket(int workOrderId, int userId) {
    _messageController ??= StreamController<WebSocketMessage>.broadcast();

    try {
      _webSocketChannel = WebSocketChannel.connect(
        Uri.parse('${getWebSocketUrl()}/$workOrderId/$userId'),
      );

      _webSocketChannel!.stream.listen(
        (message) {
          try {
            final data = message is String ? message : message.toString();
            final json = jsonDecode(data);
            final wsMessage = WebSocketMessage.fromJson(json);
            _messageController?.add(wsMessage);
          } catch (e) {
            // Error parsing WebSocket message
          }
        },
        onError: (error) {
          // WebSocket error
          _messageController?.addError(error);
        },
        onDone: () {
          // WebSocket connection closed
          _messageController?.close();
          _messageController = null;
          _webSocketChannel = null;
        },
      );

      return _messageController!.stream;
    } catch (e) {
      // Error connecting to WebSocket
      rethrow;
    }
  }

  /// Send ping to WebSocket
  void sendWebSocketPing() {
    if (_webSocketChannel != null) {
      _webSocketChannel!.sink.add(jsonEncode({'type': 'ping'}));
    }
  }

  /// Disconnect from WebSocket
  Future<void> disconnectWebSocket() async {
    await _webSocketChannel?.sink.close(status.goingAway);
    _webSocketChannel = null;
    await _messageController?.close();
    _messageController = null;
  }

  // ============================================================================
  // ERROR HANDLING
  // ============================================================================

  String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'انتهاء المهلة الزمنية للاتصال';
      case DioExceptionType.sendTimeout:
        return 'انتهاء مهلة الإرسال';
      case DioExceptionType.receiveTimeout:
        return 'انتهاء مهلة الاستقبال';
      case DioExceptionType.badResponse:
        return 'خطأ في الخادم: ${e.response?.statusCode}';
      case DioExceptionType.cancel:
        return 'تم إلغاء الطلب';
      default:
        return 'خطأ غير متوقع: ${e.message}';
    }
  }

  // ============================================================================
  // CLEANUP
  // ============================================================================

  void dispose() {
    _messageController?.close();
    _webSocketChannel?.sink.close();
  }
}
