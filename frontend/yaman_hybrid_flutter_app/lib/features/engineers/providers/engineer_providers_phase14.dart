// ============================================================================
// PHASE 14: Engineer Management Riverpod Providers
// State management for engineers, tasks, and related operations
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/engineer_models_phase14.dart';
import '../services/engineer_service_phase14.dart' as engineer_service;

// ============================================================================
// SERVICE PROVIDERS
// ============================================================================

final engineerServiceProvider = Provider((ref) {
  return engineer_service.EngineerService();
});

// ============================================================================
// ENGINEER PROFILE PROVIDERS
// ============================================================================

// Get all engineers
final allEngineersProvider = FutureProvider.autoDispose<List<EngineerProfile>>((
  ref,
) async {
  final service = ref.watch(engineerServiceProvider);
  return service.getAllEngineers();
});

// Get engineer by ID
final engineerByIdProvider = FutureProvider.family<EngineerProfile, int>((
  ref,
  engineerId,
) async {
  final service = ref.watch(engineerServiceProvider);
  return service.getEngineerById(engineerId);
});

// Get top performing engineers
final topEngineersProvider = FutureProvider.autoDispose<List<EngineerProfile>>((
  ref,
) async {
  final service = ref.watch(engineerServiceProvider);
  return service.getTopEngineers();
});

// Get available engineers
final availableEngineersProvider =
    FutureProvider.autoDispose<List<EngineerProfile>>((ref) async {
      final service = ref.watch(engineerServiceProvider);
      return service.getAvailableEngineers();
    });

// Search engineers with filters
final searchEngineersProvider =
    FutureProvider.family<
      List<EngineerProfile>,
      ({
        String? specialization,
        String? expertiseLevel,
        bool? isAvailable,
        double? minRating,
      })
    >((ref, filters) async {
      final service = ref.watch(engineerServiceProvider);
      return service.searchEngineers(
        specialization: filters.specialization,
        expertiseLevel: filters.expertiseLevel,
        isAvailable: filters.isAvailable,
        minRating: filters.minRating,
      );
    });

// ============================================================================
// ENGINEER FORM STATE PROVIDERS
// ============================================================================

// Engineer creation form state
final engineerFormProvider = StateProvider<Map<String, dynamic>>((ref) => {});

// Update engineer form
final updateEngineerFormProvider = StateProvider<Map<String, dynamic>>(
  (ref) => {},
);

// ============================================================================
// ENGINEER SERVICES PROVIDERS
// ============================================================================

// Get services for specific engineer
final engineerServicesProvider =
    FutureProvider.family<List<EngineerService>, int>((ref, engineerId) async {
      final service = ref.watch(engineerServiceProvider);
      return service.getEngineerServices(engineerId);
    });

// Services assignment state
final assignServicesProvider = StateProvider<List<int>>((ref) => []);

// ============================================================================
// ENGINEER RATINGS PROVIDERS
// ============================================================================

// Get ratings for engineer
final engineerRatingsProvider =
    FutureProvider.family<List<EngineerRating>, int>((ref, engineerId) async {
      final service = ref.watch(engineerServiceProvider);
      return service.getEngineerRatings(engineerId);
    });

// Get average rating
final engineerAverageRatingProvider = FutureProvider.family<double, int>((
  ref,
  engineerId,
) async {
  final service = ref.watch(engineerServiceProvider);
  return service.getAverageRating(engineerId);
});

// ============================================================================
// ENGINEER PERFORMANCE PROVIDERS
// ============================================================================

// Get engineer performance metrics
final engineerPerformanceProvider =
    FutureProvider.family<EngineerPerformance, int>((ref, engineerId) async {
      final service = ref.watch(engineerServiceProvider);
      return service.getPerformance(engineerId);
    });

// Get performance score
final performanceScoreProvider = FutureProvider.family<double, int>((
  ref,
  engineerId,
) async {
  final service = ref.watch(engineerServiceProvider);
  return service.getPerformanceScore(engineerId);
});

// ============================================================================
// ENGINEER AVAILABILITY PROVIDERS
// ============================================================================

// Get availability schedule
final availabilityScheduleProvider =
    FutureProvider.family<List<EngineerAvailability>, int>((
      ref,
      engineerId,
    ) async {
      final service = ref.watch(engineerServiceProvider);
      return service.getAvailabilitySchedule(engineerId);
    });

// Check availability on specific day
final availabilityOnDayProvider =
    FutureProvider.family<bool, ({int engineerId, String dayOfWeek})>((
      ref,
      params,
    ) async {
      final service = ref.watch(engineerServiceProvider);
      return service.isAvailableOnDay(params.engineerId, params.dayOfWeek);
    });

// Availability form state
final availabilityFormProvider = StateProvider<Map<String, dynamic>>(
  (ref) => {},
);

// ============================================================================
// ENGINEER TASK ASSIGNMENT PROVIDERS
// ============================================================================

// Get tasks for engineer
final engineerTasksProvider =
    FutureProvider.family<List<EngineerTaskAssignment>, int>((
      ref,
      engineerId,
    ) async {
      final service = ref.watch(engineerServiceProvider);
      return service.getEngineerTasks(engineerId);
    });

// Get pending tasks
final pendingTasksProvider =
    FutureProvider.family<List<EngineerTaskAssignment>, int>((
      ref,
      engineerId,
    ) async {
      final service = ref.watch(engineerServiceProvider);
      return service.getPendingTasks(engineerId);
    });

// Get completed tasks count
final completedTasksCountProvider = FutureProvider.family<int, int>((
  ref,
  engineerId,
) async {
  final service = ref.watch(engineerServiceProvider);
  return service.getCompletedTasksCount(engineerId);
});

// Task status filter state
final taskStatusFilterProvider = StateProvider<String?>((ref) => null);

// ============================================================================
// ENGINEER NOTIFICATIONS PROVIDERS
// ============================================================================

// Get notifications for engineer
final engineerNotificationsProvider =
    FutureProvider.family<List<EngineerNotification>, int>((
      ref,
      engineerId,
    ) async {
      final service = ref.watch(engineerServiceProvider);
      return service.getNotifications(engineerId);
    });

// Get unread notifications count
final unreadNotificationsCountProvider = FutureProvider.family<int, int>((
  ref,
  engineerId,
) async {
  final service = ref.watch(engineerServiceProvider);
  final notifications = await service.getNotifications(engineerId);
  return notifications.where((n) => !n.isRead).length;
});

// ============================================================================
// ENGINEER CERTIFICATES PROVIDERS
// ============================================================================

// Get certificates for engineer
final engineerCertificatesProvider =
    FutureProvider.family<List<EngineerCertificate>, int>((
      ref,
      engineerId,
    ) async {
      final service = ref.watch(engineerServiceProvider);
      return service.getCertificates(engineerId);
    });

// Get valid certificates only
final validCertificatesProvider =
    FutureProvider.family<List<EngineerCertificate>, int>((
      ref,
      engineerId,
    ) async {
      final service = ref.watch(engineerServiceProvider);
      final certs = await service.getCertificates(engineerId);
      return certs.where((c) => c.isValid).toList();
    });

// ============================================================================
// STATISTICS & ANALYTICS PROVIDERS
// ============================================================================

// Get engineer statistics
final engineerStatisticsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
      final service = ref.watch(engineerServiceProvider);
      return service.getStatistics();
    });

// Get specialization statistics
final specializationStatsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final service = ref.watch(engineerServiceProvider);
      return service.getSpecializationStats();
    });

// ============================================================================
// ACTIONS & MUTATIONS
// ============================================================================

// Create engineer
final createEngineerProvider =
    FutureProvider.family<
      bool,
      ({
        String specialization,
        String expertiseLevel,
        int experienceYears,
        String? bioAr,
        String? bioEn,
      })
    >((ref, data) async {
      final service = ref.watch(engineerServiceProvider);
      final result = await service.createEngineer(
        specialization: data.specialization,
        expertiseLevel: data.expertiseLevel,
        experienceYears: data.experienceYears,
        bioAr: data.bioAr,
        bioEn: data.bioEn,
      );

      if (result) {
        ref.invalidate(allEngineersProvider);
      }
      return result;
    });

// Update engineer
final updateEngineerProvider =
    FutureProvider.family<
      bool,
      ({
        int engineerId,
        String? specialization,
        String? expertiseLevel,
        String? bioAr,
        String? bioEn,
        bool? isAvailable,
      })
    >((ref, data) async {
      final service = ref.watch(engineerServiceProvider);
      final result = await service.updateEngineer(
        engineerId: data.engineerId,
        specialization: data.specialization,
        expertiseLevel: data.expertiseLevel,
        bioAr: data.bioAr,
        bioEn: data.bioEn,
        isAvailable: data.isAvailable,
      );

      if (result) {
        ref.invalidate(engineerByIdProvider);
        ref.invalidate(allEngineersProvider);
      }
      return result;
    });

// Delete engineer
final deleteEngineerProvider = FutureProvider.family<bool, int>((
  ref,
  engineerId,
) async {
  final service = ref.watch(engineerServiceProvider);
  final result = await service.deleteEngineer(engineerId);

  if (result) {
    ref.invalidate(allEngineersProvider);
  }
  return result;
});

// Assign service to engineer
final assignServiceProvider =
    FutureProvider.family<
      bool,
      ({int engineerId, int serviceId, String proficiencyLevel})
    >((ref, data) async {
      final service = ref.watch(engineerServiceProvider);
      final result = await service.assignService(
        engineerId: data.engineerId,
        serviceId: data.serviceId,
        proficiencyLevel: data.proficiencyLevel,
      );

      if (result) {
        ref.invalidate(engineerServicesProvider);
      }
      return result;
    });

// Remove service from engineer
final removeServiceProvider =
    FutureProvider.family<bool, ({int engineerId, int serviceId})>((
      ref,
      data,
    ) async {
      final service = ref.watch(engineerServiceProvider);
      final result = await service.removeService(
        engineerId: data.engineerId,
        serviceId: data.serviceId,
      );

      if (result) {
        ref.invalidate(engineerServicesProvider);
      }
      return result;
    });

// Add rating
final addRatingProvider =
    FutureProvider.family<
      bool,
      ({int engineerId, double rating, String? reviewAr, String? reviewEn})
    >((ref, data) async {
      final service = ref.watch(engineerServiceProvider);
      final result = await service.addRating(
        engineerId: data.engineerId,
        rating: data.rating,
        reviewAr: data.reviewAr,
        reviewEn: data.reviewEn,
      );

      if (result) {
        ref.invalidate(engineerRatingsProvider);
        ref.invalidate(engineerAverageRatingProvider);
      }
      return result;
    });

// Set availability
final setAvailabilityProvider =
    FutureProvider.family<
      bool,
      ({
        int engineerId,
        String dayOfWeek,
        String startTime,
        String endTime,
        bool isAvailable,
      })
    >((ref, data) async {
      final service = ref.watch(engineerServiceProvider);
      final result = await service.setAvailability(
        engineerId: data.engineerId,
        dayOfWeek: data.dayOfWeek,
        startTime: data.startTime,
        endTime: data.endTime,
        isAvailable: data.isAvailable,
      );

      if (result) {
        ref.invalidate(availabilityScheduleProvider);
      }
      return result;
    });

// Update task status
final updateTaskStatusProvider =
    FutureProvider.family<
      bool,
      ({int taskId, String status, String? notes, String? qualityFeedback})
    >((ref, data) async {
      final service = ref.watch(engineerServiceProvider);
      return service.updateTaskStatus(
        taskId: data.taskId,
        status: data.status,
        notes: data.notes,
        qualityFeedback: data.qualityFeedback,
      );
    });

// Mark notification as read
final markNotificationAsReadProvider = FutureProvider.family<bool, int>((
  ref,
  notificationId,
) async {
  final service = ref.watch(engineerServiceProvider);
  return service.markNotificationAsRead(notificationId);
});

// Add certificate
final addCertificateProvider =
    FutureProvider.family<
      bool,
      ({
        int engineerId,
        String certificateNameAr,
        String certificateNameEn,
        DateTime issueDate,
        DateTime? expiryDate,
      })
    >((ref, data) async {
      final service = ref.watch(engineerServiceProvider);
      final result = await service.addCertificate(
        engineerId: data.engineerId,
        certificateNameAr: data.certificateNameAr,
        certificateNameEn: data.certificateNameEn,
        issueDate: data.issueDate,
        expiryDate: data.expiryDate,
      );

      if (result) {
        ref.invalidate(engineerCertificatesProvider);
      }
      return result;
    });

// ============================================================================
// UI STATE PROVIDERS
// ============================================================================

// Selected engineer ID for detail view
final selectedEngineerProvider = StateProvider<int?>((ref) => null);

// Engineers filter state
final engineersFilterProvider = StateProvider<Map<String, dynamic>>(
  (ref) => {},
);

// Loading state
final isLoadingProvider = StateProvider<bool>((ref) => false);

// Error message
final errorMessageProvider = StateProvider<String?>((ref) => null);

// Success message
final successMessageProvider = StateProvider<String?>((ref) => null);

// ============================================================================
// End of Phase 14: Engineer Management Providers
// ============================================================================
