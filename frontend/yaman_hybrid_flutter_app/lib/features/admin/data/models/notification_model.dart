// Notification models
import 'package:intl/intl.dart';
import 'package:equatable/equatable.dart';

// ============================================================================
// ENUMS
// ============================================================================

enum NotificationChannel { email, whatsapp, sms }

enum AudienceType { all, roleBased, specificUsers }

enum DeliveryStatus { pending, sent, failed }

// ============================================================================
// EXTENSIONS
// ============================================================================

extension DeliveryStatusExtension on DeliveryStatus {
  static DeliveryStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'sent':
      case 'تم':
        return DeliveryStatus.sent;
      case 'failed':
      case 'فشل':
        return DeliveryStatus.failed;
      case 'pending':
      case 'قيد الانتظار':
      default:
        return DeliveryStatus.pending;
    }
  }

  String toDisplayString() {
    switch (this) {
      case DeliveryStatus.sent:
        return 'تم';
      case DeliveryStatus.failed:
        return 'فشل';
      case DeliveryStatus.pending:
        return 'قيد الانتظار';
    }
  }
}

// ============================================================================
// DELIVERY STATS
// ============================================================================

class DeliveryStats extends Equatable {
  final int totalSent;
  final int totalFailed;

  const DeliveryStats({required this.totalSent, required this.totalFailed});

  int get total => totalSent + totalFailed;
  double get successRate => total > 0 ? (totalSent / total * 100) : 0;

  @override
  List<Object?> get props => [totalSent, totalFailed];

  factory DeliveryStats.fromJson(Map<String, dynamic> json) => DeliveryStats(
    totalSent: json['total_sent'] as int? ?? 0,
    totalFailed: json['total_failed'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'total_sent': totalSent,
    'total_failed': totalFailed,
  };
}

// ============================================================================
// MODELS
// ============================================================================

/// Notification model representing a sent notification
class Notification extends Equatable {
  final int id;
  final String title;
  final String content;
  final List<NotificationChannel> channels;
  final String audienceType;
  final int totalRecipients;
  final int emailSent;
  final int emailFailed;
  final int whatsappSent;
  final int whatsappFailed;
  final int smsSent;
  final int smsFailed;
  final String status;
  final DateTime sentAt;
  final int? sentById;
  final String? sentByName;
  final String? sentByEmail;
  final DeliveryStats? statistics;

  const Notification({
    required this.id,
    required this.title,
    required this.content,
    required this.channels,
    required this.audienceType,
    required this.totalRecipients,
    this.emailSent = 0,
    this.emailFailed = 0,
    this.whatsappSent = 0,
    this.whatsappFailed = 0,
    this.smsSent = 0,
    this.smsFailed = 0,
    required this.status,
    required this.sentAt,
    this.sentById,
    this.sentByName,
    this.sentByEmail,
    this.statistics,
  });

  /// Get list of channels used (already in channels field)
  List<NotificationChannel> getChannels() => channels;

  /// Get formatted sent time
  String getFormattedTime() {
    return DateFormat('yyyy-MM-dd HH:mm', 'ar_SA').format(sentAt);
  }

  /// Get summary of statistics
  String getStatisticsSummary() {
    final stats = <String>[];
    if (emailSent > 0 || emailFailed > 0) {
      stats.add('البريد: $emailSent مرسل، $emailFailed فشل');
    }
    if (whatsappSent > 0 || whatsappFailed > 0) {
      stats.add('واتساب: $whatsappSent مرسل، $whatsappFailed فشل');
    }
    if (smsSent > 0 || smsFailed > 0) {
      stats.add('رسائل: $smsSent مرسل، $smsFailed فشل');
    }
    return stats.join('\n');
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'channels': channels,
    'audience_type': audienceType,
    'total_recipients': totalRecipients,
    'email_sent': emailSent,
    'email_failed': emailFailed,
    'whatsapp_sent': whatsappSent,
    'whatsapp_failed': whatsappFailed,
    'sms_sent': smsSent,
    'sms_failed': smsFailed,
    'status': status,
    'sent_at': sentAt.toIso8601String(),
    'sent_by_id': sentById,
    'sent_by_name': sentByName,
    'sent_by_email': sentByEmail,
  };

  /// Create from JSON
  factory Notification.fromJson(Map<String, dynamic> json) {
    // Parse channels
    List<NotificationChannel> parseChannels(dynamic channelsData) {
      if (channelsData is List) {
        return (channelsData)
            .map((ch) {
              if (ch is String) {
                switch (ch.toLowerCase()) {
                  case 'email':
                    return NotificationChannel.email;
                  case 'whatsapp':
                    return NotificationChannel.whatsapp;
                  case 'sms':
                    return NotificationChannel.sms;
                  default:
                    return null;
                }
              }
              return null;
            })
            .whereType<NotificationChannel>()
            .toList();
      } else if (channelsData is String) {
        final channels = <NotificationChannel>[];
        if (channelsData.contains('Email')) {
          channels.add(NotificationChannel.email);
        }
        if (channelsData.contains('WhatsApp')) {
          channels.add(NotificationChannel.whatsapp);
        }
        if (channelsData.contains('SMS')) channels.add(NotificationChannel.sms);
        return channels;
      }
      return [];
    }

    return Notification(
      id: json['id'] as int,
      title: json['title'] as String,
      content: json['content'] as String,
      channels: parseChannels(json['channels']),
      audienceType: json['audience_type'] as String? ?? 'all',
      totalRecipients: json['total_recipients'] as int? ?? 0,
      emailSent: json['email_sent'] as int? ?? 0,
      emailFailed: json['email_failed'] as int? ?? 0,
      whatsappSent: json['whatsapp_sent'] as int? ?? 0,
      whatsappFailed: json['whatsapp_failed'] as int? ?? 0,
      smsSent: json['sms_sent'] as int? ?? 0,
      smsFailed: json['sms_failed'] as int? ?? 0,
      status: json['status'] as String? ?? 'completed',
      sentAt: json['sent_at'] != null
          ? DateTime.parse(json['sent_at'] as String)
          : DateTime.now(),
      sentById: json['sent_by_id'] as int?,
      sentByName: json['sent_by_name'] as String?,
      sentByEmail: json['sent_by_email'] as String?,
      statistics: json['statistics'] != null
          ? DeliveryStats.fromJson(json['statistics'] as Map<String, dynamic>)
          : DeliveryStats(
              totalSent:
                  (json['email_sent'] as int? ?? 0) +
                  (json['whatsapp_sent'] as int? ?? 0) +
                  (json['sms_sent'] as int? ?? 0),
              totalFailed:
                  (json['email_failed'] as int? ?? 0) +
                  (json['whatsapp_failed'] as int? ?? 0) +
                  (json['sms_failed'] as int? ?? 0),
            ),
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    content,
    channels,
    audienceType,
    totalRecipients,
    status,
    sentAt,
  ];
}

/// Recipient delivery status model
class NotificationRecipient extends Equatable {
  final int id;
  final int notificationId;
  final int recipientId;
  final String recipientName;
  final String email;
  final String? recipientPhone;
  final DeliveryStatus emailStatus;
  final String? emailError;
  final DeliveryStatus whatsappStatus;
  final String? whatsappError;
  final DeliveryStatus smsStatus;
  final String? smsError;
  final DateTime createdAt;
  final DateTime? emailSentAt;
  final DateTime? whatsappSentAt;
  final DateTime? smsSentAt;

  const NotificationRecipient({
    required this.id,
    required this.notificationId,
    required this.recipientId,
    required this.recipientName,
    required this.email,
    this.recipientPhone,
    required this.emailStatus,
    this.emailError,
    required this.whatsappStatus,
    this.whatsappError,
    required this.smsStatus,
    this.smsError,
    required this.createdAt,
    this.emailSentAt,
    this.whatsappSentAt,
    this.smsSentAt,
  });

  /// Get overall delivery status
  String getOverallStatus() {
    final statuses = [emailStatus, whatsappStatus, smsStatus];
    if (statuses.every((s) => s == DeliveryStatus.sent)) {
      return 'تم التسليم كاملاً';
    }
    if (statuses.any((s) => s == DeliveryStatus.sent)) {
      return 'تسليم جزئي';
    }
    if (statuses.every((s) => s == DeliveryStatus.failed)) {
      return 'فشل';
    }
    return 'قيد الانتظار';
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'notification_id': notificationId,
    'recipient_id': recipientId,
    'recipient_name': recipientName,
    'recipient_email': email,
    'recipient_phone': recipientPhone,
    'email_status': emailStatus,
    'email_error': emailError,
    'whatsapp_status': whatsappStatus,
    'whatsapp_error': whatsappError,
    'sms_status': smsStatus,
    'sms_error': smsError,
    'created_at': createdAt.toIso8601String(),
  };

  /// Create from JSON
  factory NotificationRecipient.fromJson(
    Map<String, dynamic> json,
  ) => NotificationRecipient(
    id: json['id'] as int,
    notificationId: json['notification_id'] as int,
    recipientId: json['recipient_id'] as int,
    recipientName: json['recipient_name'] as String? ?? 'غير معروف',
    email: json['recipient_email'] as String? ?? json['email'] as String? ?? '',
    recipientPhone: json['recipient_phone'] as String?,
    emailStatus: DeliveryStatusExtension.fromString(
      json['email_status'] as String? ?? 'pending',
    ),
    emailError: json['email_error'] as String?,
    whatsappStatus: DeliveryStatusExtension.fromString(
      json['whatsapp_status'] as String? ?? 'pending',
    ),
    whatsappError: json['whatsapp_error'] as String?,
    smsStatus: DeliveryStatusExtension.fromString(
      json['sms_status'] as String? ?? 'pending',
    ),
    smsError: json['sms_error'] as String?,
    createdAt: json['created_at'] != null
        ? DateTime.parse(json['created_at'] as String)
        : DateTime.now(),
    emailSentAt: json['email_sent_at'] != null
        ? DateTime.parse(json['email_sent_at'] as String)
        : null,
    whatsappSentAt: json['whatsapp_sent_at'] != null
        ? DateTime.parse(json['whatsapp_sent_at'] as String)
        : null,
    smsSentAt: json['sms_sent_at'] != null
        ? DateTime.parse(json['sms_sent_at'] as String)
        : null,
  );

  @override
  List<Object?> get props => [
    id,
    notificationId,
    recipientId,
    emailStatus,
    whatsappStatus,
    smsStatus,
  ];
}

/// Send notification request
class SendNotificationRequest {
  final String title;
  final String content;
  final List<NotificationChannel> channels;
  final AudienceType audienceType;
  final List<String> targetUserIds;
  final List<String> targetRoles;

  SendNotificationRequest({
    required this.title,
    required this.content,
    required this.channels,
    this.audienceType = AudienceType.all,
    this.targetUserIds = const [],
    this.targetRoles = const [],
  });

  /// Convert to JSON for API
  Map<String, dynamic> toJson() => {
    'title': title,
    'content': content,
    'channels': channels.map((ch) => _channelToString(ch)).toList(),
    'audience_type': _audienceTypeToString(audienceType),
    'target_user_ids': targetUserIds.isEmpty ? null : targetUserIds,
    'target_roles': targetRoles.isEmpty ? null : targetRoles,
  };

  static String _channelToString(NotificationChannel channel) {
    switch (channel) {
      case NotificationChannel.email:
        return 'Email';
      case NotificationChannel.whatsapp:
        return 'WhatsApp';
      case NotificationChannel.sms:
        return 'SMS';
    }
  }

  static String _audienceTypeToString(AudienceType type) {
    switch (type) {
      case AudienceType.all:
        return 'all';
      case AudienceType.roleBased:
        return 'role_based';
      case AudienceType.specificUsers:
        return 'specific_users';
    }
  }
}
