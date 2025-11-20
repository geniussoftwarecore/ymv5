// ============================================================================
// PHASE 16: SUPERVISOR MANAGEMENT MODELS
// Equatable domain models for supervisor management
// ============================================================================

import 'package:equatable/equatable.dart';

// ============================================================================
// ENUMS
// ============================================================================

enum SupervisorStatus {
  active('active', 'نشط'),
  inactive('inactive', 'غير نشط'),
  suspended('suspended', 'موقوف'),
  onLeave('on_leave', 'في إجازة');

  final String value;
  final String displayNameAr;

  const SupervisorStatus(this.value, this.displayNameAr);

  String get displayName => displayNameAr;
}

enum AssignmentType {
  teamLead('team_lead', '👨‍💼 قائد فريق'),
  qualityChecker('quality_checker', '🔍 فاحص جودة'),
  workOrderApprover('work_order_approver', '✅ معتمد أوامر عمل'),
  salesSupervisor('sales_supervisor', '🧑‍💼 مشرف مبيعات');

  final String value;
  final String displayNameAr;

  const AssignmentType(this.value, this.displayNameAr);

  String get displayName => displayNameAr;
}

enum TaskStatus {
  pending('pending', 'قيد الانتظار'),
  inProgress('in_progress', 'قيد المعالجة'),
  approved('approved', 'موافق عليه'),
  rejected('rejected', 'مرفوض'),
  completed('completed', 'مكتمل');

  final String value;
  final String displayNameAr;

  const TaskStatus(this.value, this.displayNameAr);

  String get displayName => displayNameAr;
}

enum TaskType {
  approval('approval', 'موافقة'),
  review('review', 'مراجعة'),
  qualityCheck('quality_check', 'فحص جودة'),
  signature('signature', 'توقيع'),
  deliveryApproval('delivery_approval', 'موافقة التسليم');

  final String value;
  final String displayNameAr;

  const TaskType(this.value, this.displayNameAr);

  String get displayName => displayNameAr;
}

enum ApprovalStatus {
  pending('pending', 'قيد الانتظار'),
  approved('approved', 'موافق عليه'),
  rejected('rejected', 'مرفوض'),
  onHold('on_hold', 'معلق');

  final String value;
  final String displayNameAr;

  const ApprovalStatus(this.value, this.displayNameAr);

  String get displayName => displayNameAr;
}

// ============================================================================
// SUPERVISOR PROFILE MODEL
// ============================================================================

class SupervisorProfile extends Equatable {
  final int id;
  final int userId;
  final String phone;
  final String? profileImageUrl;
  final String? digitalSignatureBase64;
  final String? department;
  final SupervisorStatus status;
  final bool isVerified;
  final bool isPublished;
  final int totalTasksAssigned;
  final int totalTasksCompleted;
  final int totalInspectionsApproved;
  final double averageRating;
  final DateTime? lastActivityAt;
  final DateTime? lastLoginAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SupervisorProfile({
    required this.id,
    required this.userId,
    required this.phone,
    this.profileImageUrl,
    this.digitalSignatureBase64,
    this.department,
    required this.status,
    required this.isVerified,
    required this.isPublished,
    required this.totalTasksAssigned,
    required this.totalTasksCompleted,
    required this.totalInspectionsApproved,
    required this.averageRating,
    this.lastActivityAt,
    this.lastLoginAt,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    phone,
    profileImageUrl,
    digitalSignatureBase64,
    department,
    status,
    isVerified,
    isPublished,
    totalTasksAssigned,
    totalTasksCompleted,
    totalInspectionsApproved,
    averageRating,
    lastActivityAt,
    lastLoginAt,
    createdAt,
    updatedAt,
  ];

  factory SupervisorProfile.fromJson(Map<String, dynamic> json) {
    return SupervisorProfile(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      phone: json['phone'] ?? '',
      profileImageUrl: json['profile_image_url'],
      digitalSignatureBase64: json['digital_signature_base64'],
      department: json['department'],
      status: SupervisorStatus.values.firstWhere(
        (e) => e.value == json['status'],
        orElse: () => SupervisorStatus.active,
      ),
      isVerified: json['is_verified'] ?? false,
      isPublished: json['is_published'] ?? false,
      totalTasksAssigned: json['total_tasks_assigned'] ?? 0,
      totalTasksCompleted: json['total_tasks_completed'] ?? 0,
      totalInspectionsApproved: json['total_inspections_approved'] ?? 0,
      averageRating: (json['average_rating'] ?? 0.0).toDouble(),
      lastActivityAt: json['last_activity_at'] != null
          ? DateTime.parse(json['last_activity_at'])
          : null,
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'])
          : null,
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'phone': phone,
    'profile_image_url': profileImageUrl,
    'digital_signature_base64': digitalSignatureBase64,
    'department': department,
    'status': status.value,
    'is_verified': isVerified,
    'is_published': isPublished,
    'total_tasks_assigned': totalTasksAssigned,
    'total_tasks_completed': totalTasksCompleted,
    'total_inspections_approved': totalInspectionsApproved,
    'average_rating': averageRating,
    'last_activity_at': lastActivityAt?.toIso8601String(),
    'last_login_at': lastLoginAt?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  SupervisorProfile copyWith({
    int? id,
    int? userId,
    String? phone,
    String? profileImageUrl,
    String? digitalSignatureBase64,
    String? department,
    SupervisorStatus? status,
    bool? isVerified,
    bool? isPublished,
    int? totalTasksAssigned,
    int? totalTasksCompleted,
    int? totalInspectionsApproved,
    double? averageRating,
    DateTime? lastActivityAt,
    DateTime? lastLoginAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SupervisorProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      digitalSignatureBase64:
          digitalSignatureBase64 ?? this.digitalSignatureBase64,
      department: department ?? this.department,
      status: status ?? this.status,
      isVerified: isVerified ?? this.isVerified,
      isPublished: isPublished ?? this.isPublished,
      totalTasksAssigned: totalTasksAssigned ?? this.totalTasksAssigned,
      totalTasksCompleted: totalTasksCompleted ?? this.totalTasksCompleted,
      totalInspectionsApproved:
          totalInspectionsApproved ?? this.totalInspectionsApproved,
      averageRating: averageRating ?? this.averageRating,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// ============================================================================
// SUPERVISOR ASSIGNMENT MODEL
// ============================================================================

class SupervisorAssignment extends Equatable {
  final int id;
  final int supervisorId;
  final int engineerId;
  final AssignmentType assignmentType;
  final String? description;
  final bool isActive;
  final DateTime assignedAt;
  final int? assignedBy;
  final DateTime? endedAt;

  const SupervisorAssignment({
    required this.id,
    required this.supervisorId,
    required this.engineerId,
    required this.assignmentType,
    this.description,
    required this.isActive,
    required this.assignedAt,
    this.assignedBy,
    this.endedAt,
  });

  @override
  List<Object?> get props => [
    id,
    supervisorId,
    engineerId,
    assignmentType,
    description,
    isActive,
    assignedAt,
    assignedBy,
    endedAt,
  ];

  factory SupervisorAssignment.fromJson(Map<String, dynamic> json) {
    return SupervisorAssignment(
      id: json['id'] ?? 0,
      supervisorId: json['supervisor_id'] ?? 0,
      engineerId: json['engineer_id'] ?? 0,
      assignmentType: AssignmentType.values.firstWhere(
        (e) => e.value == json['assignment_type'],
        orElse: () => AssignmentType.teamLead,
      ),
      description: json['description'],
      isActive: json['is_active'] ?? true,
      assignedAt: DateTime.parse(
        json['assigned_at'] ?? DateTime.now().toIso8601String(),
      ),
      assignedBy: json['assigned_by'],
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'supervisor_id': supervisorId,
    'engineer_id': engineerId,
    'assignment_type': assignmentType.value,
    'description': description,
    'is_active': isActive,
    'assigned_at': assignedAt.toIso8601String(),
    'assigned_by': assignedBy,
    'ended_at': endedAt?.toIso8601String(),
  };
}

// ============================================================================
// SUPERVISOR TASK ASSIGNMENT MODEL
// ============================================================================

class SupervisorTaskAssignment extends Equatable {
  final int id;
  final int supervisorId;
  final int workOrderId;
  final int? inspectionId;
  final TaskType taskType;
  final TaskStatus status;
  final String? notes;
  final String? rejectionReason;
  final DateTime? completedAt;
  final int? completedBy;
  final DateTime? signedAt;
  final String? signatureBase64;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SupervisorTaskAssignment({
    required this.id,
    required this.supervisorId,
    required this.workOrderId,
    this.inspectionId,
    required this.taskType,
    required this.status,
    this.notes,
    this.rejectionReason,
    this.completedAt,
    this.completedBy,
    this.signedAt,
    this.signatureBase64,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    supervisorId,
    workOrderId,
    inspectionId,
    taskType,
    status,
    notes,
    rejectionReason,
    completedAt,
    completedBy,
    signedAt,
    signatureBase64,
    createdAt,
    updatedAt,
  ];

  factory SupervisorTaskAssignment.fromJson(Map<String, dynamic> json) {
    return SupervisorTaskAssignment(
      id: json['id'] ?? 0,
      supervisorId: json['supervisor_id'] ?? 0,
      workOrderId: json['work_order_id'] ?? 0,
      inspectionId: json['inspection_id'],
      taskType: TaskType.values.firstWhere(
        (e) => e.value == json['task_type'],
        orElse: () => TaskType.approval,
      ),
      status: TaskStatus.values.firstWhere(
        (e) => e.value == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      notes: json['notes'],
      rejectionReason: json['rejection_reason'],
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
      completedBy: json['completed_by'],
      signedAt: json['signed_at'] != null
          ? DateTime.parse(json['signed_at'])
          : null,
      signatureBase64: json['signature_base64'],
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'supervisor_id': supervisorId,
    'work_order_id': workOrderId,
    'inspection_id': inspectionId,
    'task_type': taskType.value,
    'status': status.value,
    'notes': notes,
    'rejection_reason': rejectionReason,
    'completed_at': completedAt?.toIso8601String(),
    'completed_by': completedBy,
    'signed_at': signedAt?.toIso8601String(),
    'signature_base64': signatureBase64,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}

// ============================================================================
// SUPERVISOR APPROVAL MODEL
// ============================================================================

class SupervisorApproval extends Equatable {
  final int id;
  final int supervisorId;
  final int? workOrderId;
  final int? inspectionId;
  final String approvalType;
  final ApprovalStatus status;
  final String? comments;
  final String? rejectionReason;
  final DateTime? approvedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SupervisorApproval({
    required this.id,
    required this.supervisorId,
    this.workOrderId,
    this.inspectionId,
    required this.approvalType,
    required this.status,
    this.comments,
    this.rejectionReason,
    this.approvedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    supervisorId,
    workOrderId,
    inspectionId,
    approvalType,
    status,
    comments,
    rejectionReason,
    approvedAt,
    createdAt,
    updatedAt,
  ];

  factory SupervisorApproval.fromJson(Map<String, dynamic> json) {
    return SupervisorApproval(
      id: json['id'] ?? 0,
      supervisorId: json['supervisor_id'] ?? 0,
      workOrderId: json['work_order_id'],
      inspectionId: json['inspection_id'],
      approvalType: json['approval_type'] ?? '',
      status: ApprovalStatus.values.firstWhere(
        (e) => e.value == json['status'],
        orElse: () => ApprovalStatus.pending,
      ),
      comments: json['comments'],
      rejectionReason: json['rejection_reason'],
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'])
          : null,
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'supervisor_id': supervisorId,
    'work_order_id': workOrderId,
    'inspection_id': inspectionId,
    'approval_type': approvalType,
    'status': status.value,
    'comments': comments,
    'rejection_reason': rejectionReason,
    'approved_at': approvedAt?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}

// ============================================================================
// PERFORMANCE METRICS MODEL
// ============================================================================

class SupervisorPerformanceMetrics extends Equatable {
  final int id;
  final int supervisorId;
  final DateTime metricDate;
  final int tasksAssigned;
  final int tasksCompleted;
  final int tasksApproved;
  final int tasksRejected;
  final int inspectionsReviewed;
  final int inspectionsApproved;
  final int inspectionsRejected;
  final double approvalRate;
  final double averageResponseTimeMinutes;
  final double performanceScore;
  final int teamMembersCount;
  final double teamSatisfactionRating;

  const SupervisorPerformanceMetrics({
    required this.id,
    required this.supervisorId,
    required this.metricDate,
    required this.tasksAssigned,
    required this.tasksCompleted,
    required this.tasksApproved,
    required this.tasksRejected,
    required this.inspectionsReviewed,
    required this.inspectionsApproved,
    required this.inspectionsRejected,
    required this.approvalRate,
    required this.averageResponseTimeMinutes,
    required this.performanceScore,
    required this.teamMembersCount,
    required this.teamSatisfactionRating,
  });

  @override
  List<Object?> get props => [
    id,
    supervisorId,
    metricDate,
    tasksAssigned,
    tasksCompleted,
    tasksApproved,
    tasksRejected,
    inspectionsReviewed,
    inspectionsApproved,
    inspectionsRejected,
    approvalRate,
    averageResponseTimeMinutes,
    performanceScore,
    teamMembersCount,
    teamSatisfactionRating,
  ];

  factory SupervisorPerformanceMetrics.fromJson(Map<String, dynamic> json) {
    return SupervisorPerformanceMetrics(
      id: json['id'] ?? 0,
      supervisorId: json['supervisor_id'] ?? 0,
      metricDate: DateTime.parse(
        json['metric_date'] ?? DateTime.now().toIso8601String(),
      ),
      tasksAssigned: json['tasks_assigned'] ?? 0,
      tasksCompleted: json['tasks_completed'] ?? 0,
      tasksApproved: json['tasks_approved'] ?? 0,
      tasksRejected: json['tasks_rejected'] ?? 0,
      inspectionsReviewed: json['inspections_reviewed'] ?? 0,
      inspectionsApproved: json['inspections_approved'] ?? 0,
      inspectionsRejected: json['inspections_rejected'] ?? 0,
      approvalRate: (json['approval_rate'] ?? 0.0).toDouble(),
      averageResponseTimeMinutes: (json['average_response_time_minutes'] ?? 0.0)
          .toDouble(),
      performanceScore: (json['performance_score'] ?? 0.0).toDouble(),
      teamMembersCount: json['team_members_count'] ?? 0,
      teamSatisfactionRating: (json['team_satisfaction_rating'] ?? 0.0)
          .toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'supervisor_id': supervisorId,
    'metric_date': metricDate.toIso8601String(),
    'tasks_assigned': tasksAssigned,
    'tasks_completed': tasksCompleted,
    'tasks_approved': tasksApproved,
    'tasks_rejected': tasksRejected,
    'inspections_reviewed': inspectionsReviewed,
    'inspections_approved': inspectionsApproved,
    'inspections_rejected': inspectionsRejected,
    'approval_rate': approvalRate,
    'average_response_time_minutes': averageResponseTimeMinutes,
    'performance_score': performanceScore,
    'team_members_count': teamMembersCount,
    'team_satisfaction_rating': teamSatisfactionRating,
  };
}
