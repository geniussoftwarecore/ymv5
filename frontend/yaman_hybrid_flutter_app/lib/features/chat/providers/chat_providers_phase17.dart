// ============================================================================
// PHASE 17: Chat Module - Riverpod Providers
// State management for chat system
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/chat_models_phase17.dart';
import '../services/chat_service_phase17.dart';

// ============================================================================
// SERVICE PROVIDERS
// ============================================================================

/// Chat service instance provider
final chatServiceProvider = Provider<ChatService>((ref) {
  final dio = Dio();
  return ChatService(dio: dio);
});

// ============================================================================
// CHAT ROOMS PROVIDERS
// ============================================================================

/// Get user's chat rooms
final userChatRoomsProvider = FutureProvider.family<List<ChatRoom>, int>((
  ref,
  page,
) async {
  final chatService = ref.watch(chatServiceProvider);
  return chatService.getUserRooms(page: page, perPage: 20);
});

/// Selected chat room provider
final selectedChatRoomProvider = StateProvider<ChatRoom?>((ref) => null);

/// Get specific room details
final chatRoomDetailsProvider = FutureProvider.family<ChatRoom, int>((
  ref,
  roomId,
) async {
  final chatService = ref.watch(chatServiceProvider);
  return chatService.getRoomDetails(roomId);
});

/// Create new chat room notifier
class CreateChatRoomNotifier extends StateNotifier<AsyncValue<ChatRoom?>> {
  final ChatService chatService;

  CreateChatRoomNotifier(this.chatService) : super(const AsyncValue.data(null));

  Future<void> createRoom({
    required String name,
    String? description,
    required ChatRoomType type,
    List<int> participantIds = const [],
    int? workOrderId,
    int? inspectionId,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => chatService.createRoom(
        name: name,
        description: description,
        type: type,
        participantIds: participantIds,
        workOrderId: workOrderId,
        inspectionId: inspectionId,
      ),
    );
  }

  Future<void> createOneToOne(int otherUserId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => chatService.createOneToOneRoom(otherUserId),
    );
  }
}

final createChatRoomProvider =
    StateNotifierProvider<CreateChatRoomNotifier, AsyncValue<ChatRoom?>>((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return CreateChatRoomNotifier(chatService);
    });

/// Archive room notifier
class ArchiveRoomNotifier extends StateNotifier<AsyncValue<void>> {
  final ChatService chatService;

  ArchiveRoomNotifier(this.chatService) : super(const AsyncValue.data(null));

  Future<void> archiveRoom(int roomId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => chatService.archiveRoom(roomId));
  }
}

final archiveRoomProvider =
    StateNotifierProvider<ArchiveRoomNotifier, AsyncValue<void>>((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return ArchiveRoomNotifier(chatService);
    });

/// Search chat rooms
final searchChatRoomsProvider = FutureProvider.family<List<ChatRoom>, String>((
  ref,
  query,
) async {
  final chatService = ref.watch(chatServiceProvider);
  return chatService.searchRooms(query);
});

// ============================================================================
// CHAT MESSAGES PROVIDERS
// ============================================================================

/// Get room messages
final roomMessagesProvider = FutureProvider.family<List<ChatMessage>, int>((
  ref,
  roomId,
) async {
  final chatService = ref.watch(chatServiceProvider);
  return chatService.getRoomMessages(roomId, page: 1, perPage: 50);
});

/// Send message notifier
class SendMessageNotifier extends StateNotifier<AsyncValue<ChatMessage?>> {
  final ChatService chatService;

  SendMessageNotifier(this.chatService) : super(const AsyncValue.data(null));

  Future<void> sendMessage({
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
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => chatService.sendMessage(
        roomId: roomId,
        content: content,
        messageType: messageType,
        replyToId: replyToId,
        attachmentUrl: attachmentUrl,
        attachmentName: attachmentName,
        attachmentSize: attachmentSize,
        attachmentType: attachmentType,
        workOrderId: workOrderId,
        inspectionId: inspectionId,
      ),
    );
  }
}

final sendMessageProvider =
    StateNotifierProvider<SendMessageNotifier, AsyncValue<ChatMessage?>>((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return SendMessageNotifier(chatService);
    });

/// Edit message notifier
class EditMessageNotifier extends StateNotifier<AsyncValue<ChatMessage?>> {
  final ChatService chatService;

  EditMessageNotifier(this.chatService) : super(const AsyncValue.data(null));

  Future<void> editMessage(int messageId, String newContent) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => chatService.editMessage(messageId, newContent),
    );
  }
}

final editMessageProvider =
    StateNotifierProvider<EditMessageNotifier, AsyncValue<ChatMessage?>>((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return EditMessageNotifier(chatService);
    });

/// Delete message notifier
class DeleteMessageNotifier extends StateNotifier<AsyncValue<void>> {
  final ChatService chatService;

  DeleteMessageNotifier(this.chatService) : super(const AsyncValue.data(null));

  Future<void> deleteMessage(int messageId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => chatService.deleteMessage(messageId));
  }
}

final deleteMessageProvider =
    StateNotifierProvider<DeleteMessageNotifier, AsyncValue<void>>((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return DeleteMessageNotifier(chatService);
    });

/// Mark message as read notifier
class MarkReadNotifier extends StateNotifier<AsyncValue<void>> {
  final ChatService chatService;

  MarkReadNotifier(this.chatService) : super(const AsyncValue.data(null));

  Future<void> markMessageAsRead(int messageId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => chatService.markMessageAsRead(messageId),
    );
  }

  Future<void> markRoomAsRead(int roomId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => chatService.markRoomAsRead(roomId));
  }
}

final markReadProvider =
    StateNotifierProvider<MarkReadNotifier, AsyncValue<void>>((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return MarkReadNotifier(chatService);
    });

/// Add reaction notifier
class ReactionNotifier extends StateNotifier<AsyncValue<void>> {
  final ChatService chatService;

  ReactionNotifier(this.chatService) : super(const AsyncValue.data(null));

  Future<void> addReaction(int messageId, String emoji) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => chatService.addReaction(messageId, emoji),
    );
  }

  Future<void> removeReaction(int messageId, String emoji) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => chatService.removeReaction(messageId, emoji),
    );
  }
}

final reactionProvider =
    StateNotifierProvider<ReactionNotifier, AsyncValue<void>>((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return ReactionNotifier(chatService);
    });

// ============================================================================
// PARTICIPANT PROVIDERS
// ============================================================================

/// Get room participants
final roomParticipantsProvider =
    FutureProvider.family<List<ChatParticipant>, int>((ref, roomId) async {
      final chatService = ref.watch(chatServiceProvider);
      return chatService.getRoomParticipants(roomId);
    });

/// Add participant notifier
class AddParticipantNotifier
    extends StateNotifier<AsyncValue<ChatParticipant?>> {
  final ChatService chatService;

  AddParticipantNotifier(this.chatService) : super(const AsyncValue.data(null));

  Future<void> addParticipant(
    int roomId,
    int userId, {
    bool isAdmin = false,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => chatService.addParticipant(roomId, userId, isAdmin: isAdmin),
    );
  }
}

final addParticipantProvider =
    StateNotifierProvider<AddParticipantNotifier, AsyncValue<ChatParticipant?>>(
      (ref) {
        final chatService = ref.watch(chatServiceProvider);
        return AddParticipantNotifier(chatService);
      },
    );

/// Remove participant notifier
class RemoveParticipantNotifier extends StateNotifier<AsyncValue<void>> {
  final ChatService chatService;

  RemoveParticipantNotifier(this.chatService)
    : super(const AsyncValue.data(null));

  Future<void> removeParticipant(int roomId, int userId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => chatService.removeParticipant(roomId, userId),
    );
  }
}

final removeParticipantProvider =
    StateNotifierProvider<RemoveParticipantNotifier, AsyncValue<void>>((ref) {
      final chatService = ref.watch(chatServiceProvider);
      return RemoveParticipantNotifier(chatService);
    });

// ============================================================================
// SETTINGS PROVIDERS
// ============================================================================

/// Get room settings
final roomSettingsProvider = FutureProvider.family<ChatSetting, int>((
  ref,
  roomId,
) async {
  final chatService = ref.watch(chatServiceProvider);
  return chatService.getRoomSettings(roomId);
});

/// Update settings notifier
class UpdateSettingsNotifier extends StateNotifier<AsyncValue<ChatSetting?>> {
  final ChatService chatService;

  UpdateSettingsNotifier(this.chatService) : super(const AsyncValue.data(null));

  Future<void> updateSettings(
    int roomId, {
    bool? notificationsEnabled,
    bool? soundEnabled,
    bool? showReadReceipts,
    bool? showTypingIndicator,
    bool? autoDownloadMedia,
    String? downloadQuality,
    bool? allowScreenshots,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => chatService.updateRoomSettings(
        roomId,
        notificationsEnabled: notificationsEnabled,
        soundEnabled: soundEnabled,
        showReadReceipts: showReadReceipts,
        showTypingIndicator: showTypingIndicator,
        autoDownloadMedia: autoDownloadMedia,
        downloadQuality: downloadQuality,
        allowScreenshots: allowScreenshots,
      ),
    );
  }
}

final updateSettingsProvider =
    StateNotifierProvider<UpdateSettingsNotifier, AsyncValue<ChatSetting?>>((
      ref,
    ) {
      final chatService = ref.watch(chatServiceProvider);
      return UpdateSettingsNotifier(chatService);
    });

// ============================================================================
// STATISTICS PROVIDERS
// ============================================================================

/// Get user chat statistics
final userChatStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final chatService = ref.watch(chatServiceProvider);
  return chatService.getUserStats();
});

/// Get room statistics
final roomStatsProvider = FutureProvider.family<Map<String, dynamic>, int>((
  ref,
  roomId,
) async {
  final chatService = ref.watch(chatServiceProvider);
  return chatService.getRoomStats(roomId);
});

// ============================================================================
// LOCAL STATE PROVIDERS
// ============================================================================

/// Message input controller
final messageInputProvider = StateProvider<String>((ref) => '');

/// Draft messages per room
final draftMessagesProvider = StateProvider<Map<int, String>>((ref) => {});

/// Selected participant for new room
final selectedParticipantsProvider = StateProvider<List<int>>((ref) => []);

/// Chat room filter
final chatRoomFilterProvider = StateProvider<String>((ref) => '');

/// Typing indicator
final typingUsersProvider = StateProvider<Map<int, bool>>((ref) => {});

/// Message context menu
final selectedMessageProvider = StateProvider<int?>((ref) => null);

/// Unread count by room
final unreadCountProvider = StateProvider<Map<int, int>>((ref) => {});

// ============================================================================
// FAMILY PROVIDERS
// ============================================================================

/// Get single message
final singleMessageProvider = FutureProvider.family<ChatMessage, int>((
  ref,
  messageId,
) async {
  final chatService = ref.watch(chatServiceProvider);
  return chatService.getMessageDetails(messageId);
});

/// Check permission in room
final checkRoomPermissionProvider = Provider.family<bool, (int, String)>((
  ref,
  params,
) {
  // Implement permission checking logic
  return true;
});

// ============================================================================
// COMPUTED PROVIDERS
// ============================================================================

/// Total unread messages
final totalUnreadProvider = Provider<int>((ref) {
  final unreadCount = ref.watch(unreadCountProvider);
  return unreadCount.values.fold(0, (sum, count) => sum + count);
});

/// Has unread messages
final hasUnreadProvider = Provider<bool>((ref) {
  return ref.watch(totalUnreadProvider) > 0;
});

/// Active chats (from stats)
final activeChatsProvider = FutureProvider<int>((ref) async {
  try {
    final stats = await ref.watch(userChatStatsProvider.future);
    return stats['active_chats'] as int? ?? 0;
  } catch (e) {
    return 0;
  }
});

// ============================================================================
// FORM NOTIFIERS
// ============================================================================

/// Create room form notifier
class CreateRoomFormNotifier extends StateNotifier<Map<String, dynamic>> {
  CreateRoomFormNotifier()
    : super({
        'name': '',
        'description': '',
        'type': ChatRoomType.group,
        'participants': <int>[],
      });

  void setName(String name) => state = {...state, 'name': name};
  void setDescription(String description) =>
      state = {...state, 'description': description};
  void setType(ChatRoomType type) => state = {...state, 'type': type};
  void setParticipants(List<int> participants) =>
      state = {...state, 'participants': participants};

  void addParticipant(int userId) {
    final participants = List<int>.from(state['participants'] as List<int>);
    if (!participants.contains(userId)) {
      participants.add(userId);
      state = {...state, 'participants': participants};
    }
  }

  void removeParticipant(int userId) {
    final participants = List<int>.from(state['participants'] as List<int>);
    participants.removeWhere((id) => id == userId);
    state = {...state, 'participants': participants};
  }

  void reset() {
    state = {
      'name': '',
      'description': '',
      'type': ChatRoomType.group,
      'participants': <int>[],
    };
  }
}

final createRoomFormProvider =
    StateNotifierProvider<CreateRoomFormNotifier, Map<String, dynamic>>((ref) {
      return CreateRoomFormNotifier();
    });

// ============================================================================
// CACHE INVALIDATION HELPERS
// ============================================================================

/// Invalidate all chat data
void invalidateAllChatData(WidgetRef ref) {
  ref.invalidate(userChatRoomsProvider);
  ref.invalidate(userChatStatsProvider);
}

/// Invalidate room data
void invalidateRoomData(WidgetRef ref, int roomId) {
  ref.invalidate(chatRoomDetailsProvider(roomId));
  ref.invalidate(roomMessagesProvider(roomId));
  ref.invalidate(roomParticipantsProvider(roomId));
  ref.invalidate(roomStatsProvider(roomId));
}

// ============================================================================
// END OF PROVIDERS
// ============================================================================
