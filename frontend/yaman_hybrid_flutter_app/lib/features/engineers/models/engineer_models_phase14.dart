// ============================================================================
// PHASE 14: Engineer Management Models
// Dart/Equatable models for Engineer profiles and related data
// ============================================================================

import 'package:equatable/equatable.dart';

// ============================================================================
// ENUMS
// ============================================================================

enum ExpertiseLevel { beginner, intermediate, expert }

enum ProficiencyLevel { beginner, intermediate, expert }

enum TaskStatus { pending, inProgress, completed, cancelled }

enum NotificationType {
  newAssignment,
  ratingReceived,
  performanceAlert,
  systemMessage,
  taskUpdate,
}

enum NotificationSeverity { info, warning, critical }

extension ExpertiseLevelExtension on ExpertiseLevel {
  String toStringValue() {
    return toString().split('.').last;
  }

  String get displayName {
    switch (this) {
      case ExpertiseLevel.beginner:
        return 'مبتدئ';
      case ExpertiseLevel.intermediate:
        return 'متوسط';
      case ExpertiseLevel.expert:
        return 'خبير';
    }
  }
}

// ============================================================================
// MODELS
// ============================================================================

class EngineerProfile extends Equatable {
  final int id;
  final int userId;
  final String specialization;
  final ExpertiseLevel expertiseLevel;
  final String? certificationNumber;
  final DateTime? certificationExpiry;
  final int experienceYears;
  final String? profilePictureUrl;
  final String? profilePictureBase64;
  final String? bioAr;
  final String? bioEn;
  final double rating;
  final int totalRatings;
  final int totalTasksCompleted;
  final bool isAvailable;
  final Map<String, dynamic>? availabilityHours;
  final List<String>? languages;
  final List<Map<String, dynamic>>? certifications;
  final double performanceScore;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const EngineerProfile({
    required this.id,
    required this.userId,
    required this.specialization,
    required this.expertiseLevel,
    this.certificationNumber,
    this.certificationExpiry,
    required this.experienceYears,
    this.profilePictureUrl,
    this.profilePictureBase64,
    this.bioAr,
    this.bioEn,
    required this.rating,
    required this.totalRatings,
    required this.totalTasksCompleted,
    required this.isAvailable,
    this.availabilityHours,
    this.languages,
    this.certifications,
    required this.performanceScore,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isCertified =>
      certificationExpiry == null ||
      certificationExpiry!.isAfter(DateTime.now());

  String get expertiseLevelAr {
    switch (expertiseLevel) {
      case ExpertiseLevel.beginner:
        return 'مبتدئ';
      case ExpertiseLevel.intermediate:
        return 'متوسط';
      case ExpertiseLevel.expert:
        return 'خبير';
    }
  }

  factory EngineerProfile.fromJson(Map<String, dynamic> json) {
    return EngineerProfile(
      id: json['id'],
      userId: json['user_id'],
      specialization: json['specialization'],
      expertiseLevel: ExpertiseLevel.values.firstWhere(
        (e) => e.toStringValue() == json['expertise_level'],
        orElse: () => ExpertiseLevel.intermediate,
      ),
      certificationNumber: json['certification_number'],
      certificationExpiry: json['certification_expiry'] != null
          ? DateTime.parse(json['certification_expiry'])
          : null,
      experienceYears: json['experience_years'] ?? 0,
      profilePictureUrl: json['profile_picture_url'],
      profilePictureBase64: json['profile_picture_base64'],
      bioAr: json['bio_ar'],
      bioEn: json['bio_en'],
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: json['total_ratings'] ?? 0,
      totalTasksCompleted: json['total_tasks_completed'] ?? 0,
      isAvailable: json['is_available'] ?? true,
      availabilityHours: json['availability_hours'] as Map<String, dynamic>?,
      languages: (json['languages'] as List?)?.cast<String>(),
      certifications: (json['certifications'] as List?)
          ?.map((c) => c as Map<String, dynamic>)
          .toList(),
      performanceScore: (json['performance_score'] as num?)?.toDouble() ?? 0.0,
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'specialization': specialization,
    'expertise_level': expertiseLevel.toStringValue(),
    'certification_number': certificationNumber,
    'certification_expiry': certificationExpiry?.toIso8601String(),
    'experience_years': experienceYears,
    'profile_picture_url': profilePictureUrl,
    'profile_picture_base64': profilePictureBase64,
    'bio_ar': bioAr,
    'bio_en': bioEn,
    'rating': rating,
    'total_ratings': totalRatings,
    'total_tasks_completed': totalTasksCompleted,
    'is_available': isAvailable,
    'availability_hours': availabilityHours,
    'languages': languages,
    'certifications': certifications,
    'performance_score': performanceScore,
    'is_active': isActive,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  EngineerProfile copyWith({
    int? id,
    int? userId,
    String? specialization,
    ExpertiseLevel? expertiseLevel,
    String? certificationNumber,
    DateTime? certificationExpiry,
    int? experienceYears,
    String? profilePictureUrl,
    String? profilePictureBase64,
    String? bioAr,
    String? bioEn,
    double? rating,
    int? totalRatings,
    int? totalTasksCompleted,
    bool? isAvailable,
    Map<String, dynamic>? availabilityHours,
    List<String>? languages,
    List<Map<String, dynamic>>? certifications,
    double? performanceScore,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EngineerProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      specialization: specialization ?? this.specialization,
      expertiseLevel: expertiseLevel ?? this.expertiseLevel,
      certificationNumber: certificationNumber ?? this.certificationNumber,
      certificationExpiry: certificationExpiry ?? this.certificationExpiry,
      experienceYears: experienceYears ?? this.experienceYears,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      profilePictureBase64: profilePictureBase64 ?? this.profilePictureBase64,
      bioAr: bioAr ?? this.bioAr,
      bioEn: bioEn ?? this.bioEn,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      totalTasksCompleted: totalTasksCompleted ?? this.totalTasksCompleted,
      isAvailable: isAvailable ?? this.isAvailable,
      availabilityHours: availabilityHours ?? this.availabilityHours,
      languages: languages ?? this.languages,
      certifications: certifications ?? this.certifications,
      performanceScore: performanceScore ?? this.performanceScore,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    specialization,
    expertiseLevel,
    certificationNumber,
    certificationExpiry,
    experienceYears,
    profilePictureUrl,
    profilePictureBase64,
    bioAr,
    bioEn,
    rating,
    totalRatings,
    totalTasksCompleted,
    isAvailable,
    availabilityHours,
    languages,
    certifications,
    performanceScore,
    isActive,
    createdAt,
    updatedAt,
  ];
}

class EngineerService extends Equatable {
  final int id;
  final int engineerId;
  final int serviceId;
  final ProficiencyLevel proficiencyLevel;
  final int yearsOfExperience;
  final int totalCompleted;
  final double successRate;
  final DateTime assignedAt;
  final bool isActive;

  const EngineerService({
    required this.id,
    required this.engineerId,
    required this.serviceId,
    required this.proficiencyLevel,
    required this.yearsOfExperience,
    required this.totalCompleted,
    required this.successRate,
    required this.assignedAt,
    required this.isActive,
  });

  factory EngineerService.fromJson(Map<String, dynamic> json) {
    return EngineerService(
      id: json['id'],
      engineerId: json['engineer_id'],
      serviceId: json['service_id'],
      proficiencyLevel: ProficiencyLevel.values.firstWhere(
        (e) => e.toString().split('.').last == json['proficiency_level'],
        orElse: () => ProficiencyLevel.intermediate,
      ),
      yearsOfExperience: json['years_of_experience'] ?? 0,
      totalCompleted: json['total_completed'] ?? 0,
      successRate: (json['success_rate'] as num?)?.toDouble() ?? 100.0,
      assignedAt: DateTime.parse(json['assigned_at']),
      isActive: json['is_active'] ?? true,
    );
  }

  @override
  List<Object?> get props => [
    id,
    engineerId,
    serviceId,
    proficiencyLevel,
    yearsOfExperience,
    totalCompleted,
    successRate,
    assignedAt,
    isActive,
  ];
}

class EngineerRating extends Equatable {
  final int id;
  final int engineerId;
  final int customerId;
  final int? taskId;
  final double rating;
  final String? reviewAr;
  final String? reviewEn;
  final Map<String, dynamic>? reviewCategories;
  final bool isVerified;
  final DateTime createdAt;

  const EngineerRating({
    required this.id,
    required this.engineerId,
    required this.customerId,
    this.taskId,
    required this.rating,
    this.reviewAr,
    this.reviewEn,
    this.reviewCategories,
    required this.isVerified,
    required this.createdAt,
  });

  factory EngineerRating.fromJson(Map<String, dynamic> json) {
    return EngineerRating(
      id: json['id'],
      engineerId: json['engineer_id'],
      customerId: json['customer_id'],
      taskId: json['task_id'],
      rating: (json['rating'] as num).toDouble(),
      reviewAr: json['review_ar'],
      reviewEn: json['review_en'],
      reviewCategories: json['review_categories'] as Map<String, dynamic>?,
      isVerified: json['is_verified'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    engineerId,
    customerId,
    taskId,
    rating,
    reviewAr,
    reviewEn,
    reviewCategories,
    isVerified,
    createdAt,
  ];
}

class EngineerPerformance extends Equatable {
  final int id;
  final int engineerId;
  final int totalTasks;
  final int completedTasks;
  final int failedTasks;
  final double averageRating;
  final int completionTimeAvg;
  final double customerSatisfaction;
  final double onTimeCompletionRate;
  final double qualityScore;
  final double efficiencyScore;
  final double totalPerformanceScore;
  final double monthlyTargetAchievement;
  final List<String>? badges;
  final List<String>? achievements;
  final DateTime lastUpdated;

  const EngineerPerformance({
    required this.id,
    required this.engineerId,
    required this.totalTasks,
    required this.completedTasks,
    required this.failedTasks,
    required this.averageRating,
    required this.completionTimeAvg,
    required this.customerSatisfaction,
    required this.onTimeCompletionRate,
    required this.qualityScore,
    required this.efficiencyScore,
    required this.totalPerformanceScore,
    required this.monthlyTargetAchievement,
    this.badges,
    this.achievements,
    required this.lastUpdated,
  });

  String get performanceGrade {
    if (totalPerformanceScore >= 80) return 'A';
    if (totalPerformanceScore >= 60) return 'B';
    if (totalPerformanceScore >= 40) return 'C';
    return 'D';
  }

  String get performanceStatus {
    if (totalPerformanceScore >= 80) return 'ممتاز';
    if (totalPerformanceScore >= 60) return 'جيد';
    if (totalPerformanceScore >= 40) return 'متوسط';
    return 'يحتاج تحسين';
  }

  factory EngineerPerformance.fromJson(Map<String, dynamic> json) {
    return EngineerPerformance(
      id: json['id'],
      engineerId: json['engineer_id'],
      totalTasks: json['total_tasks'] ?? 0,
      completedTasks: json['completed_tasks'] ?? 0,
      failedTasks: json['failed_tasks'] ?? 0,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      completionTimeAvg: json['completion_time_avg'] ?? 0,
      customerSatisfaction:
          (json['customer_satisfaction'] as num?)?.toDouble() ?? 0.0,
      onTimeCompletionRate:
          (json['on_time_completion_rate'] as num?)?.toDouble() ?? 0.0,
      qualityScore: (json['quality_score'] as num?)?.toDouble() ?? 0.0,
      efficiencyScore: (json['efficiency_score'] as num?)?.toDouble() ?? 0.0,
      totalPerformanceScore:
          (json['total_performance_score'] as num?)?.toDouble() ?? 0.0,
      monthlyTargetAchievement:
          (json['monthly_target_achievement'] as num?)?.toDouble() ?? 0.0,
      badges: (json['badges'] as List?)?.cast<String>(),
      achievements: (json['achievements'] as List?)?.cast<String>(),
      lastUpdated: DateTime.parse(json['last_updated']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    engineerId,
    totalTasks,
    completedTasks,
    failedTasks,
    averageRating,
    completionTimeAvg,
    customerSatisfaction,
    onTimeCompletionRate,
    qualityScore,
    efficiencyScore,
    totalPerformanceScore,
    monthlyTargetAchievement,
    badges,
    achievements,
    lastUpdated,
  ];
}

class EngineerTaskAssignment extends Equatable {
  final int id;
  final int engineerId;
  final int workOrderId;
  final DateTime assignedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final TaskStatus status;
  final String? notes;
  final int? timeSpentMinutes;
  final String? qualityFeedback;

  const EngineerTaskAssignment({
    required this.id,
    required this.engineerId,
    required this.workOrderId,
    required this.assignedAt,
    this.startedAt,
    this.completedAt,
    required this.status,
    this.notes,
    this.timeSpentMinutes,
    this.qualityFeedback,
  });

  Duration? get duration {
    if (startedAt != null && completedAt != null) {
      return completedAt!.difference(startedAt!);
    }
    return null;
  }

  factory EngineerTaskAssignment.fromJson(Map<String, dynamic> json) {
    return EngineerTaskAssignment(
      id: json['id'],
      engineerId: json['engineer_id'],
      workOrderId: json['work_order_id'],
      assignedAt: DateTime.parse(json['assigned_at']),
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'])
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
      status: TaskStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      notes: json['notes'],
      timeSpentMinutes: json['time_spent_minutes'],
      qualityFeedback: json['quality_feedback'],
    );
  }

  @override
  List<Object?> get props => [
    id,
    engineerId,
    workOrderId,
    assignedAt,
    startedAt,
    completedAt,
    status,
    notes,
    timeSpentMinutes,
    qualityFeedback,
  ];
}

class EngineerNotification extends Equatable {
  final int id;
  final int engineerId;
  final NotificationType type;
  final String titleAr;
  final String titleEn;
  final String messageAr;
  final String messageEn;
  final NotificationSeverity severity;
  final int? relatedTaskId;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  const EngineerNotification({
    required this.id,
    required this.engineerId,
    required this.type,
    required this.titleAr,
    required this.titleEn,
    required this.messageAr,
    required this.messageEn,
    required this.severity,
    this.relatedTaskId,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  factory EngineerNotification.fromJson(Map<String, dynamic> json) {
    return EngineerNotification(
      id: json['id'],
      engineerId: json['engineer_id'],
      type: NotificationType.values.firstWhere(
        (e) =>
            e.toString().split('.').last ==
            json['notification_type'].replaceAll('_', ''),
        orElse: () => NotificationType.systemMessage,
      ),
      titleAr: json['title_ar'],
      titleEn: json['title_en'],
      messageAr: json['message_ar'],
      messageEn: json['message_en'],
      severity: NotificationSeverity.values.firstWhere(
        (e) => e.toString().split('.').last == json['severity'],
        orElse: () => NotificationSeverity.info,
      ),
      relatedTaskId: json['related_task_id'],
      isRead: json['is_read'] ?? false,
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    engineerId,
    type,
    titleAr,
    titleEn,
    messageAr,
    messageEn,
    severity,
    relatedTaskId,
    isRead,
    readAt,
    createdAt,
  ];
}

class EngineerCertificate extends Equatable {
  final int id;
  final int engineerId;
  final String certificateNameAr;
  final String certificateNameEn;
  final String? issuingAuthority;
  final DateTime issueDate;
  final DateTime? expiryDate;
  final String? certificateNumber;
  final String? certificateUrl;
  final bool isVerified;
  final bool isValid;
  final int? verifiedBy;
  final DateTime? verifiedAt;
  final DateTime createdAt;

  const EngineerCertificate({
    required this.id,
    required this.engineerId,
    required this.certificateNameAr,
    required this.certificateNameEn,
    this.issuingAuthority,
    required this.issueDate,
    this.expiryDate,
    this.certificateNumber,
    this.certificateUrl,
    required this.isVerified,
    required this.isValid,
    this.verifiedBy,
    this.verifiedAt,
    required this.createdAt,
  });

  factory EngineerCertificate.fromJson(Map<String, dynamic> json) {
    return EngineerCertificate(
      id: json['id'],
      engineerId: json['engineer_id'],
      certificateNameAr: json['certificate_name_ar'],
      certificateNameEn: json['certificate_name_en'],
      issuingAuthority: json['issuing_authority'],
      issueDate: DateTime.parse(json['issue_date']),
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'])
          : null,
      certificateNumber: json['certificate_number'],
      certificateUrl: json['certificate_url'],
      isVerified: json['is_verified'] ?? false,
      isValid: json['is_valid'] ?? true,
      verifiedBy: json['verified_by'],
      verifiedAt: json['verified_at'] != null
          ? DateTime.parse(json['verified_at'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    engineerId,
    certificateNameAr,
    certificateNameEn,
    issuingAuthority,
    issueDate,
    expiryDate,
    certificateNumber,
    certificateUrl,
    isVerified,
    isValid,
    verifiedBy,
    verifiedAt,
    createdAt,
  ];
}

class EngineerAvailability extends Equatable {
  final int id;
  final int engineerId;
  final String dayOfWeek;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAvailable;
  final String? notes;
  final DateTime createdAt;

  const EngineerAvailability({
    required this.id,
    required this.engineerId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
    this.notes,
    required this.createdAt,
  });

  factory EngineerAvailability.fromJson(Map<String, dynamic> json) {
    return EngineerAvailability(
      id: json['id'],
      engineerId: json['engineer_id'],
      dayOfWeek: json['day_of_week'],
      startTime: DateTime.parse(json['start_time']),
      endTime: DateTime.parse(json['end_time']),
      isAvailable: json['is_available'] ?? true,
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    engineerId,
    dayOfWeek,
    startTime,
    endTime,
    isAvailable,
    notes,
    createdAt,
  ];
}

// ============================================================================
// End of Phase 14: Engineer Management Models
// ============================================================================
