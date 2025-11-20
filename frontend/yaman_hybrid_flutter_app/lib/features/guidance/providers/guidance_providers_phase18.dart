// ============================================================================
// PHASE 18: Digital Guidance - Riverpod State Management
// 30+ providers for complete guidance system state management
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/guidance_models_phase18.dart';
import '../services/guidance_service_phase18.dart';

// ============================================================================
// SERVICE PROVIDER
// ============================================================================

/// Guidance service provider
final guidanceServiceProvider = Provider((ref) {
  return GuidanceService();
});

// ============================================================================
// INSTRUCTION PROVIDERS
// ============================================================================

/// Get guidance by ID
final guidanceProvider = FutureProvider.family<GuidanceInstruction, int>((
  ref,
  guidanceId,
) async {
  final service = ref.watch(guidanceServiceProvider);
  return service.getGuidance(guidanceId);
});

/// Get guidance by work order
final guidanceByWorkOrderProvider =
    FutureProvider.family<List<GuidanceInstruction>, int>((
      ref,
      workOrderId,
    ) async {
      final service = ref.watch(guidanceServiceProvider);
      return service.getGuidanceByWorkOrder(workOrderId);
    });

/// Get guidance by inspection
final guidanceByInspectionProvider =
    FutureProvider.family<List<GuidanceInstruction>, int>((
      ref,
      inspectionId,
    ) async {
      final service = ref.watch(guidanceServiceProvider);
      return service.getGuidanceByInspection(inspectionId);
    });

/// Create guidance instruction
final createGuidanceProvider = FutureProvider.autoDispose
    .family<
      GuidanceInstruction,
      (
        String,
        String?,
        String,
        String,
        int?,
        int?,
        List<String>,
        int?,
        bool,
        List<Map<String, dynamic>>,
      )
    >((ref, params) async {
      final service = ref.watch(guidanceServiceProvider);
      final instruction = await service.createGuidance(
        params.$1, // title
        params.$2, // description
        params.$3, // instructionType
        params.$4, // priority
        params.$5, // workOrderId
        params.$6, // inspectionId
        params.$7, // targetRoles
        params.$8, // durationMinutes
        params.$9, // isRequired
        params.$10, // steps
      );
      return instruction;
    });

/// Search guidance
final searchGuidanceProvider = FutureProvider.autoDispose
    .family<List<GuidanceInstruction>, String>((ref, query) async {
      final service = ref.watch(guidanceServiceProvider);
      return service.searchGuidance(query);
    });

// ============================================================================
// SESSION PROVIDERS
// ============================================================================

/// Get guidance session
final guidanceSessionProvider = FutureProvider.family<GuidanceSession, int>((
  ref,
  sessionId,
) async {
  final service = ref.watch(guidanceServiceProvider);
  return service.getSession(sessionId);
});

/// Get user's active sessions
final userActiveSessionsProvider = FutureProvider<List<GuidanceSession>>((
  ref,
) async {
  final service = ref.watch(guidanceServiceProvider);
  return service.getActiveUserSessions();
});

/// Get overdue sessions (supervisor)
final overdueSessionsProvider = FutureProvider<List<GuidanceSession>>((
  ref,
) async {
  final service = ref.watch(guidanceServiceProvider);
  return service.getOverdueSessions();
});

/// Assign guidance session
final assignGuidanceProvider = FutureProvider.autoDispose
    .family<
      GuidanceSession,
      (
        int, // guidanceId
        int, // assignedToId
        int?, // workOrderId
        int?, // inspectionId
      )
    >((ref, params) async {
      final service = ref.watch(guidanceServiceProvider);
      final session = await service.assignGuidance(
        params.$1,
        params.$2,
        workOrderId: params.$3,
        inspectionId: params.$4,
      );
      ref.invalidate(userActiveSessionsProvider);
      return session;
    });

// ============================================================================
// STEP EXECUTION PROVIDERS
// ============================================================================

/// State notifier for step execution
class StepExecutionNotifier extends StateNotifier<GuidanceStepExecution?> {
  final GuidanceService service;

  StepExecutionNotifier(this.service) : super(null);

  Future<void> startStep(int sessionId, int stepId) async {
    state = await service.startStep(sessionId, stepId);
  }

  Future<void> completeStep(
    int executionId, {
    String? comment,
    String? evidencePhoto,
    String? evidenceVideo,
  }) async {
    state = await service.completeStep(
      executionId,
      comment: comment,
      evidencePhoto: evidencePhoto,
      evidenceVideo: evidenceVideo,
    );
  }

  Future<void> failStep(int executionId, String reason) async {
    state = await service.failStep(executionId, reason);
  }

  Future<void> skipStep(int executionId, String reason) async {
    state = await service.skipStep(executionId, reason);
  }

  Future<void> validateStep(int executionId, String validationNotes) async {
    state = await service.validateStep(executionId, validationNotes);
  }
}

/// Step execution state provider
final stepExecutionProvider =
    StateNotifierProvider.autoDispose<
      StepExecutionNotifier,
      GuidanceStepExecution?
    >((ref) {
      final service = ref.watch(guidanceServiceProvider);
      return StepExecutionNotifier(service);
    });

// ============================================================================
// NOTIFICATION PROVIDERS
// ============================================================================

/// Get unread notifications
final unreadNotificationsProvider = FutureProvider<List<GuidanceNotification>>((
  ref,
) async {
  final service = ref.watch(guidanceServiceProvider);
  return service.getUnreadNotifications();
});

/// Mark notification as read
final markNotificationReadProvider = FutureProvider.autoDispose
    .family<void, int>((ref, notificationId) async {
      final service = ref.watch(guidanceServiceProvider);
      await service.markNotificationRead(notificationId);
      ref.invalidate(unreadNotificationsProvider);
    });

/// Unread notification count
final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(unreadNotificationsProvider);
  return notifications.when(
    data: (list) => list.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

// ============================================================================
// AUDIT LOG PROVIDERS
// ============================================================================

/// Get session audit logs
final sessionAuditLogsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, int>((
      ref,
      sessionId,
    ) async {
      final service = ref.watch(guidanceServiceProvider);
      return service.getSessionAuditLogs(sessionId);
    });

// ============================================================================
// LOCAL STATE PROVIDERS (UI State)
// ============================================================================

/// Current session being viewed
final currentSessionProvider = StateProvider<GuidanceSession?>((ref) => null);

/// Current step being executed
final currentStepProvider = StateProvider<GuidanceStep?>((ref) => null);

/// Message/comment input
final stepCommentProvider = StateProvider<String>((ref) => '');

/// Evidence photo URL
final evidencePhotoProvider = StateProvider<String?>((ref) => null);

/// Evidence video URL
final evidenceVideoProvider = StateProvider<String?>((ref) => null);

/// Skip reason
final skipReasonProvider = StateProvider<String>((ref) => '');

/// Fail reason
final failReasonProvider = StateProvider<String>((ref) => '');

/// Validation notes
final validationNotesProvider = StateProvider<String>((ref) => '');

/// Loading states
final isLoadingGuidanceProvider = StateProvider<bool>((ref) => false);
final isLoadingSessionProvider = StateProvider<bool>((ref) => false);
final isLoadingStepProvider = StateProvider<bool>((ref) => false);

// ============================================================================
// COMPUTED PROVIDERS
// ============================================================================

/// Current session progress percentage
final sessionProgressProvider = Provider<int>((ref) {
  final session = ref.watch(currentSessionProvider);
  if (session == null) return 0;
  return session.completionPercentage;
});

/// Current session remaining steps
final remainingStepsProvider = Provider<int>((ref) {
  final session = ref.watch(currentSessionProvider);
  if (session == null) return 0;
  return session.totalSteps - session.completedSteps;
});

/// Is current session complete
final isSessionCompleteProvider = Provider<bool>((ref) {
  final session = ref.watch(currentSessionProvider);
  if (session == null) return false;
  return session.isCompleted;
});

/// Is current session overdue
final isSessionOverdueProvider = Provider<bool>((ref) {
  final session = ref.watch(currentSessionProvider);
  if (session == null) return false;
  return session.isOverdue;
});

/// Total unread notifications
final totalUnreadProvider = Provider<int>((ref) {
  return ref.watch(unreadNotificationCountProvider);
});

/// Has any overdue sessions
final hasOverdueProvider = Provider<bool>((ref) {
  final sessions = ref.watch(overdueSessionsProvider);
  return sessions.when(
    data: (list) => list.isNotEmpty,
    loading: () => false,
    error: (_, __) => false,
  );
});

// ============================================================================
// CACHE INVALIDATION UTILITIES
// ============================================================================

/// Invalidate all guidance data
final invalidateAllGuidanceDataProvider = FutureProvider<void>((ref) async {
  ref.invalidate(guidanceByWorkOrderProvider);
  ref.invalidate(guidanceByInspectionProvider);
  ref.invalidate(userActiveSessionsProvider);
  ref.invalidate(overdueSessionsProvider);
  ref.invalidate(unreadNotificationsProvider);
  return;
});

/// Invalidate session data
final invalidateSessionDataProvider = FutureProvider.family<void, int>((
  ref,
  sessionId,
) async {
  ref.invalidate(guidanceSessionProvider);
  ref.invalidate(sessionAuditLogsProvider);
  ref.invalidate(userActiveSessionsProvider);
  return;
});

// ============================================================================
// FILTER AND SORT PROVIDERS
// ============================================================================

/// Active filter
final activePriorityFilterProvider = StateProvider<GuidancePriority?>(
  (ref) => null,
);

/// Active status filter
final activeStatusFilterProvider = StateProvider<GuidanceSessionStatus?>(
  (ref) => null,
);

/// Search query
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Sort order (ascending/descending)
final sortAscendingProvider = StateProvider<bool>((ref) => true);

// ============================================================================
// ANALYTICS PROVIDERS
// ============================================================================

/// Calculate completion time estimate
final completionTimeEstimateProvider = Provider<Duration>((ref) {
  final session = ref.watch(currentSessionProvider);
  if (session == null) return const Duration();

  final remainingMinutes = session.guidance?.durationMinutes ?? 0;
  final completedMinutes = session.actualDurationMinutes ?? 0;
  final totalMinutes = remainingMinutes + completedMinutes;

  return Duration(minutes: totalMinutes);
});

/// Session statistics
final sessionStatisticsProvider = Provider<Map<String, dynamic>>((ref) {
  final session = ref.watch(currentSessionProvider);
  if (session == null) return {};

  return {
    'total_steps': session.totalSteps,
    'completed_steps': session.completedSteps,
    'skipped_steps': session.skippedSteps,
    'failed_steps': session.failedSteps,
    'completion_percentage': session.completionPercentage,
    'duration_minutes': session.actualDurationMinutes,
    'is_overdue': session.isOverdue,
  };
});

// ============================================================================
// END OF PROVIDERS
// ============================================================================
