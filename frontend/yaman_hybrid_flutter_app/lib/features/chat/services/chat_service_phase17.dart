// ============================================================================
// PHASE 17: Chat Module - HTTP Service
// Dio HTTP client for chat API communication
// ============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/chat_models_phase17.dart';

class ChatService {
  late final Dio _dio;
  static const String baseUrl = 'http://localhost:8004';
  static const String apiPrefix = '/api/v1/chat';

  ChatService({Dio? dio}) {
    _dio =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Accept-Language': 'ar',
            },
          ),
        );

    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            print('📤 Request: ${options.method} ${options.path}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print(
              '📥 Response: ${response.statusCode} ${response.requestOptions.path}',
            );
          }
          return handler.next(response);
        },
        onError: (error, handler) {
          if (kDebugMode) print('❌ Error: ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }

  // ============================================================================
  // CHAT ROOM OPERATIONS
  // ============================================================================

  /// Create a new chat room
  Future<ChatRoom> createRoom({
    required String name,
    String? description,
    required ChatRoomType type,
    List<int> participantIds = const [],
    int? workOrderId,
    int? inspectionId,
  }) async {
    try {
      final response = await _dio.post(
        '$apiPrefix/rooms/create',
        data: {
          'name': name,
          'description': description,
          'type': type.name,
          'participant_ids': participantIds,
          'work_order_id': workOrderId,
          'inspection_id': inspectionId,
        },
      );
      return ChatRoom.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في إنشاء الغرفة | Failed to create room');
    }
  }

  /// Create one-to-one chat room
  Future<ChatRoom> createOneToOneRoom(int otherUserId) async {
    try {
      final response = await _dio.post(
        '$apiPrefix/rooms/one-to-one',
        data: {'other_user_id': otherUserId},
      );
      return ChatRoom.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(
        e,
        'فشل في إنشاء المحادثة | Failed to create direct message',
      );
    }
  }

  /// Get all chat rooms for user
  Future<List<ChatRoom>> getUserRooms({int page = 1, int perPage = 20}) async {
    try {
      final response = await _dio.get(
        '$apiPrefix/rooms',
        queryParameters: {'page': page, 'per_page': perPage},
      );
      final data = response.data as Map<String, dynamic>;
      final rooms = (data['rooms'] as List)
          .map((r) => ChatRoom.fromJson(r))
          .toList();
      return rooms;
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في جلب الغرف | Failed to fetch rooms');
    }
  }

  /// Get room details
  Future<ChatRoom> getRoomDetails(int roomId) async {
    try {
      final response = await _dio.get('$apiPrefix/rooms/$roomId');
      return ChatRoom.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في جلب بيانات الغرفة | Failed to fetch room');
    }
  }

  /// Update room
  Future<ChatRoom> updateRoom(
    int roomId, {
    String? name,
    String? description,
    bool? isPinned,
    bool? isFavorite,
  }) async {
    try {
      final response = await _dio.patch(
        '$apiPrefix/rooms/$roomId',
        data: {
          'name': name,
          'description': description,
          'is_pinned': isPinned,
          'is_favorite': isFavorite,
        },
      );
      return ChatRoom.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في تحديث الغرفة | Failed to update room');
    }
  }

  /// Archive room
  Future<ChatRoom> archiveRoom(int roomId) async {
    try {
      final response = await _dio.post('$apiPrefix/rooms/$roomId/archive');
      return ChatRoom.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في أرشفة الغرفة | Failed to archive room');
    }
  }

  /// Search rooms
  Future<List<ChatRoom>> searchRooms(String query) async {
    try {
      final response = await _dio.get(
        '$apiPrefix/rooms/search',
        queryParameters: {'query': query},
      );
      final rooms = (response.data as List)
          .map((r) => ChatRoom.fromJson(r))
          .toList();
      return rooms;
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في البحث عن الغرف | Failed to search rooms');
    }
  }

  // ============================================================================
  // MESSAGE OPERATIONS
  // ============================================================================

  /// Send message
  Future<ChatMessage> sendMessage({
    required int roomId,
    required String content,
    ChatMessageType messageType = ChatMessageType.text,
    int? replyToId,
    String? attachmentUrl,
    String? attachmentName,
    int? attachmentSize,
    String? attachmentType,
    int? workOrderId,
    int? inspectionId,
  }) async {
    try {
      final response = await _dio.post(
        '$apiPrefix/rooms/$roomId/messages',
        data: {
          'content': content,
          'message_type': messageType.name,
          'reply_to_id': replyToId,
          'attachment_url': attachmentUrl,
          'attachment_name': attachmentName,
          'attachment_size': attachmentSize,
          'attachment_type': attachmentType,
          'work_order_id': workOrderId,
          'inspection_id': inspectionId,
        },
      );
      return ChatMessage.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في إرسال الرسالة | Failed to send message');
    }
  }

  /// Get room messages
  Future<List<ChatMessage>> getRoomMessages(
    int roomId, {
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final response = await _dio.get(
        '$apiPrefix/rooms/$roomId/messages',
        queryParameters: {'page': page, 'per_page': perPage},
      );
      final data = response.data as Map<String, dynamic>;
      final messages = (data['messages'] as List)
          .map((m) => ChatMessage.fromJson(m))
          .toList();
      return messages;
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في جلب الرسائل | Failed to fetch messages');
    }
  }

  /// Get message details
  Future<ChatMessage> getMessageDetails(int messageId) async {
    try {
      final response = await _dio.get('$apiPrefix/messages/$messageId');
      return ChatMessage.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(
        e,
        'فشل في جلب تفاصيل الرسالة | Failed to fetch message',
      );
    }
  }

  /// Edit message
  Future<ChatMessage> editMessage(int messageId, String newContent) async {
    try {
      final response = await _dio.patch(
        '$apiPrefix/messages/$messageId',
        data: {'content': newContent},
      );
      return ChatMessage.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في تعديل الرسالة | Failed to edit message');
    }
  }

  /// Delete message
  Future<void> deleteMessage(int messageId) async {
    try {
      await _dio.delete('$apiPrefix/messages/$messageId');
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في حذف الرسالة | Failed to delete message');
    }
  }

  /// Mark message as read
  Future<ChatMessage> markMessageAsRead(int messageId) async {
    try {
      final response = await _dio.post('$apiPrefix/messages/$messageId/read');
      return ChatMessage.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(
        e,
        'فشل في وضع علامة القراءة | Failed to mark as read',
      );
    }
  }

  /// Mark all room messages as read
  Future<void> markRoomAsRead(int roomId) async {
    try {
      await _dio.post('$apiPrefix/rooms/$roomId/mark-all-read');
    } on DioException catch (e) {
      throw _handleError(
        e,
        'فشل في وضع علامة القراءة | Failed to mark room as read',
      );
    }
  }

  /// Add emoji reaction
  Future<void> addReaction(int messageId, String emoji) async {
    try {
      await _dio.post('$apiPrefix/messages/$messageId/reactions/$emoji');
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في إضافة التفاعل | Failed to add reaction');
    }
  }

  /// Remove emoji reaction
  Future<void> removeReaction(int messageId, String emoji) async {
    try {
      await _dio.delete('$apiPrefix/messages/$messageId/reactions/$emoji');
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في إزالة التفاعل | Failed to remove reaction');
    }
  }

  // ============================================================================
  // PARTICIPANT OPERATIONS
  // ============================================================================

  /// Get room participants
  Future<List<ChatParticipant>> getRoomParticipants(int roomId) async {
    try {
      final response = await _dio.get('$apiPrefix/rooms/$roomId/participants');
      final participants = (response.data as List)
          .map((p) => ChatParticipant.fromJson(p))
          .toList();
      return participants;
    } on DioException catch (e) {
      throw _handleError(
        e,
        'فشل في جلب المشاركين | Failed to fetch participants',
      );
    }
  }

  /// Add participant to room
  Future<ChatParticipant> addParticipant(
    int roomId,
    int userId, {
    bool isAdmin = false,
  }) async {
    try {
      final response = await _dio.post(
        '$apiPrefix/rooms/$roomId/participants',
        data: {'user_id': userId, 'is_admin': isAdmin},
      );
      return ChatParticipant.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في إضافة المشارك | Failed to add participant');
    }
  }

  /// Remove participant from room
  Future<void> removeParticipant(int roomId, int userId) async {
    try {
      await _dio.delete('$apiPrefix/rooms/$roomId/participants/$userId');
    } on DioException catch (e) {
      throw _handleError(
        e,
        'فشل في إزالة المشارك | Failed to remove participant',
      );
    }
  }

  /// Update participant
  Future<ChatParticipant> updateParticipant(
    int roomId,
    int userId, {
    bool? isAdmin,
    bool? isMuted,
  }) async {
    try {
      final response = await _dio.patch(
        '$apiPrefix/rooms/$roomId/participants/$userId',
        data: {'is_admin': isAdmin, 'is_muted': isMuted},
      );
      return ChatParticipant.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(
        e,
        'فشل في تحديث المشارك | Failed to update participant',
      );
    }
  }

  // ============================================================================
  // SETTINGS OPERATIONS
  // ============================================================================

  /// Get room settings
  Future<ChatSetting> getRoomSettings(int roomId) async {
    try {
      final response = await _dio.get('$apiPrefix/rooms/$roomId/settings');
      return ChatSetting.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e, 'فشل في جلب الإعدادات | Failed to fetch settings');
    }
  }

  /// Update room settings
  Future<ChatSetting> updateRoomSettings(
    int roomId, {
    bool? notificationsEnabled,
    bool? soundEnabled,
    bool? showReadReceipts,
    bool? showTypingIndicator,
    bool? autoDownloadMedia,
    String? downloadQuality,
    bool? allowScreenshots,
  }) async {
    try {
      final response = await _dio.patch(
        '$apiPrefix/rooms/$roomId/settings',
        data: {
          'notifications_enabled': notificationsEnabled,
          'sound_enabled': soundEnabled,
          'show_read_receipts': showReadReceipts,
          'show_typing_indicator': showTypingIndicator,
          'auto_download_media': autoDownloadMedia,
          'download_quality': downloadQuality,
          'allow_screenshots': allowScreenshots,
        },
      );
      return ChatSetting.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(
        e,
        'فشل في تحديث الإعدادات | Failed to update settings',
      );
    }
  }

  // ============================================================================
  // STATISTICS OPERATIONS
  // ============================================================================

  /// Get user chat statistics
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final response = await _dio.get('$apiPrefix/stats/user');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(
        e,
        'فشل في جلب الإحصائيات | Failed to fetch statistics',
      );
    }
  }

  /// Get room statistics
  Future<Map<String, dynamic>> getRoomStats(int roomId) async {
    try {
      final response = await _dio.get('$apiPrefix/stats/room/$roomId');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(
        e,
        'فشل في جلب إحصائيات الغرفة | Failed to fetch room statistics',
      );
    }
  }

  // ============================================================================
  // ERROR HANDLING
  // ============================================================================

  String _handleError(DioException error, String defaultMessage) {
    if (kDebugMode) {
      print('Error: ${error.message}');
      print('Response: ${error.response?.data}');
    }

    if (error.response != null) {
      final data = error.response?.data as Map<String, dynamic>?;
      return data?['error_ar'] as String? ??
          data?['error'] as String? ??
          defaultMessage;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'انتهت المهلة الزمنية | Connection timeout';
      case DioExceptionType.receiveTimeout:
        return 'انتهت المهلة الزمنية للاستقبال | Receive timeout';
      case DioExceptionType.sendTimeout:
        return 'انتهت مهلة الإرسال | Send timeout';
      case DioExceptionType.badResponse:
        return 'استجابة خاطئة من الخادم | Bad response from server';
      case DioExceptionType.badCertificate:
        return 'شهادة غير صحيحة | Bad certificate';
      case DioExceptionType.connectionError:
        return 'خطأ في الاتصال | Connection error';
      case DioExceptionType.unknown:
        return defaultMessage;
      default:
        return defaultMessage;
    }
  }

  // ============================================================================
  // SET AUTHORIZATION TOKEN
  // ============================================================================

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }
}
