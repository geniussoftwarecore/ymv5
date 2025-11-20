// Notification Providers - State Management with Riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository.dart';

// ============================================================================
// NOTIFICATION REPOSITORY PROVIDER
// ============================================================================

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  return NotificationRepository(dio: dio);
});

// ============================================================================
// NOTIFICATIONS LIST PROVIDER
// ============================================================================

class NotificationsNotifier extends StateNotifier<List<Notification>> {
  final NotificationRepository repository;

  NotificationsNotifier(this.repository) : super([]);

  /// Fetch notifications
  Future<Map<String, dynamic>> fetchNotifications({int page = 1}) async {
    final result = await repository.getNotifications(page: page, pageSize: 10);
    if (result['success']) {
      state = result['notifications'];
      return {
        'success': true,
        'total': result['total'],
        'page': result['page'],
      };
    }
    return result;
  }

  /// Add new notification to list
  void addNotification(Notification notification) {
    state = [notification, ...state];
  }

  /// Clear list
  void clear() {
    state = [];
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<Notification>>((ref) {
      final repository = ref.watch(notificationRepositoryProvider);
      return NotificationsNotifier(repository);
    });

// ============================================================================
// NOTIFICATION SEND FORM STATE
// ============================================================================

class NotificationFormState {
  final String title;
  final String content;
  final List<NotificationChannel> channels;
  final AudienceType audienceType;
  final List<int>? audienceIds;
  final List<String>? targetRoles;
  final bool isLoading;
  final String? error;
  final String? successMessage;

  NotificationFormState({
    this.title = '',
    this.content = '',
    this.channels = const [],
    this.audienceType = AudienceType.all,
    this.audienceIds,
    this.targetRoles,
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  NotificationFormState copyWith({
    String? title,
    String? content,
    List<NotificationChannel>? channels,
    AudienceType? audienceType,
    List<int>? audienceIds,
    List<String>? targetRoles,
    bool? isLoading,
    String? error,
    String? successMessage,
  }) => NotificationFormState(
    title: title ?? this.title,
    content: content ?? this.content,
    channels: channels ?? this.channels,
    audienceType: audienceType ?? this.audienceType,
    audienceIds: audienceIds ?? this.audienceIds,
    targetRoles: targetRoles ?? this.targetRoles,
    isLoading: isLoading ?? this.isLoading,
    error: error,
    successMessage: successMessage,
  );

  /// Validate form
  String? validate() {
    if (title.isEmpty) return 'العنوان مطلوب';
    if (content.isEmpty) return 'المحتوى مطلوب';
    if (channels.isEmpty) return 'يجب اختيار قناة واحدة على الأقل';
    return null;
  }
}

class NotificationFormNotifier extends StateNotifier<NotificationFormState> {
  final NotificationRepository repository;

  NotificationFormNotifier(this.repository) : super(NotificationFormState());

  /// Update title
  void setTitle(String title) {
    state = state.copyWith(title: title);
  }

  /// Update content
  void setContent(String content) {
    state = state.copyWith(content: content);
  }

  /// Toggle channel
  void toggleChannel(NotificationChannel channel) {
    final channels = List<NotificationChannel>.from(state.channels);
    if (channels.contains(channel)) {
      channels.remove(channel);
    } else {
      channels.add(channel);
    }
    state = state.copyWith(channels: channels);
  }

  /// Set audience type
  void setAudienceType(AudienceType type) {
    state = state.copyWith(audienceType: type);
  }

  /// Set audience IDs
  void setAudienceIds(List<int> ids) {
    state = state.copyWith(audienceIds: ids);
  }

  /// Set target roles
  void setTargetRoles(List<String> roles) {
    state = state.copyWith(targetRoles: roles);
  }

  /// Send notification
  Future<bool> sendNotification(SendNotificationRequest? request) async {
    final finalRequest =
        request ??
        SendNotificationRequest(
          title: state.title,
          content: state.content,
          channels: state.channels,
          audienceType: state.audienceType,
          targetUserIds:
              state.audienceIds?.map((id) => id.toString()).toList() ?? [],
          targetRoles: state.targetRoles ?? [],
        );

    state = state.copyWith(isLoading: true, error: null);

    final result = await repository.sendNotification(finalRequest);

    if (result['success']) {
      state = state.copyWith(
        isLoading: false,
        successMessage: 'تم إرسال الإشعار بنجاح',
        title: '',
        content: '',
        channels: [],
        audienceType: AudienceType.all,
        audienceIds: [],
        targetRoles: [],
      );
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        error: result['message'] ?? 'فشل إرسال الإشعار',
      );
      return false;
    }
  }

  /// Reset form
  void resetForm() {
    state = NotificationFormState();
  }

  /// Clear message
  void clearMessage() {
    state = state.copyWith(error: null, successMessage: null);
  }
}

final notificationFormProvider =
    StateNotifierProvider<NotificationFormNotifier, NotificationFormState>((
      ref,
    ) {
      final repository = ref.watch(notificationRepositoryProvider);
      return NotificationFormNotifier(repository);
    });

// Alias for the form notifier
final notificationFormNotifierProvider = notificationFormProvider;

// ============================================================================
// NOTIFICATION RECIPIENTS PROVIDER
// ============================================================================

final notificationRecipientsProvider =
    FutureProvider.family<List<NotificationRecipient>, int>((
      ref,
      notificationId,
    ) async {
      final repository = ref.watch(notificationRepositoryProvider);
      final result = await repository.getNotificationRecipients(notificationId);
      if (result['success']) {
        return result['recipients'];
      }
      throw Exception(result['message'] ?? 'فشل جلب بيانات المستقبلين');
    });

// ============================================================================
// PAGINATION PROVIDER
// ============================================================================

final notificationPageProvider = StateProvider<int>((ref) => 1);

final paginatedNotificationsProvider =
    FutureProvider.family<Map<String, dynamic>, int>((ref, page) async {
      final repository = ref.watch(notificationRepositoryProvider);
      final result = await repository.getNotifications(
        page: page,
        pageSize: 10,
      );
      if (result['success']) {
        return {
          'notifications': result['notifications'],
          'total': result['total'],
          'page': result['page'],
        };
      }
      throw Exception(result['message'] ?? 'فشل جلب الإشعارات');
    });

// ============================================================================
// NOTIFICATIONS LIST PROVIDER (للاستخدام في NotificationsList widget)
// ============================================================================

final notificationsListProvider = FutureProvider<List<Notification>>((
  ref,
) async {
  final repository = ref.watch(notificationRepositoryProvider);
  final result = await repository.getNotifications(page: 1, pageSize: 20);
  if (result['success']) {
    final notifications = result['notifications'] as List<dynamic>;
    return notifications
        .map((n) => Notification.fromJson(n as Map<String, dynamic>))
        .toList();
  }
  throw Exception(result['message'] ?? 'فشل جلب الإشعارات');
});
