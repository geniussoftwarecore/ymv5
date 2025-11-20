// ============================================================================
// PHASE 17: Chat Module - Dart Models
// Complete data models for chat system
// ============================================================================

import 'package:equatable/equatable.dart';

// ============================================================================
// ENUMS
// ============================================================================

enum ChatMessageType {
  text,
  image,
  file,
  aiResponse,
  system,
  workOrderNotification,
  inspectionNotification,
  salesNotification,
}

enum ChatRoomType { oneToOne, group, aiSupport, teamDiscussion, workOrderChat }

enum ChatMessageStatus { sent, delivered, read, failed }

enum ChatRoomStatus { active, archived, closed }

// ============================================================================
// EXTENSIONS FOR DISPLAY NAMES
// ============================================================================

extension ChatMessageTypeExtension on ChatMessageType {
  String get displayName {
    switch (this) {
      case ChatMessageType.text:
        return 'نص | Text';
      case ChatMessageType.image:
        return 'صورة | Image';
      case ChatMessageType.file:
        return 'ملف | File';
      case ChatMessageType.aiResponse:
        return 'رد ذكي | AI Response';
      case ChatMessageType.system:
        return 'نظام | System';
      case ChatMessageType.workOrderNotification:
        return 'إشعار أمر عمل | Work Order';
      case ChatMessageType.inspectionNotification:
        return 'إشعار فحص | Inspection';
      case ChatMessageType.salesNotification:
        return 'إشعار مبيعات | Sales';
    }
  }

  String get value {
    return toString().split('.').last;
  }
}

extension ChatRoomTypeExtension on ChatRoomType {
  String get displayName {
    switch (this) {
      case ChatRoomType.oneToOne:
        return 'محادثة شخصية | Direct Message';
      case ChatRoomType.group:
        return 'مجموعة | Group';
      case ChatRoomType.aiSupport:
        return 'دعم ذكي | AI Support';
      case ChatRoomType.teamDiscussion:
        return 'نقاش فريقي | Team Discussion';
      case ChatRoomType.workOrderChat:
        return 'محادثة أمر عمل | Work Order Chat';
    }
  }

  String get icon {
    switch (this) {
      case ChatRoomType.oneToOne:
        return '💬';
      case ChatRoomType.group:
        return '👥';
      case ChatRoomType.aiSupport:
        return '🤖';
      case ChatRoomType.teamDiscussion:
        return '💼';
      case ChatRoomType.workOrderChat:
        return '⚙️';
    }
  }
}

extension ChatMessageStatusExtension on ChatMessageStatus {
  String get displayName {
    switch (this) {
      case ChatMessageStatus.sent:
        return 'مرسل | Sent';
      case ChatMessageStatus.delivered:
        return 'تم التسليم | Delivered';
      case ChatMessageStatus.read:
        return 'تم القراءة | Read';
      case ChatMessageStatus.failed:
        return 'فشل | Failed';
    }
  }

  String get icon {
    switch (this) {
      case ChatMessageStatus.sent:
        return '✓';
      case ChatMessageStatus.delivered:
        return '✓✓';
      case ChatMessageStatus.read:
        return '✓✓';
      case ChatMessageStatus.failed:
        return '✗';
    }
  }
}

// ============================================================================
// ATTACHMENT MODEL
// ============================================================================

class ChatAttachment extends Equatable {
  final int id;
  final String fileName;
  final int fileSize;
  final String fileType;
  final String fileUrl;
  final String? thumbnailUrl;
  final int uploadedById;
  final DateTime createdAt;

  const ChatAttachment({
    required this.id,
    required this.fileName,
    required this.fileSize,
    required this.fileType,
    required this.fileUrl,
    this.thumbnailUrl,
    required this.uploadedById,
    required this.createdAt,
  });

  factory ChatAttachment.fromJson(Map<String, dynamic> json) {
    return ChatAttachment(
      id: json['id'] as int,
      fileName: json['file_name'] as String,
      fileSize: json['file_size'] as int,
      fileType: json['file_type'] as String,
      fileUrl: json['file_url'] as String,
      thumbnailUrl: json['thumbnail_url'] as String?,
      uploadedById: json['uploaded_by_id'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'file_name': fileName,
    'file_size': fileSize,
    'file_type': fileType,
    'file_url': fileUrl,
    'thumbnail_url': thumbnailUrl,
    'uploaded_by_id': uploadedById,
    'created_at': createdAt.toIso8601String(),
  };

  String get fileSizeDisplay {
    if (fileSize < 1024) return '${fileSize}B';
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)}KB';
    }
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  @override
  List<Object?> get props => [id, fileName, fileUrl, createdAt];
}

// ============================================================================
// PARTICIPANT MODEL
// ============================================================================

class ChatParticipant extends Equatable {
  final int id;
  final int chatRoomId;
  final int userId;
  final bool isAdmin;
  final bool isMuted;
  final DateTime? lastReadAt;
  final int unreadCount;
  final DateTime joinedAt;
  final DateTime? leftAt;
  final bool isActive;
  final DateTime createdAt;

  const ChatParticipant({
    required this.id,
    required this.chatRoomId,
    required this.userId,
    required this.isAdmin,
    required this.isMuted,
    this.lastReadAt,
    required this.unreadCount,
    required this.joinedAt,
    this.leftAt,
    required this.isActive,
    required this.createdAt,
  });

  factory ChatParticipant.fromJson(Map<String, dynamic> json) {
    return ChatParticipant(
      id: json['id'] as int,
      chatRoomId: json['chat_room_id'] as int,
      userId: json['user_id'] as int,
      isAdmin: json['is_admin'] as bool? ?? false,
      isMuted: json['is_muted'] as bool? ?? false,
      lastReadAt: json['last_read_at'] != null
          ? DateTime.parse(json['last_read_at'] as String)
          : null,
      unreadCount: json['unread_count'] as int? ?? 0,
      joinedAt: DateTime.parse(json['joined_at'] as String),
      leftAt: json['left_at'] != null
          ? DateTime.parse(json['left_at'] as String)
          : null,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'chat_room_id': chatRoomId,
    'user_id': userId,
    'is_admin': isAdmin,
    'is_muted': isMuted,
    'last_read_at': lastReadAt?.toIso8601String(),
    'unread_count': unreadCount,
    'joined_at': joinedAt.toIso8601String(),
    'left_at': leftAt?.toIso8601String(),
    'is_active': isActive,
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [id, chatRoomId, userId, isActive, unreadCount];
}

// ============================================================================
// CHAT MESSAGE MODEL
// ============================================================================

class ChatMessage extends Equatable {
  final int id;
  final int chatRoomId;
  final int senderId;
  final String? content;
  final ChatMessageType messageType;
  final ChatMessageStatus status;
  final bool isAiGenerated;
  final String? aiModel;
  final double? aiConfidence;
  final String? attachmentUrl;
  final String? attachmentName;
  final int? attachmentSize;
  final String? attachmentType;
  final int? replyToId;
  final Map<String, List<int>>? reactions;
  final int? workOrderId;
  final int? inspectionId;
  final int editCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? editedById;
  final List<ChatAttachment> attachments;

  const ChatMessage({
    required this.id,
    required this.chatRoomId,
    required this.senderId,
    this.content,
    required this.messageType,
    required this.status,
    required this.isAiGenerated,
    this.aiModel,
    this.aiConfidence,
    this.attachmentUrl,
    this.attachmentName,
    this.attachmentSize,
    this.attachmentType,
    this.replyToId,
    this.reactions,
    this.workOrderId,
    this.inspectionId,
    required this.editCount,
    required this.createdAt,
    required this.updatedAt,
    this.editedById,
    this.attachments = const [],
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    ChatMessageType messageType = ChatMessageType.text;
    switch (json['message_type'] as String?) {
      case 'image':
        messageType = ChatMessageType.image;
        break;
      case 'file':
        messageType = ChatMessageType.file;
        break;
      case 'ai_response':
        messageType = ChatMessageType.aiResponse;
        break;
      case 'system':
        messageType = ChatMessageType.system;
        break;
      case 'work_order_notification':
        messageType = ChatMessageType.workOrderNotification;
        break;
      case 'inspection_notification':
        messageType = ChatMessageType.inspectionNotification;
        break;
      case 'sales_notification':
        messageType = ChatMessageType.salesNotification;
        break;
      default:
        messageType = ChatMessageType.text;
    }

    ChatMessageStatus status = ChatMessageStatus.sent;
    switch (json['status'] as String?) {
      case 'delivered':
        status = ChatMessageStatus.delivered;
        break;
      case 'read':
        status = ChatMessageStatus.read;
        break;
      case 'failed':
        status = ChatMessageStatus.failed;
        break;
      default:
        status = ChatMessageStatus.sent;
    }

    return ChatMessage(
      id: json['id'] as int,
      chatRoomId: json['chat_room_id'] as int,
      senderId: json['sender_id'] as int,
      content: json['content'] as String?,
      messageType: messageType,
      status: status,
      isAiGenerated: json['is_ai_generated'] as bool? ?? false,
      aiModel: json['ai_model'] as String?,
      aiConfidence: (json['ai_confidence'] as num?)?.toDouble(),
      attachmentUrl: json['attachment_url'] as String?,
      attachmentName: json['attachment_name'] as String?,
      attachmentSize: json['attachment_size'] as int?,
      attachmentType: json['attachment_type'] as String?,
      replyToId: json['reply_to_id'] as int?,
      reactions: (json['reactions'] as Map<String, dynamic>?)?.map(
        (key, value) => MapEntry(key, List<int>.from(value as List)),
      ),
      workOrderId: json['work_order_id'] as int?,
      inspectionId: json['inspection_id'] as int?,
      editCount: json['edit_count'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      editedById: json['edited_by_id'] as int?,
      attachments:
          (json['attachments'] as List?)
              ?.map((a) => ChatAttachment.fromJson(a))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'chat_room_id': chatRoomId,
    'sender_id': senderId,
    'content': content,
    'message_type': messageType.value,
    'status': status.name,
    'is_ai_generated': isAiGenerated,
    'ai_model': aiModel,
    'ai_confidence': aiConfidence,
    'attachment_url': attachmentUrl,
    'attachment_name': attachmentName,
    'reply_to_id': replyToId,
    'work_order_id': workOrderId,
    'inspection_id': inspectionId,
    'edit_count': editCount,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'edited_by_id': editedById,
    'attachments': attachments.map((a) => a.toJson()).toList(),
  };

  bool get isFromMe => false; // Set dynamically in UI

  bool get isRead => status == ChatMessageStatus.read;

  bool get isEdited => editCount > 0;

  String get timeDisplay {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inSeconds < 60) return 'الآن | Now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}د';
    if (difference.inHours < 24) return '${difference.inHours}س';
    if (difference.inDays == 1) return 'أمس | Yesterday';
    if (difference.inDays < 7) return '${difference.inDays}أ';

    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  @override
  List<Object?> get props => [
    id,
    chatRoomId,
    senderId,
    content,
    status,
    createdAt,
  ];
}

// ============================================================================
// CHAT ROOM MODEL
// ============================================================================

class ChatRoom extends Equatable {
  final int id;
  final String name;
  final String? description;
  final ChatRoomType type;
  final ChatRoomStatus status;
  final int createdById;
  final int participantCount;
  final DateTime? lastMessageAt;
  final String? lastMessageText;
  final bool isPinned;
  final bool isFavorite;
  final int unreadCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? archivedAt;
  final int? workOrderId;
  final int? inspectionId;
  final List<ChatParticipant> participants;
  final List<ChatMessage> latestMessages;
  final int totalMessages;

  const ChatRoom({
    required this.id,
    required this.name,
    this.description,
    required this.type,
    required this.status,
    required this.createdById,
    required this.participantCount,
    this.lastMessageAt,
    this.lastMessageText,
    required this.isPinned,
    required this.isFavorite,
    required this.unreadCount,
    required this.createdAt,
    required this.updatedAt,
    this.archivedAt,
    this.workOrderId,
    this.inspectionId,
    this.participants = const [],
    this.latestMessages = const [],
    this.totalMessages = 0,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    ChatRoomType roomType = ChatRoomType.oneToOne;
    switch (json['type'] as String?) {
      case 'group':
        roomType = ChatRoomType.group;
        break;
      case 'ai_support':
        roomType = ChatRoomType.aiSupport;
        break;
      case 'team_discussion':
        roomType = ChatRoomType.teamDiscussion;
        break;
      case 'work_order_chat':
        roomType = ChatRoomType.workOrderChat;
        break;
      default:
        roomType = ChatRoomType.oneToOne;
    }

    ChatRoomStatus roomStatus = ChatRoomStatus.active;
    switch (json['status'] as String?) {
      case 'archived':
        roomStatus = ChatRoomStatus.archived;
        break;
      case 'closed':
        roomStatus = ChatRoomStatus.closed;
        break;
      default:
        roomStatus = ChatRoomStatus.active;
    }

    return ChatRoom(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      type: roomType,
      status: roomStatus,
      createdById: json['created_by_id'] as int,
      participantCount: json['participant_count'] as int? ?? 0,
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.parse(json['last_message_at'] as String)
          : null,
      lastMessageText: json['last_message_text'] as String?,
      isPinned: json['is_pinned'] as bool? ?? false,
      isFavorite: json['is_favorite'] as bool? ?? false,
      unreadCount: json['unread_count'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      archivedAt: json['archived_at'] != null
          ? DateTime.parse(json['archived_at'] as String)
          : null,
      workOrderId: json['work_order_id'] as int?,
      inspectionId: json['inspection_id'] as int?,
      participants:
          (json['participants'] as List?)
              ?.map((p) => ChatParticipant.fromJson(p))
              .toList() ??
          [],
      latestMessages:
          (json['latest_messages'] as List?)
              ?.map((m) => ChatMessage.fromJson(m))
              .toList() ??
          [],
      totalMessages: json['total_messages'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'type': type.name,
    'status': status.name,
    'created_by_id': createdById,
    'participant_count': participantCount,
    'last_message_at': lastMessageAt?.toIso8601String(),
    'last_message_text': lastMessageText,
    'is_pinned': isPinned,
    'is_favorite': isFavorite,
    'unread_count': unreadCount,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'archived_at': archivedAt?.toIso8601String(),
    'work_order_id': workOrderId,
    'inspection_id': inspectionId,
    'participants': participants.map((p) => p.toJson()).toList(),
    'latest_messages': latestMessages.map((m) => m.toJson()).toList(),
    'total_messages': totalMessages,
  };

  @override
  List<Object?> get props => [id, name, type, status, unreadCount];
}

// ============================================================================
// CHAT SETTINGS MODEL
// ============================================================================

class ChatSetting extends Equatable {
  final int id;
  final int userId;
  final int chatRoomId;
  final bool notificationsEnabled;
  final bool soundEnabled;
  final bool showReadReceipts;
  final bool showTypingIndicator;
  final bool autoDownloadMedia;
  final String downloadQuality;
  final bool allowScreenshots;

  const ChatSetting({
    required this.id,
    required this.userId,
    required this.chatRoomId,
    required this.notificationsEnabled,
    required this.soundEnabled,
    required this.showReadReceipts,
    required this.showTypingIndicator,
    required this.autoDownloadMedia,
    required this.downloadQuality,
    required this.allowScreenshots,
  });

  factory ChatSetting.fromJson(Map<String, dynamic> json) {
    return ChatSetting(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      chatRoomId: json['chat_room_id'] as int,
      notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
      soundEnabled: json['sound_enabled'] as bool? ?? true,
      showReadReceipts: json['show_read_receipts'] as bool? ?? true,
      showTypingIndicator: json['show_typing_indicator'] as bool? ?? true,
      autoDownloadMedia: json['auto_download_media'] as bool? ?? false,
      downloadQuality: json['download_quality'] as String? ?? 'standard',
      allowScreenshots: json['allow_screenshots'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'chat_room_id': chatRoomId,
    'notifications_enabled': notificationsEnabled,
    'sound_enabled': soundEnabled,
    'show_read_receipts': showReadReceipts,
    'show_typing_indicator': showTypingIndicator,
    'auto_download_media': autoDownloadMedia,
    'download_quality': downloadQuality,
    'allow_screenshots': allowScreenshots,
  };

  @override
  List<Object?> get props => [
    id,
    userId,
    chatRoomId,
    notificationsEnabled,
    soundEnabled,
  ];
}

// ============================================================================
// END OF MODELS
// ============================================================================
