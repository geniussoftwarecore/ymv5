// ================================
// نماذج المحادثة الذكية
// AI Chat Models - Freezed Data Classes
// ================================

import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_chat_models.freezed.dart';
part 'ai_chat_models.g.dart';

@freezed
class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required int chatId,
    required int userId,
    required String messageText,
    required String? replyText,
    required String modelUsed,
    required int tokensUsed,
    required int responseTimeMs,
    required String language,
    required String role,
    required DateTime createdAt,
  }) = _ChatMessage;

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);

  factory ChatMessage.empty() => ChatMessage(
    chatId: 0,
    userId: 0,
    messageText: '',
    replyText: null,
    modelUsed: 'gpt-3.5-turbo',
    tokensUsed: 0,
    responseTimeMs: 0,
    language: 'ar',
    role: 'customer',
    createdAt: DateTime.now(),
  );
}

@freezed
class ChatSession with _$ChatSession {
  const factory ChatSession({
    required int sessionId,
    required int userId,
    required int? orderId,
    required String? sessionTitle,
    required int totalMessages,
    required int totalReplies,
    required bool isActive,
    required DateTime createdAt,
    required DateTime? closedAt,
  }) = _ChatSession;

  factory ChatSession.fromJson(Map<String, dynamic> json) =>
      _$ChatSessionFromJson(json);

  factory ChatSession.empty() => ChatSession(
    sessionId: 0,
    userId: 0,
    orderId: null,
    sessionTitle: null,
    totalMessages: 0,
    totalReplies: 0,
    isActive: true,
    createdAt: DateTime.now(),
    closedAt: null,
  );
}

@freezed
class SendChatRequest with _$SendChatRequest {
  const factory SendChatRequest({
    required int userId,
    required int? orderId,
    required String messageText,
    required int? sessionId,
    required String language,
    required String role,
  }) = _SendChatRequest;

  factory SendChatRequest.fromJson(Map<String, dynamic> json) =>
      _$SendChatRequestFromJson(json);
}

@freezed
class SendChatResponse with _$SendChatResponse {
  const factory SendChatResponse({
    required bool success,
    required int chatId,
    required String messageText,
    required String replyText,
    required String modelUsed,
    required int tokensUsed,
    required int responseTimeMs,
    required String language,
    required DateTime createdAt,
  }) = _SendChatResponse;

  factory SendChatResponse.fromJson(Map<String, dynamic> json) =>
      _$SendChatResponseFromJson(json);
}

@freezed
class NotificationRequest with _$NotificationRequest {
  const factory NotificationRequest({
    required int chatId,
    required String? recipientEmail,
    required String? recipientPhone,
    required String? messageSubject,
    required List<String> channels,
  }) = _NotificationRequest;

  factory NotificationRequest.fromJson(Map<String, dynamic> json) =>
      _$NotificationRequestFromJson(json);
}

@freezed
class NotificationResponse with _$NotificationResponse {
  const factory NotificationResponse({
    required bool success,
    required int chatId,
    required Map<String, dynamic> notificationResults,
    required DateTime timestamp,
  }) = _NotificationResponse;

  factory NotificationResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationResponseFromJson(json);
}

@freezed
class AnalyticsData with _$AnalyticsData {
  const factory AnalyticsData({
    required int periodDays,
    required int totalSessions,
    required double avgSatisfaction,
    required int avgResponseTime,
    required int totalInteractions,
  }) = _AnalyticsData;

  factory AnalyticsData.fromJson(Map<String, dynamic> json) =>
      _$AnalyticsDataFromJson(json);

  factory AnalyticsData.empty() => const AnalyticsData(
    periodDays: 7,
    totalSessions: 0,
    avgSatisfaction: 0,
    avgResponseTime: 0,
    totalInteractions: 0,
  );
}

@freezed
class UserSession with _$UserSession {
  const factory UserSession({
    required int userId,
    required int total,
    required List<ChatSession> sessions,
  }) = _UserSession;

  factory UserSession.fromJson(Map<String, dynamic> json) =>
      _$UserSessionFromJson(json);
}

@freezed
class ChatHistory with _$ChatHistory {
  const factory ChatHistory({
    required int userId,
    required int total,
    required List<ChatMessage> chats,
  }) = _ChatHistory;

  factory ChatHistory.fromJson(Map<String, dynamic> json) =>
      _$ChatHistoryFromJson(json);
}
