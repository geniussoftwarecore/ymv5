// ================================
// إدارة الحالة للمحادثة الذكية
// AI Chat State Management - Riverpod Providers
// ================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_chat_models.dart';
import '../services/ai_chat_service.dart';

// ================================
// حالات بسيطة
// Simple State Providers
// ================================

/// مزود سجل المحادثات الحالي
final currentChatMessagesProvider = StateProvider<List<ChatMessage>>(
  (ref) => [],
);

/// مزود الجلسة الحالية
final currentSessionProvider = StateProvider<ChatSession?>((ref) => null);

/// مزود اللغة المختارة
final selectedLanguageProvider = StateProvider<String>((ref) => 'ar');

/// مزود حالة التحميل
final isChatLoadingProvider = StateProvider<bool>((ref) => false);

// ================================
// FutureProviders للبيانات
// ================================

/// مزود سجل محادثات المستخدم
final userChatHistoryProvider = FutureProvider.family<ChatHistory, int>((
  ref,
  userId,
) async {
  final service = ref.watch(aiChatServiceProvider);
  return await service.getUserChatHistory(userId: userId);
});

/// مزود محادثات أمر العمل
final orderChatHistoryProvider = FutureProvider.family<ChatHistory, int>((
  ref,
  orderId,
) async {
  final service = ref.watch(aiChatServiceProvider);
  return await service.getOrderChatHistory(orderId);
});

/// مزود جلسات المستخدم
final userSessionsProvider = FutureProvider.family<UserSession, int>((
  ref,
  userId,
) async {
  final service = ref.watch(aiChatServiceProvider);
  return await service.getUserSessions(userId);
});

/// مزود التحليلات
final analyticsProvider = FutureProvider.family<AnalyticsData, int>((
  ref,
  days,
) async {
  final service = ref.watch(aiChatServiceProvider);
  return await service.getDailyAnalytics(days: days);
});

// ================================
// StreamProviders لتحديثات فورية
// ================================

/// مزود تحديثات المحادثة بشكل دوري
final chatUpdatesStreamProvider = StreamProvider<List<ChatMessage>>((
  ref,
) async* {
  final userId = ref.watch(currentSessionProvider)?.userId ?? 0;

  if (userId == 0) {
    yield [];
    return;
  }

  while (true) {
    try {
      final service = ref.watch(aiChatServiceProvider);
      final history = await service.getUserChatHistory(userId: userId);
      yield history.chats;
    } catch (e) {
      // تجاهل الأخطاء
    }

    // تحديث كل 5 ثوان
    await Future.delayed(const Duration(seconds: 5));
  }
});

// ================================
// حالات العمليات
// Operation State Classes
// ================================

class SendChatState {
  final bool isLoading;
  final bool success;
  final SendChatResponse? response;
  final String? error;

  SendChatState({
    this.isLoading = false,
    this.success = false,
    this.response,
    this.error,
  });

  SendChatState copyWith({
    bool? isLoading,
    bool? success,
    SendChatResponse? response,
    String? error,
  }) => SendChatState(
    isLoading: isLoading ?? this.isLoading,
    success: success ?? this.success,
    response: response ?? this.response,
    error: error ?? this.error,
  );
}

class SendNotificationState {
  final bool isLoading;
  final bool success;
  final NotificationResponse? response;
  final String? error;

  SendNotificationState({
    this.isLoading = false,
    this.success = false,
    this.response,
    this.error,
  });

  SendNotificationState copyWith({
    bool? isLoading,
    bool? success,
    NotificationResponse? response,
    String? error,
  }) => SendNotificationState(
    isLoading: isLoading ?? this.isLoading,
    success: success ?? this.success,
    response: response ?? this.response,
    error: error ?? this.error,
  );
}

// ================================
// StateNotifiers للعمليات المعقدة
// ================================

/// StateNotifier لإرسال الرسائل
class SendChatNotifier extends StateNotifier<SendChatState> {
  final Ref ref;

  SendChatNotifier(this.ref) : super(SendChatState());

  Future<void> sendMessage(SendChatRequest request) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final service = ref.read(aiChatServiceProvider);
      final response = await service.sendChatMessage(request);

      if (response.success) {
        // إضافة الرسالة إلى السجل
        final messages = ref.read(currentChatMessagesProvider);
        final newMessage = ChatMessage(
          chatId: response.chatId,
          userId: request.userId,
          messageText: request.messageText,
          replyText: response.replyText,
          modelUsed: response.modelUsed,
          tokensUsed: response.tokensUsed,
          responseTimeMs: response.responseTimeMs,
          language: request.language,
          role: request.role,
          createdAt: response.createdAt,
        );

        ref.read(currentChatMessagesProvider.notifier).state = [
          ...messages,
          newMessage,
        ];

        state = state.copyWith(
          isLoading: false,
          success: true,
          response: response,
        );
      } else {
        state = state.copyWith(isLoading: false, error: 'فشل في إرسال الرسالة');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = SendChatState();
  }
}

/// مزود StateNotifier لإرسال الرسائل
final sendChatProvider = StateNotifierProvider<SendChatNotifier, SendChatState>(
  (ref) => SendChatNotifier(ref),
);

/// StateNotifier لإرسال الإشعارات
class SendNotificationNotifier extends StateNotifier<SendNotificationState> {
  final Ref ref;

  SendNotificationNotifier(this.ref) : super(SendNotificationState());

  Future<void> sendNotification(NotificationRequest request) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final service = ref.read(aiChatServiceProvider);
      final response = await service.sendNotification(request);

      if (response.success) {
        state = state.copyWith(
          isLoading: false,
          success: true,
          response: response,
        );
      } else {
        state = state.copyWith(isLoading: false, error: 'فشل في إرسال الإشعار');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = SendNotificationState();
  }
}

/// مزود StateNotifier لإرسال الإشعارات
final sendNotificationProvider =
    StateNotifierProvider<SendNotificationNotifier, SendNotificationState>(
      (ref) => SendNotificationNotifier(ref),
    );
