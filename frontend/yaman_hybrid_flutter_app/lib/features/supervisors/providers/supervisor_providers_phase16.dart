// ============================================================================
// PHASE 16: SUPERVISOR MANAGEMENT PROVIDERS
// Riverpod providers for state management
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/supervisor_models_phase16.dart';
import '../services/supervisor_service_phase16.dart';

// ============================================================================
// SERVICE PROVIDER
// ============================================================================

final supervisorServiceProvider = Provider((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'http://localhost:8002',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  return SupervisorService(dio);
});

// ============================================================================
// SUPERVISOR PROFILE PROVIDERS
// ============================================================================

/// Get single supervisor by ID
final supervisorProvider = FutureProvider.family<SupervisorProfile, int>((
  ref,
  supervisorId,
) async {
  final service = ref.watch(supervisorServiceProvider);
  return service.getSupervisor(supervisorId);
});

/// Get supervisor by user ID
final supervisorByUserProvider = FutureProvider.family<SupervisorProfile, int>((
  ref,
  userId,
) async {
  final service = ref.watch(supervisorServiceProvider);
  return service.getSupervisorByUserId(userId);
});

/// Get all supervisors
final allSupervisorsProvider =
    FutureProvider.family<
      List<SupervisorProfile>,
      ({int skip, int limit, String? status})
    >((ref, params) async {
      final service = ref.watch(supervisorServiceProvider);
      return service.getAllSupervisors(
        skip: params.skip,
        limit: params.limit,
        status: params.status,
      );
    });

/// Current supervisor state notifier
class CurrentSupervisorNotifier extends StateNotifier<SupervisorProfile?> {
  final SupervisorService _service;

  CurrentSupervisorNotifier(this._service) : super(null);

  Future<void> loadSupervisor(int supervisorId) async {
    try {
      state = await _service.getSupervisor(supervisorId);
    } catch (e) {
      // Error loading supervisor
    }
  }

  Future<void> updateSupervisor({
    required int supervisorId,
    String? phone,
    String? department,
    String? status,
    String? signatureBase64,
    String? profileImageUrl,
  }) async {
    try {
      state = await _service.updateSupervisor(
        supervisorId,
        phone: phone,
        department: department,
        status: status,
        signatureBase64: signatureBase64,
        profileImageUrl: profileImageUrl,
      );
    } catch (e) {
      // Error updating supervisor
      rethrow;
    }
  }

  Future<void> suspend(int supervisorId) async {
    try {
      state = await _service.suspendSupervisor(supervisorId);
    } catch (e) {
      // Error suspending supervisor
      rethrow;
    }
  }

  Future<void> activate(int supervisorId) async {
    try {
      state = await _service.activateSupervisor(supervisorId);
    } catch (e) {
      // Error activating supervisor
      rethrow;
    }
  }
}

final currentSupervisorProvider =
    StateNotifierProvider<CurrentSupervisorNotifier, SupervisorProfile?>((ref) {
      final service = ref.watch(supervisorServiceProvider);
      return CurrentSupervisorNotifier(service);
    });

// ============================================================================
// SUPERVISOR ASSIGNMENTS PROVIDERS
// ============================================================================

/// Get supervisor team
final supervisorTeamProvider =
    FutureProvider.family<List<SupervisorAssignment>, int>((
      ref,
      supervisorId,
    ) async {
      final service = ref.watch(supervisorServiceProvider);
      return service.getSupervisorTeam(supervisorId);
    });

/// Get team size
final teamSizeProvider = FutureProvider.family<int, int>((
  ref,
  supervisorId,
) async {
  final service = ref.watch(supervisorServiceProvider);
  return service.getTeamSize(supervisorId);
});

/// Assign engineer to supervisor
Future<void> assignEngineer(
  WidgetRef ref,
  int supervisorId,
  int engineerId,
  String assignmentType, {
  String? description,
}) async {
  final service = ref.read(supervisorServiceProvider);
  await service.assignEngineer(
    supervisorId,
    engineerId: engineerId,
    assignmentType: assignmentType,
    description: description,
  );

  // Invalidate team provider
  ref.invalidate(supervisorTeamProvider(supervisorId));
  ref.invalidate(teamSizeProvider(supervisorId));
}

// ============================================================================
// SUPERVISOR TASKS PROVIDERS
// ============================================================================

/// Get supervisor tasks
final supervisorTasksProvider =
    FutureProvider.family<
      List<SupervisorTaskAssignment>,
      ({int supervisorId, String? status, String? taskType})
    >((ref, params) async {
      final service = ref.watch(supervisorServiceProvider);
      return service.getSupervisorTasks(
        params.supervisorId,
        status: params.status,
        taskType: params.taskType,
      );
    });

/// Get pending tasks
final pendingTasksProvider =
    FutureProvider.family<List<SupervisorTaskAssignment>, int>((
      ref,
      supervisorId,
    ) async {
      final service = ref.watch(supervisorServiceProvider);
      return service.getPendingTasks(supervisorId);
    });

/// Task count provider
final taskCountProvider =
    FutureProvider.family<int, ({int supervisorId, String? status})>((
      ref,
      params,
    ) async {
      final tasks = await ref.watch(
        supervisorTasksProvider((
          supervisorId: params.supervisorId,
          status: params.status,
          taskType: null,
        )).future,
      );
      return tasks.length;
    });

// ============================================================================
// SUPERVISOR APPROVALS PROVIDERS
// ============================================================================

/// Get pending approvals
final pendingApprovalsProvider =
    FutureProvider.family<List<SupervisorApproval>, int>((
      ref,
      supervisorId,
    ) async {
      final service = ref.watch(supervisorServiceProvider);
      return service.getPendingApprovals(supervisorId);
    });

/// Pending approvals count
final pendingApprovalsCountProvider = FutureProvider.family<int, int>((
  ref,
  supervisorId,
) async {
  final approvals = await ref.watch(
    pendingApprovalsProvider(supervisorId).future,
  );
  return approvals.length;
});

// ============================================================================
// PERFORMANCE METRICS PROVIDERS
// ============================================================================

/// Get today performance metrics
final todayPerformanceProvider =
    FutureProvider.family<SupervisorPerformanceMetrics, int>((
      ref,
      supervisorId,
    ) async {
      final service = ref.watch(supervisorServiceProvider);
      return service.getTodayPerformance(supervisorId);
    });

/// Get monthly performance metrics
final monthlyPerformanceProvider =
    FutureProvider.family<
      List<SupervisorPerformanceMetrics>,
      ({int supervisorId, int year, int month})
    >((ref, params) async {
      final service = ref.watch(supervisorServiceProvider);
      return service.getMonthlyPerformance(
        params.supervisorId,
        year: params.year,
        month: params.month,
      );
    });

// ============================================================================
// AUDIT AND ACTIVITY LOGS PROVIDERS
// ============================================================================

/// Get audit logs
final auditLogsProvider =
    FutureProvider.family<
      List<Map<String, dynamic>>,
      ({int supervisorId, int days, String? actionType})
    >((ref, params) async {
      final service = ref.watch(supervisorServiceProvider);
      return service.getAuditLogs(
        params.supervisorId,
        days: params.days,
        actionType: params.actionType,
      );
    });

/// Get recent activities
final recentActivitiesProvider =
    FutureProvider.family<
      List<Map<String, dynamic>>,
      ({int supervisorId, int limit})
    >((ref, params) async {
      final service = ref.watch(supervisorServiceProvider);
      return service.getRecentActivities(
        params.supervisorId,
        limit: params.limit,
      );
    });

// ============================================================================
// DASHBOARD PROVIDER
// ============================================================================

/// Get supervisor dashboard
final supervisorDashboardProvider =
    FutureProvider.family<Map<String, dynamic>, int>((ref, supervisorId) async {
      final service = ref.watch(supervisorServiceProvider);
      return service.getSupervisorDashboard(supervisorId);
    });

// ============================================================================
// FORM STATE NOTIFIERS
// ============================================================================

/// Create/Update supervisor form state
class SupervisorFormState {
  final int? supervisorId;
  final String phone;
  final String? department;
  final String? signatureBase64;
  final String? profileImageUrl;
  final String? status;
  final bool isLoading;
  final String? errorMessage;

  SupervisorFormState({
    this.supervisorId,
    this.phone = '',
    this.department,
    this.signatureBase64,
    this.profileImageUrl,
    this.status,
    this.isLoading = false,
    this.errorMessage,
  });

  SupervisorFormState copyWith({
    int? supervisorId,
    String? phone,
    String? department,
    String? signatureBase64,
    String? profileImageUrl,
    String? status,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SupervisorFormState(
      supervisorId: supervisorId ?? this.supervisorId,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      signatureBase64: signatureBase64 ?? this.signatureBase64,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class SupervisorFormNotifier extends StateNotifier<SupervisorFormState> {
  final SupervisorService _service;

  SupervisorFormNotifier(this._service) : super(SupervisorFormState());

  void setPhone(String phone) {
    state = state.copyWith(phone: phone);
  }

  void setDepartment(String? department) {
    state = state.copyWith(department: department);
  }

  void setSignature(String? signature) {
    state = state.copyWith(signatureBase64: signature);
  }

  void setProfileImage(String? image) {
    state = state.copyWith(profileImageUrl: image);
  }

  Future<bool> submit(int userId) async {
    state = state.copyWith(isLoading: true);
    try {
      await _service.createSupervisor(
        userId: userId,
        phone: state.phone,
        department: state.department,
        signatureBase64: state.signatureBase64,
        profileImageUrl: state.profileImageUrl,
      );
      state = state.copyWith(isLoading: false, errorMessage: null);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }
}

final supervisorFormProvider =
    StateNotifierProvider<SupervisorFormNotifier, SupervisorFormState>((ref) {
      final service = ref.watch(supervisorServiceProvider);
      return SupervisorFormNotifier(service);
    });

// ============================================================================
// FILTER AND SEARCH PROVIDERS
// ============================================================================

class FilterState {
  final String? status;
  final String? department;
  final bool? isVerified;
  final double? minRating;
  final int skip;
  final int limit;

  FilterState({
    this.status,
    this.department,
    this.isVerified,
    this.minRating,
    this.skip = 0,
    this.limit = 100,
  });

  FilterState copyWith({
    String? status,
    String? department,
    bool? isVerified,
    double? minRating,
    int? skip,
    int? limit,
  }) {
    return FilterState(
      status: status ?? this.status,
      department: department ?? this.department,
      isVerified: isVerified ?? this.isVerified,
      minRating: minRating ?? this.minRating,
      skip: skip ?? this.skip,
      limit: limit ?? this.limit,
    );
  }
}

final supervisorFilterProvider = StateProvider<FilterState>((ref) {
  return FilterState();
});

// ============================================================================
// REFRESH PROVIDERS
// ============================================================================

/// Refresh all supervisor data
void refreshAllSupervisorData(WidgetRef ref, int supervisorId) {
  ref.invalidate(supervisorProvider(supervisorId));
  ref.invalidate(supervisorTeamProvider(supervisorId));
  ref.invalidate(
    supervisorTasksProvider((
      supervisorId: supervisorId,
      status: null,
      taskType: null,
    )),
  );
  ref.invalidate(pendingTasksProvider(supervisorId));
  ref.invalidate(pendingApprovalsProvider(supervisorId));
  ref.invalidate(todayPerformanceProvider(supervisorId));
  ref.invalidate(
    recentActivitiesProvider((supervisorId: supervisorId, limit: 20)),
  );
  ref.invalidate(supervisorDashboardProvider(supervisorId));
}
