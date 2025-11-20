// ============================================================================
// PHASE 12: Work Order Models - Dart/Flutter
// المرحلة 12: نماذج أوامر العمل
// ============================================================================

import 'package:equatable/equatable.dart';

// ============================================================================
// ENUMS
// ============================================================================

enum SubtaskStatus {
  pending('Pending'),
  inProgress('In_Progress'),
  postponed('Postponed'),
  completed('Completed'),
  cancelled('Cancelled');

  final String value;
  const SubtaskStatus(this.value);

  static SubtaskStatus fromString(String value) {
    return SubtaskStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => SubtaskStatus.pending,
    );
  }

  String get displayName {
    switch (this) {
      case SubtaskStatus.pending:
        return 'قيد الانتظار';
      case SubtaskStatus.inProgress:
        return 'قيد التنفيذ';
      case SubtaskStatus.postponed:
        return 'مؤجلة';
      case SubtaskStatus.completed:
        return 'مكتملة';
      case SubtaskStatus.cancelled:
        return 'ملغاة';
    }
  }

  String get icon {
    switch (this) {
      case SubtaskStatus.pending:
        return '⏳';
      case SubtaskStatus.inProgress:
        return '⚙️';
      case SubtaskStatus.postponed:
        return '⏸️';
      case SubtaskStatus.completed:
        return '✅';
      case SubtaskStatus.cancelled:
        return '❌';
    }
  }
}

enum SubtaskPriority {
  low('Low'),
  medium('Medium'),
  high('High'),
  critical('Critical');

  final String value;
  const SubtaskPriority(this.value);

  static SubtaskPriority fromString(String value) {
    return SubtaskPriority.values.firstWhere(
      (e) => e.value == value,
      orElse: () => SubtaskPriority.medium,
    );
  }

  String get displayName {
    switch (this) {
      case SubtaskPriority.low:
        return 'منخفضة';
      case SubtaskPriority.medium:
        return 'متوسطة';
      case SubtaskPriority.high:
        return 'عالية';
      case SubtaskPriority.critical:
        return 'حرجة';
    }
  }

  String get color {
    switch (this) {
      case SubtaskPriority.low:
        return '#4CAF50'; // Green
      case SubtaskPriority.medium:
        return '#2196F3'; // Blue
      case SubtaskPriority.high:
        return '#FF9800'; // Orange
      case SubtaskPriority.critical:
        return '#F44336'; // Red
    }
  }
}

enum SignatureType {
  completion('Completion'),
  approval('Approval'),
  customerReceipt('Customer_Receipt');

  final String value;
  const SignatureType(this.value);

  static SignatureType fromString(String value) {
    return SignatureType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => SignatureType.completion,
    );
  }

  String get displayName {
    switch (this) {
      case SignatureType.completion:
        return 'توقيع الإكمال';
      case SignatureType.approval:
        return 'توقيع الموافقة';
      case SignatureType.customerReceipt:
        return 'توقيع العميل';
    }
  }
}

enum VerificationMethod {
  otp('OTP'),
  biometric('BiometricAuth'),
  manual('Manual'),
  password('Password');

  final String value;
  const VerificationMethod(this.value);

  static VerificationMethod fromString(String value) {
    return VerificationMethod.values.firstWhere(
      (e) => e.value == value,
      orElse: () => VerificationMethod.manual,
    );
  }
}

// ============================================================================
// SUBTASK MODEL
// ============================================================================

class Subtask extends Equatable {
  final int id;
  final String uuid;
  final String taskNumber;
  final int workOrderId;
  final String title;
  final String? description;
  final int assignedTo;
  final SubtaskPriority priority;
  final SubtaskStatus status;
  final DateTime dueDate;
  final DateTime? completedAt;
  final int? estimatedDuration;
  final int? actualDuration;
  final Map<String, dynamic>? findings;
  final String? notes;
  final String? postponementReason;
  final DateTime? postponedUntil;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Subtask({
    required this.id,
    required this.uuid,
    required this.taskNumber,
    required this.workOrderId,
    required this.title,
    this.description,
    required this.assignedTo,
    required this.priority,
    required this.status,
    required this.dueDate,
    this.completedAt,
    this.estimatedDuration,
    this.actualDuration,
    this.findings,
    this.notes,
    this.postponementReason,
    this.postponedUntil,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isCompleted => status == SubtaskStatus.completed;
  bool get isPostponed => status == SubtaskStatus.postponed;
  bool get isOverdue {
    if (isCompleted || isPostponed) return false;
    return DateTime.now().isAfter(dueDate);
  }

  double get completionPercentage {
    if (estimatedDuration == null || estimatedDuration == 0) return 0;
    if (actualDuration == null) return 0;
    return (actualDuration! / estimatedDuration!) * 100;
  }

  factory Subtask.fromJson(Map<String, dynamic> json) {
    return Subtask(
      id: json['id'] ?? 0,
      uuid: json['uuid'] ?? '',
      taskNumber: json['task_number'] ?? '',
      workOrderId: json['work_order_id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
      assignedTo: json['assigned_to'] ?? 0,
      priority: SubtaskPriority.fromString(json['priority'] ?? 'Medium'),
      status: SubtaskStatus.fromString(json['status'] ?? 'Pending'),
      dueDate: DateTime.tryParse(json['due_date'] ?? '') ?? DateTime.now(),
      completedAt: DateTime.tryParse(json['completed_at'] ?? ''),
      estimatedDuration: json['estimated_duration'],
      actualDuration: json['actual_duration'],
      findings: json['findings'],
      notes: json['notes'],
      postponementReason: json['postponement_reason'],
      postponedUntil: DateTime.tryParse(json['postponed_until'] ?? ''),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'task_number': taskNumber,
    'work_order_id': workOrderId,
    'title': title,
    'description': description,
    'assigned_to': assignedTo,
    'priority': priority.value,
    'status': status.value,
    'due_date': dueDate.toIso8601String(),
    'completed_at': completedAt?.toIso8601String(),
    'estimated_duration': estimatedDuration,
    'actual_duration': actualDuration,
    'findings': findings,
    'notes': notes,
    'postponement_reason': postponementReason,
    'postponed_until': postponedUntil?.toIso8601String(),
  };

  Subtask copyWith({
    int? id,
    String? uuid,
    String? taskNumber,
    int? workOrderId,
    String? title,
    String? description,
    int? assignedTo,
    SubtaskPriority? priority,
    SubtaskStatus? status,
    DateTime? dueDate,
    DateTime? completedAt,
    int? estimatedDuration,
    int? actualDuration,
    Map<String, dynamic>? findings,
    String? notes,
    String? postponementReason,
    DateTime? postponedUntil,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Subtask(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      taskNumber: taskNumber ?? this.taskNumber,
      workOrderId: workOrderId ?? this.workOrderId,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTo: assignedTo ?? this.assignedTo,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      actualDuration: actualDuration ?? this.actualDuration,
      findings: findings ?? this.findings,
      notes: notes ?? this.notes,
      postponementReason: postponementReason ?? this.postponementReason,
      postponedUntil: postponedUntil ?? this.postponedUntil,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    taskNumber,
    workOrderId,
    title,
    assignedTo,
    priority,
    status,
    dueDate,
    actualDuration,
    estimatedDuration,
  ];
}

// ============================================================================
// SIGNATURE MODEL
// ============================================================================

class Signature extends Equatable {
  final int id;
  final String uuid;
  final int workOrderId;
  final String signerName;
  final String signerRole;
  final SignatureType type;
  final String? signatureImageUrl;
  final bool isVerified;
  final VerificationMethod? verificationMethod;
  final DateTime? verifiedAt;
  final DateTime signatureTimestamp;
  final String? notes;
  final Map<String, dynamic>? deviceInfo;
  final Map<String, dynamic>? locationData;

  const Signature({
    required this.id,
    required this.uuid,
    required this.workOrderId,
    required this.signerName,
    required this.signerRole,
    required this.type,
    this.signatureImageUrl,
    required this.isVerified,
    this.verificationMethod,
    this.verifiedAt,
    required this.signatureTimestamp,
    this.notes,
    this.deviceInfo,
    this.locationData,
  });

  factory Signature.fromJson(Map<String, dynamic> json) {
    return Signature(
      id: json['id'] ?? 0,
      uuid: json['uuid'] ?? '',
      workOrderId: json['work_order_id'] ?? 0,
      signerName: json['signer_name'] ?? '',
      signerRole: json['signer_role'] ?? '',
      type: SignatureType.fromString(json['signature_type'] ?? 'Completion'),
      signatureImageUrl: json['signature_image_url'],
      isVerified: json['is_verified'] ?? false,
      verificationMethod: json['verification_method'] != null
          ? VerificationMethod.fromString(json['verification_method'])
          : null,
      verifiedAt: DateTime.tryParse(json['verified_at'] ?? ''),
      signatureTimestamp:
          DateTime.tryParse(json['signature_timestamp'] ?? '') ??
          DateTime.now(),
      notes: json['notes'],
      deviceInfo: json['device_info'],
      locationData: json['location_data'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'work_order_id': workOrderId,
    'signer_name': signerName,
    'signer_role': signerRole,
    'signature_type': type.value,
    'signature_image_url': signatureImageUrl,
    'is_verified': isVerified,
    'verification_method': verificationMethod?.value,
    'verified_at': verifiedAt?.toIso8601String(),
    'signature_timestamp': signatureTimestamp.toIso8601String(),
    'notes': notes,
    'device_info': deviceInfo,
    'location_data': locationData,
  };

  @override
  List<Object?> get props => [
    id,
    uuid,
    workOrderId,
    type,
    isVerified,
    signatureTimestamp,
  ];
}

// ============================================================================
// SUBTASK HISTORY MODEL
// ============================================================================

class SubtaskStatusHistory extends Equatable {
  final int id;
  final String uuid;
  final int subtaskId;
  final SubtaskStatus? previousStatus;
  final SubtaskStatus newStatus;
  final int changedBy;
  final DateTime changedAt;
  final String? reason;
  final Map<String, dynamic>? postponementDetails;

  const SubtaskStatusHistory({
    required this.id,
    required this.uuid,
    required this.subtaskId,
    this.previousStatus,
    required this.newStatus,
    required this.changedBy,
    required this.changedAt,
    this.reason,
    this.postponementDetails,
  });

  factory SubtaskStatusHistory.fromJson(Map<String, dynamic> json) {
    return SubtaskStatusHistory(
      id: json['id'] ?? 0,
      uuid: json['uuid'] ?? '',
      subtaskId: json['subtask_id'] ?? 0,
      previousStatus: json['previous_status'] != null
          ? SubtaskStatus.fromString(json['previous_status'])
          : null,
      newStatus: SubtaskStatus.fromString(json['new_status'] ?? 'Pending'),
      changedBy: json['changed_by'] ?? 0,
      changedAt: DateTime.tryParse(json['changed_at'] ?? '') ?? DateTime.now(),
      reason: json['reason'],
      postponementDetails: json['postponement_details'],
    );
  }

  @override
  List<Object?> get props => [id, uuid, subtaskId, newStatus, changedAt];
}

// ============================================================================
// WORK ORDER COMPLETION STATUS MODEL
// ============================================================================

class WorkOrderCompletionStatus extends Equatable {
  final int workOrderId;
  final int totalSubtasks;
  final int completedSubtasks;
  final int postponedSubtasks;
  final double completionPercentage;
  final int remainingSubtasks;
  final bool canClose;
  final bool requiredSignaturesPresent;
  final Signature? supervisorSignature;
  final Signature? customerSignature;

  const WorkOrderCompletionStatus({
    required this.workOrderId,
    required this.totalSubtasks,
    required this.completedSubtasks,
    required this.postponedSubtasks,
    required this.completionPercentage,
    required this.remainingSubtasks,
    required this.canClose,
    required this.requiredSignaturesPresent,
    this.supervisorSignature,
    this.customerSignature,
  });

  factory WorkOrderCompletionStatus.fromJson(Map<String, dynamic> json) {
    return WorkOrderCompletionStatus(
      workOrderId: json['work_order_id'] ?? 0,
      totalSubtasks: json['total_subtasks'] ?? 0,
      completedSubtasks: json['completed_subtasks'] ?? 0,
      postponedSubtasks: json['postponed_subtasks'] ?? 0,
      completionPercentage: (json['completion_percentage'] ?? 0).toDouble(),
      remainingSubtasks: json['remaining_subtasks'] ?? 0,
      canClose: json['can_close'] ?? false,
      requiredSignaturesPresent: json['required_signatures_present'] ?? false,
      supervisorSignature: json['supervisor_signature'] != null
          ? Signature.fromJson(json['supervisor_signature'])
          : null,
      customerSignature: json['customer_signature'] != null
          ? Signature.fromJson(json['customer_signature'])
          : null,
    );
  }

  @override
  List<Object?> get props => [
    workOrderId,
    totalSubtasks,
    completedSubtasks,
    completionPercentage,
    canClose,
  ];
}

// ============================================================================
// WEBSOCKET MESSAGE MODEL
// ============================================================================

class WebSocketMessage extends Equatable {
  final String type; // 'subtask_update', 'signature_created', etc.
  final String action; // 'created', 'updated', 'deleted', 'status_changed'
  final DateTime timestamp;
  final Map<String, dynamic> data;
  final int? sourceUserId;
  final int? workOrderId;

  const WebSocketMessage({
    required this.type,
    required this.action,
    required this.timestamp,
    required this.data,
    this.sourceUserId,
    this.workOrderId,
  });

  factory WebSocketMessage.fromJson(Map<String, dynamic> json) {
    return WebSocketMessage(
      type: json['type'] ?? '',
      action: json['action'] ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
      data: json['data'] ?? {},
      sourceUserId: json['source_user_id'],
      workOrderId: json['work_order_id'],
    );
  }

  @override
  List<Object?> get props => [type, action, timestamp, workOrderId];
}

// ============================================================================
// ENGINEER WORKLOAD MODEL
// ============================================================================

class EngineerWorkload extends Equatable {
  final int engineerId;
  final String engineerName;
  final int pendingTasks;
  final int inProgressTasks;
  final int overdueTasks;
  final int totalActiveTasks;
  final double? averageTaskDuration;
  final double? efficiencyPercentage;

  const EngineerWorkload({
    required this.engineerId,
    required this.engineerName,
    required this.pendingTasks,
    required this.inProgressTasks,
    required this.overdueTasks,
    required this.totalActiveTasks,
    this.averageTaskDuration,
    this.efficiencyPercentage,
  });

  factory EngineerWorkload.fromJson(Map<String, dynamic> json) {
    return EngineerWorkload(
      engineerId: json['engineer_id'] ?? 0,
      engineerName: json['engineer_name'] ?? '',
      pendingTasks: json['pending_tasks'] ?? 0,
      inProgressTasks: json['in_progress_tasks'] ?? 0,
      overdueTasks: json['overdue_tasks'] ?? 0,
      totalActiveTasks: json['total_active_tasks'] ?? 0,
      averageTaskDuration: (json['average_task_duration'] ?? 0).toDouble(),
      efficiencyPercentage: (json['efficiency_percentage'] ?? 0).toDouble(),
    );
  }

  @override
  List<Object?> get props => [engineerId, totalActiveTasks, overdueTasks];
}
