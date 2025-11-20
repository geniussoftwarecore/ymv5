// ================================
// خدمة واجهة برمجة التطبيقات للمحادثة الذكية
// AI Chat Service - API Integration
// ================================

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_chat_models.dart';

final aiChatDioProvider = Provider(
  (ref) => Dio(
    BaseOptions(
      baseUrl: 'http://localhost:8009/api/v1',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      contentType: 'application/json',
    ),
  ),
);

/// خدمة المحادثة الذكية - AI Chat Service
class AIChatService {
  final Dio dio;

  AIChatService({required this.dio});

  /// إرسال رسالة محادثة
  Future<SendChatResponse> sendChatMessage(SendChatRequest request) async {
    try {
      final response = await dio.post('/chat/send', data: request.toJson());

      return SendChatResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// إرسال إشعار بالرد
  Future<NotificationResponse> sendNotification(
    NotificationRequest request,
  ) async {
    try {
      final response = await dio.post('/chat/notify', data: request.toJson());

      return NotificationResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على سجل محادثة محدد
  Future<ChatMessage> getChatMessage(int chatId) async {
    try {
      final response = await dio.get('/chat/$chatId');

      return ChatMessage.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على سجل محادثات المستخدم
  Future<ChatHistory> getUserChatHistory({
    required int userId,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await dio.get(
        '/chat/user/$userId/history',
        queryParameters: {'limit': limit, 'offset': offset},
      );

      return ChatHistory.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على محادثات متعلقة بأمر عمل
  Future<ChatHistory> getOrderChatHistory(int orderId) async {
    try {
      final response = await dio.get('/chat/order/$orderId/history');

      return ChatHistory.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على جلسات المستخدم
  Future<UserSession> getUserSessions(int userId) async {
    try {
      final response = await dio.get('/sessions/$userId');

      return UserSession.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// إنشاء جلسة محادثة جديدة
  Future<ChatSession> createSession({
    required int userId,
    int? orderId,
    String? sessionTitle,
  }) async {
    try {
      final response = await dio.post(
        '/sessions',
        data: {
          'user_id': userId,
          'order_id': orderId,
          'session_title': sessionTitle,
        },
      );

      return ChatSession.fromJson(response.data['session']);
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على التحليلات اليومية
  Future<AnalyticsData> getDailyAnalytics({int days = 7}) async {
    try {
      final response = await dio.get(
        '/analytics/daily',
        queryParameters: {'days': days},
      );

      return AnalyticsData.fromJson(response.data['analytics']);
    } catch (e) {
      rethrow;
    }
  }

  /// فحص صحة الخدمة
  Future<Map<String, dynamic>> healthCheck() async {
    try {
      final response = await dio.get('/health');

      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}

/// مزود خدمة المحادثة الذكية
final aiChatServiceProvider = Provider(
  (ref) => AIChatService(dio: ref.watch(aiChatDioProvider)),
);
