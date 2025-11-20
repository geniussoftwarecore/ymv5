// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_chat_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChatMessageImpl _$$ChatMessageImplFromJson(Map<String, dynamic> json) =>
    _$ChatMessageImpl(
      chatId: (json['chatId'] as num).toInt(),
      userId: (json['userId'] as num).toInt(),
      messageText: json['messageText'] as String,
      replyText: json['replyText'] as String?,
      modelUsed: json['modelUsed'] as String,
      tokensUsed: (json['tokensUsed'] as num).toInt(),
      responseTimeMs: (json['responseTimeMs'] as num).toInt(),
      language: json['language'] as String,
      role: json['role'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$ChatMessageImplToJson(_$ChatMessageImpl instance) =>
    <String, dynamic>{
      'chatId': instance.chatId,
      'userId': instance.userId,
      'messageText': instance.messageText,
      'replyText': instance.replyText,
      'modelUsed': instance.modelUsed,
      'tokensUsed': instance.tokensUsed,
      'responseTimeMs': instance.responseTimeMs,
      'language': instance.language,
      'role': instance.role,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_$ChatSessionImpl _$$ChatSessionImplFromJson(Map<String, dynamic> json) =>
    _$ChatSessionImpl(
      sessionId: (json['sessionId'] as num).toInt(),
      userId: (json['userId'] as num).toInt(),
      orderId: (json['orderId'] as num?)?.toInt(),
      sessionTitle: json['sessionTitle'] as String?,
      totalMessages: (json['totalMessages'] as num).toInt(),
      totalReplies: (json['totalReplies'] as num).toInt(),
      isActive: json['isActive'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      closedAt: json['closedAt'] == null
          ? null
          : DateTime.parse(json['closedAt'] as String),
    );

Map<String, dynamic> _$$ChatSessionImplToJson(_$ChatSessionImpl instance) =>
    <String, dynamic>{
      'sessionId': instance.sessionId,
      'userId': instance.userId,
      'orderId': instance.orderId,
      'sessionTitle': instance.sessionTitle,
      'totalMessages': instance.totalMessages,
      'totalReplies': instance.totalReplies,
      'isActive': instance.isActive,
      'createdAt': instance.createdAt.toIso8601String(),
      'closedAt': instance.closedAt?.toIso8601String(),
    };

_$SendChatRequestImpl _$$SendChatRequestImplFromJson(
        Map<String, dynamic> json) =>
    _$SendChatRequestImpl(
      userId: (json['userId'] as num).toInt(),
      orderId: (json['orderId'] as num?)?.toInt(),
      messageText: json['messageText'] as String,
      sessionId: (json['sessionId'] as num?)?.toInt(),
      language: json['language'] as String,
      role: json['role'] as String,
    );

Map<String, dynamic> _$$SendChatRequestImplToJson(
        _$SendChatRequestImpl instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'orderId': instance.orderId,
      'messageText': instance.messageText,
      'sessionId': instance.sessionId,
      'language': instance.language,
      'role': instance.role,
    };

_$SendChatResponseImpl _$$SendChatResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$SendChatResponseImpl(
      success: json['success'] as bool,
      chatId: (json['chatId'] as num).toInt(),
      messageText: json['messageText'] as String,
      replyText: json['replyText'] as String,
      modelUsed: json['modelUsed'] as String,
      tokensUsed: (json['tokensUsed'] as num).toInt(),
      responseTimeMs: (json['responseTimeMs'] as num).toInt(),
      language: json['language'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$SendChatResponseImplToJson(
        _$SendChatResponseImpl instance) =>
    <String, dynamic>{
      'success': instance.success,
      'chatId': instance.chatId,
      'messageText': instance.messageText,
      'replyText': instance.replyText,
      'modelUsed': instance.modelUsed,
      'tokensUsed': instance.tokensUsed,
      'responseTimeMs': instance.responseTimeMs,
      'language': instance.language,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_$NotificationRequestImpl _$$NotificationRequestImplFromJson(
        Map<String, dynamic> json) =>
    _$NotificationRequestImpl(
      chatId: (json['chatId'] as num).toInt(),
      recipientEmail: json['recipientEmail'] as String?,
      recipientPhone: json['recipientPhone'] as String?,
      messageSubject: json['messageSubject'] as String?,
      channels:
          (json['channels'] as List<dynamic>).map((e) => e as String).toList(),
    );

Map<String, dynamic> _$$NotificationRequestImplToJson(
        _$NotificationRequestImpl instance) =>
    <String, dynamic>{
      'chatId': instance.chatId,
      'recipientEmail': instance.recipientEmail,
      'recipientPhone': instance.recipientPhone,
      'messageSubject': instance.messageSubject,
      'channels': instance.channels,
    };

_$NotificationResponseImpl _$$NotificationResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$NotificationResponseImpl(
      success: json['success'] as bool,
      chatId: (json['chatId'] as num).toInt(),
      notificationResults: json['notificationResults'] as Map<String, dynamic>,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$$NotificationResponseImplToJson(
        _$NotificationResponseImpl instance) =>
    <String, dynamic>{
      'success': instance.success,
      'chatId': instance.chatId,
      'notificationResults': instance.notificationResults,
      'timestamp': instance.timestamp.toIso8601String(),
    };

_$AnalyticsDataImpl _$$AnalyticsDataImplFromJson(Map<String, dynamic> json) =>
    _$AnalyticsDataImpl(
      periodDays: (json['periodDays'] as num).toInt(),
      totalSessions: (json['totalSessions'] as num).toInt(),
      avgSatisfaction: (json['avgSatisfaction'] as num).toDouble(),
      avgResponseTime: (json['avgResponseTime'] as num).toInt(),
      totalInteractions: (json['totalInteractions'] as num).toInt(),
    );

Map<String, dynamic> _$$AnalyticsDataImplToJson(_$AnalyticsDataImpl instance) =>
    <String, dynamic>{
      'periodDays': instance.periodDays,
      'totalSessions': instance.totalSessions,
      'avgSatisfaction': instance.avgSatisfaction,
      'avgResponseTime': instance.avgResponseTime,
      'totalInteractions': instance.totalInteractions,
    };

_$UserSessionImpl _$$UserSessionImplFromJson(Map<String, dynamic> json) =>
    _$UserSessionImpl(
      userId: (json['userId'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      sessions: (json['sessions'] as List<dynamic>)
          .map((e) => ChatSession.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$UserSessionImplToJson(_$UserSessionImpl instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'total': instance.total,
      'sessions': instance.sessions,
    };

_$ChatHistoryImpl _$$ChatHistoryImplFromJson(Map<String, dynamic> json) =>
    _$ChatHistoryImpl(
      userId: (json['userId'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      chats: (json['chats'] as List<dynamic>)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$ChatHistoryImplToJson(_$ChatHistoryImpl instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'total': instance.total,
      'chats': instance.chats,
    };
