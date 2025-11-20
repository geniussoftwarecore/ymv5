// ============================================================================
// PHASE 12: Work Order Providers - Riverpod State Management
// المرحلة 12: مزودات إدارة الحالة
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/work_order_models_phase12.dart';
import '../../../core/api/api_constants.dart';

// ============================================================================
// SERVICE PROVIDERS
// ============================================================================

final dioProvider = Provider<Dio>((ref) {
  // 🔧 UPDATED: Now uses configurable APIConstants
  // Change APIConstants.baseUrl in api_constants.dart for different environments
  return Dio(
    BaseOptions(
      baseUrl: '${APIConstants.baseUrl}:8003', // Work Order Management Service
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
});

// ============================================================================
// SUBTASKS PROVIDERS
// ============================================================================

// Get all subtasks for a work order
final workOrderSubtasksProvider = FutureProvider.family<List<Subtask>, int>((
  ref,
  workOrderId,
) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get(
      '/$workOrderId/subtasks',
      options: Options(
        headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
      ),
    );
    final data = response.data as List;
    return data
        .map((item) => Subtask.fromJson(item as Map<String, dynamic>))
        .toList();
  } catch (e) {
    throw Exception('خطأ في جلب المهام الفرعية: $e');
  }
});

// Get single subtask with history
final subtaskDetailProvider = FutureProvider.family<Subtask, int>((
  ref,
  subtaskId,
) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get(
      '/subtasks/$subtaskId',
      options: Options(
        headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
      ),
    );
    return Subtask.fromJson(response.data as Map<String, dynamic>);
  } catch (e) {
    throw Exception('خطأ في جلب تفاصيل المهمة: $e');
  }
});

// Get engineer's subtasks
final engineerSubtasksProvider = FutureProvider.family<List<Subtask>, int>((
  ref,
  engineerId,
) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get(
      '/engineer/$engineerId/subtasks',
      options: Options(
        headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
      ),
    );
    final data = response.data as List;
    return data
        .map((item) => Subtask.fromJson(item as Map<String, dynamic>))
        .toList();
  } catch (e) {
    throw Exception('خطأ في جلب مهام المهندس: $e');
  }
});

// Get overdue subtasks
final overdueSubtasksProvider = FutureProvider<List<Subtask>>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get(
      '/overdue',
      options: Options(
        headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
      ),
    );
    final data = response.data as List;
    return data
        .map((item) => Subtask.fromJson(item as Map<String, dynamic>))
        .toList();
  } catch (e) {
    throw Exception('خطأ في جلب المهام المتأخرة: $e');
  }
});

// Get postponed subtasks
final postponedSubtasksProvider = FutureProvider<List<Subtask>>((ref) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get(
      '/postponed',
      options: Options(
        headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
      ),
    );
    final data = response.data as List;
    return data
        .map((item) => Subtask.fromJson(item as Map<String, dynamic>))
        .toList();
  } catch (e) {
    throw Exception('خطأ في جلب المهام المؤجلة: $e');
  }
});

// Create subtask form state
final createSubtaskFormProvider = StateProvider<Map<String, dynamic>>((ref) {
  return {
    'title': '',
    'description': '',
    'assigned_to': null,
    'due_date': null,
    'priority': SubtaskPriority.medium,
    'estimated_duration': null,
  };
});

// Update subtask status form state
final subtaskStatusFormProvider = StateProvider<Map<String, dynamic>>((ref) {
  return {
    'status': null,
    'reason': '',
    'actual_duration': null,
    'postponement_reason': '',
    'postponed_until': null,
  };
});

// ============================================================================
// SIGNATURES PROVIDERS
// ============================================================================

// Get all signatures for a work order
final workOrderSignaturesProvider = FutureProvider.family<List<Signature>, int>(
  (ref, workOrderId) async {
    final dio = ref.watch(dioProvider);
    try {
      final response = await dio.get(
        '/$workOrderId/signatures',
        options: Options(
          headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
        ),
      );
      final data = response.data as List;
      return data
          .map((item) => Signature.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب التوقيعات: $e');
    }
  },
);

// Create signature form state
final createSignatureFormProvider = StateProvider<Map<String, dynamic>>((ref) {
  return {
    'signer_role': '',
    'signature_type': SignatureType.completion,
    'signature_image_url': null,
    'signature_data': null,
    'device_info': null,
    'location_data': null,
  };
});

// Verify signature form state
final verifySignatureFormProvider = StateProvider<Map<String, dynamic>>((ref) {
  return {
    'verification_method': VerificationMethod.otp,
    'verification_code': '',
    'notes': '',
  };
});

// ============================================================================
// WORK ORDER COMPLETION STATUS PROVIDER
// ============================================================================

final workOrderCompletionProvider =
    FutureProvider.family<WorkOrderCompletionStatus, int>((
      ref,
      workOrderId,
    ) async {
      final dio = ref.watch(dioProvider);
      try {
        final response = await dio.get(
          '/$workOrderId/completion-status',
          options: Options(
            headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
          ),
        );
        return WorkOrderCompletionStatus.fromJson(
          response.data as Map<String, dynamic>,
        );
      } catch (e) {
        throw Exception('خطأ في جلب حالة الإكمال: $e');
      }
    });

// Check if work order can be closed
final canCloseWorkOrderProvider = FutureProvider.family<bool, int>((
  ref,
  workOrderId,
) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get(
      '/$workOrderId/can-close',
      options: Options(
        headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
      ),
    );
    return response.data['can_close'] ?? false;
  } catch (e) {
    return false;
  }
});

// ============================================================================
// ENGINEER WORKLOAD PROVIDER
// ============================================================================

final engineerWorkloadProvider = FutureProvider.family<EngineerWorkload, int>((
  ref,
  engineerId,
) async {
  final dio = ref.watch(dioProvider);
  try {
    final response = await dio.get(
      '/engineer/$engineerId/workload',
      options: Options(
        headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
      ),
    );
    return EngineerWorkload.fromJson(response.data as Map<String, dynamic>);
  } catch (e) {
    throw Exception('خطأ في جلب عبء المهندس: $e');
  }
});

// ============================================================================
// WEBSOCKET PROVIDERS
// ============================================================================

// WebSocket connection state
final webSocketConnectedProvider = StateProvider<bool>((ref) => false);

// WebSocket messages stream
final webSocketMessagesProvider =
    StateNotifierProvider<
      WebSocketNotifier,
      AsyncValue<List<WebSocketMessage>>
    >((ref) {
      return WebSocketNotifier(ref);
    });

class WebSocketNotifier
    extends StateNotifier<AsyncValue<List<WebSocketMessage>>> {
  final Ref ref;

  WebSocketNotifier(this.ref) : super(const AsyncValue.data([]));

  void addMessage(WebSocketMessage message) {
    state = state.whenData((messages) => [...messages, message]);
  }

  void clearMessages() {
    state = const AsyncValue.data([]);
  }
}

// ============================================================================
// HISTORY PROVIDERS
// ============================================================================

// Get work order state history
final workOrderHistoryProvider =
    FutureProvider.family<List<SubtaskStatusHistory>, int>((
      ref,
      workOrderId,
    ) async {
      final dio = ref.watch(dioProvider);
      try {
        final response = await dio.get(
          '/$workOrderId/history',
          options: Options(
            headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
          ),
        );
        final data = response.data as List;
        return data
            .map(
              (item) =>
                  SubtaskStatusHistory.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      } catch (e) {
        throw Exception('خطأ في جلب السجل: $e');
      }
    });

// ============================================================================
// ACTION PROVIDERS
// ============================================================================

// Create subtask action
final createSubtaskActionProvider =
    FutureProvider.family<Subtask, (int, Map<String, dynamic>)>((
      ref,
      params,
    ) async {
      final workOrderId = params.$1;
      final data = params.$2;
      final dio = ref.watch(dioProvider);

      try {
        final response = await dio.post(
          '/$workOrderId/subtasks',
          data: data,
          options: Options(
            headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
          ),
        );

        // Invalidate related providers
        ref.invalidate(workOrderSubtasksProvider(workOrderId));
        ref.invalidate(workOrderCompletionProvider(workOrderId));

        return Subtask.fromJson(response.data as Map<String, dynamic>);
      } catch (e) {
        throw Exception('خطأ في إنشاء المهمة الفرعية: $e');
      }
    });

// Update subtask status action
final updateSubtaskStatusActionProvider =
    FutureProvider.family<Subtask, (int, Map<String, dynamic>)>((
      ref,
      params,
    ) async {
      final subtaskId = params.$1;
      final data = params.$2;
      final dio = ref.watch(dioProvider);

      try {
        final response = await dio.patch(
          '/subtasks/$subtaskId/status',
          data: data,
          options: Options(
            headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
          ),
        );

        // Get the subtask to find work order ID for invalidation
        ref.invalidate(subtaskDetailProvider(subtaskId));

        return Subtask.fromJson(response.data as Map<String, dynamic>);
      } catch (e) {
        throw Exception('خطأ في تحديث حالة المهمة: $e');
      }
    });

// Create signature action
final createSignatureActionProvider =
    FutureProvider.family<Signature, (int, Map<String, dynamic>)>((
      ref,
      params,
    ) async {
      final workOrderId = params.$1;
      final data = params.$2;
      final dio = ref.watch(dioProvider);

      try {
        final response = await dio.post(
          '/$workOrderId/signatures',
          data: data,
          options: Options(
            headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
          ),
        );

        ref.invalidate(workOrderSignaturesProvider(workOrderId));
        ref.invalidate(workOrderCompletionProvider(workOrderId));

        return Signature.fromJson(response.data as Map<String, dynamic>);
      } catch (e) {
        throw Exception('خطأ في إنشاء التوقيع: $e');
      }
    });

// Verify signature action
final verifySignatureActionProvider =
    FutureProvider.family<Signature, (int, Map<String, dynamic>)>((
      ref,
      params,
    ) async {
      final signatureId = params.$1;
      final data = params.$2;
      final dio = ref.watch(dioProvider);

      try {
        final response = await dio.post(
          '/signatures/$signatureId/verify',
          data: data,
          options: Options(
            headers: {'Authorization': 'Bearer ${ref.read(tokenProvider)}'},
          ),
        );

        return Signature.fromJson(response.data as Map<String, dynamic>);
      } catch (e) {
        throw Exception('خطأ في التحقق من التوقيع: $e');
      }
    });

// ============================================================================
// TOKEN PROVIDER (from RBAC)
// ============================================================================

final tokenProvider = Provider<String>((ref) {
  // Get token from shared preferences or auth provider
  return 'placeholder_token';
});

// ============================================================================
// FILTER PROVIDERS
// ============================================================================

// Subtask filters
final subtaskFilterProvider = StateProvider<Map<String, dynamic>>((ref) {
  return {'status': null, 'priority': null, 'search': '', 'sortBy': 'dueDate'};
});

// Signature filters
final signatureFilterProvider = StateProvider<Map<String, dynamic>>((ref) {
  return {'type': null, 'isVerified': null, 'role': null};
});

// ============================================================================
// COMPUTED PROVIDERS
// ============================================================================

// Sorted and filtered subtasks
final filteredSubtasksProvider =
    Provider.family<AsyncValue<List<Subtask>>, int>((ref, workOrderId) {
      final allSubtasks = ref.watch(workOrderSubtasksProvider(workOrderId));
      final filters = ref.watch(subtaskFilterProvider);

      return allSubtasks.whenData((subtasks) {
        var filtered = subtasks;

        // Apply status filter
        if (filters['status'] != null) {
          filtered = filtered
              .where((s) => s.status == filters['status'])
              .toList();
        }

        // Apply priority filter
        if (filters['priority'] != null) {
          filtered = filtered
              .where((s) => s.priority == filters['priority'])
              .toList();
        }

        // Apply search
        if ((filters['search'] as String).isNotEmpty) {
          final search = filters['search'] as String;
          filtered = filtered
              .where(
                (s) =>
                    s.title.contains(search) || s.taskNumber.contains(search),
              )
              .toList();
        }

        // Apply sorting
        switch (filters['sortBy']) {
          case 'dueDate':
            filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
            break;
          case 'priority':
            filtered.sort(
              (a, b) => a.priority.index.compareTo(b.priority.index),
            );
            break;
          case 'status':
            filtered.sort((a, b) => a.status.index.compareTo(b.status.index));
            break;
        }

        return filtered;
      });
    });

// Count subtasks by status
final subtaskCountByStatusProvider =
    Provider.family<AsyncValue<Map<SubtaskStatus, int>>, int>((
      ref,
      workOrderId,
    ) {
      final subtasks = ref.watch(workOrderSubtasksProvider(workOrderId));

      return subtasks.whenData((tasks) {
        final counts = <SubtaskStatus, int>{};
        for (final task in tasks) {
          counts[task.status] = (counts[task.status] ?? 0) + 1;
        }
        return counts;
      });
    });

// ============================================================================
// AUTO REFRESH PROVIDERS
// ============================================================================

// Auto-refresh work order data every 30 seconds
final autoRefreshProvider = Provider<Duration>((ref) {
  return const Duration(seconds: 30);
});

// ============================================================================
// ERROR HANDLING PROVIDER
// ============================================================================

final errorProvider = StateProvider<String?>((ref) => null);

// Helper to handle errors
Future<T> handleAsyncError<T>(
  Future<T> Function() operation,
  WidgetRef ref,
) async {
  try {
    return await operation();
  } catch (e) {
    ref.read(errorProvider.notifier).state = e.toString();
    rethrow;
  }
}
