// ============================================================================
// PHASE 18: Digital Guidance - Dart Models
// Complete models with JSON serialization and Arabic support
// ============================================================================

import 'package:equatable/equatable.dart';

// ============================================================================
// ENUMS
// ============================================================================

enum GuidanceMediaType {
  text, // 'text'
  image, // 'image'
  youtubeVideo, // 'video_youtube'
  localVideo, // 'video_local'
  pdf, // 'pdf'
  link; // 'link'

  String get value => name;

  String get displayName {
    switch (this) {
      case GuidanceMediaType.text:
        return 'نص | Text';
      case GuidanceMediaType.image:
        return '🖼️ صورة | Image';
      case GuidanceMediaType.youtubeVideo:
        return '📹 فيديو يوتيوب | YouTube';
      case GuidanceMediaType.localVideo:
        return '📹 فيديو محلي | Local Video';
      case GuidanceMediaType.pdf:
        return '📄 ملف PDF | PDF';
      case GuidanceMediaType.link:
        return '🔗 رابط | Link';
    }
  }
}

enum GuidanceInstructionType {
  manual, // 'manual'
  aiGenerated, // 'ai_generated'
  template, // 'template'
  system; // 'system'

  String get value => name;

  String get displayNameAr {
    switch (this) {
      case GuidanceInstructionType.manual:
        return '📝 يدوي';
      case GuidanceInstructionType.aiGenerated:
        return '🤖 من الذكاء الاصطناعي';
      case GuidanceInstructionType.template:
        return '📋 نموذج';
      case GuidanceInstructionType.system:
        return '⚙️ نظام';
    }
  }
}

enum GuidanceStepStatus {
  pending, // 'pending'
  inProgress, // 'in_progress'
  completed, // 'completed'
  skipped, // 'skipped'
  failed, // 'failed'
  blocked; // 'blocked'

  String get value => name;

  String get displayNameAr {
    switch (this) {
      case GuidanceStepStatus.pending:
        return '⏳ قيد الانتظار';
      case GuidanceStepStatus.inProgress:
        return '⚙️ قيد التنفيذ';
      case GuidanceStepStatus.completed:
        return '✅ مكتملة';
      case GuidanceStepStatus.skipped:
        return '⏭️ متخطاة';
      case GuidanceStepStatus.failed:
        return '❌ فشلت';
      case GuidanceStepStatus.blocked:
        return '🚫 محظورة';
    }
  }

  bool get isComplete => this == GuidanceStepStatus.completed;
  bool get isInProgress => this == GuidanceStepStatus.inProgress;
  bool get isFailed => this == GuidanceStepStatus.failed;
}

enum GuidanceSessionStatus {
  active, // 'active'
  paused, // 'paused'
  completed, // 'completed'
  abandoned, // 'abandoned'
  archived; // 'archived'

  String get displayNameAr {
    switch (this) {
      case GuidanceSessionStatus.active:
        return '🟢 نشطة';
      case GuidanceSessionStatus.paused:
        return '⏸️ موقوفة';
      case GuidanceSessionStatus.completed:
        return '✅ مكتملة';
      case GuidanceSessionStatus.abandoned:
        return '❌ تم التخلي عنها';
      case GuidanceSessionStatus.archived:
        return '📦 مؤرشفة';
    }
  }
}

enum GuidancePriority {
  low, // 'low'
  normal, // 'normal'
  high, // 'high'
  critical; // 'critical'

  String get displayNameAr {
    switch (this) {
      case GuidancePriority.low:
        return '🟢 منخفضة';
      case GuidancePriority.normal:
        return '🟡 عادية';
      case GuidancePriority.high:
        return '🟠 عالية';
      case GuidancePriority.critical:
        return '🔴 حرجة';
    }
  }

  int get sortOrder {
    switch (this) {
      case GuidancePriority.critical:
        return 1;
      case GuidancePriority.high:
        return 2;
      case GuidancePriority.normal:
        return 3;
      case GuidancePriority.low:
        return 4;
    }
  }
}

// ============================================================================
// GUIDANCE MEDIA MODEL
// ============================================================================

class GuidanceMedia extends Equatable {
  final int id;
  final GuidanceMediaType mediaType;
  final String? title;
  final String? description;
  final String? mediaUrl;
  final String? youtubeVideoId;
  final String? localFilePath;
  final int? fileSizeBytes;
  final String? mimeType;
  final int displayOrder;
  final String? thumbnailUrl;
  final int? durationSeconds;
  final DateTime createdAt;

  const GuidanceMedia({
    required this.id,
    required this.mediaType,
    this.title,
    this.description,
    this.mediaUrl,
    this.youtubeVideoId,
    this.localFilePath,
    this.fileSizeBytes,
    this.mimeType,
    this.displayOrder = 0,
    this.thumbnailUrl,
    this.durationSeconds,
    required this.createdAt,
  });

  factory GuidanceMedia.fromJson(Map<String, dynamic> json) {
    return GuidanceMedia(
      id: json['id'] as int,
      mediaType: GuidanceMediaType.values.firstWhere(
        (e) => e.value == json['media_type'],
        orElse: () => GuidanceMediaType.text,
      ),
      title: json['title'] as String?,
      description: json['description'] as String?,
      mediaUrl: json['media_url'] as String?,
      youtubeVideoId: json['youtube_video_id'] as String?,
      localFilePath: json['local_file_path'] as String?,
      fileSizeBytes: json['file_size_bytes'] as int?,
      mimeType: json['mime_type'] as String?,
      displayOrder: json['display_order'] as int? ?? 0,
      thumbnailUrl: json['thumbnail_url'] as String?,
      durationSeconds: json['duration_seconds'] as int?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'media_type': mediaType.value,
    'title': title,
    'description': description,
    'media_url': mediaUrl,
    'youtube_video_id': youtubeVideoId,
    'local_file_path': localFilePath,
    'file_size_bytes': fileSizeBytes,
    'mime_type': mimeType,
    'display_order': displayOrder,
    'thumbnail_url': thumbnailUrl,
    'duration_seconds': durationSeconds,
    'created_at': createdAt.toIso8601String(),
  };

  String get fileSizeDisplay {
    if (fileSizeBytes == null) return '';
    if (fileSizeBytes! < 1024) return '${fileSizeBytes}B';
    if (fileSizeBytes! < 1024 * 1024) {
      return '${(fileSizeBytes! / 1024).toStringAsFixed(1)}KB';
    }
    return '${(fileSizeBytes! / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  @override
  List<Object?> get props => [id, mediaType, mediaUrl];
}

// ============================================================================
// GUIDANCE STEP MODEL
// ============================================================================

class GuidanceStep extends Equatable {
  final int id;
  final int stepNumber;
  final String title;
  final String? description;
  final bool isCritical;
  final bool isOptional;
  final bool requiresEvidence;
  final bool requiresComment;
  final int? durationMinutes;
  final int? maxDurationMinutes;
  final int? dependsOnStepId;
  final List<GuidanceMedia> media;
  final DateTime createdAt;

  const GuidanceStep({
    required this.id,
    required this.stepNumber,
    required this.title,
    this.description,
    this.isCritical = false,
    this.isOptional = false,
    this.requiresEvidence = false,
    this.requiresComment = false,
    this.durationMinutes,
    this.maxDurationMinutes,
    this.dependsOnStepId,
    this.media = const [],
    required this.createdAt,
  });

  factory GuidanceStep.fromJson(Map<String, dynamic> json) {
    return GuidanceStep(
      id: json['id'] as int,
      stepNumber: json['step_number'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      isCritical: json['is_critical'] as bool? ?? false,
      isOptional: json['is_optional'] as bool? ?? false,
      requiresEvidence: json['requires_evidence'] as bool? ?? false,
      requiresComment: json['requires_comment'] as bool? ?? false,
      durationMinutes: json['duration_minutes'] as int?,
      maxDurationMinutes: json['max_duration_minutes'] as int?,
      dependsOnStepId: json['depends_on_step_id'] as int?,
      media:
          (json['media'] as List?)
              ?.map((m) => GuidanceMedia.fromJson(m))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'step_number': stepNumber,
    'title': title,
    'description': description,
    'is_critical': isCritical,
    'is_optional': isOptional,
    'requires_evidence': requiresEvidence,
    'requires_comment': requiresComment,
    'duration_minutes': durationMinutes,
    'max_duration_minutes': maxDurationMinutes,
    'depends_on_step_id': dependsOnStepId,
    'media': media.map((m) => m.toJson()).toList(),
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [id, stepNumber, title];
}

// ============================================================================
// GUIDANCE INSTRUCTION MODEL
// ============================================================================

class GuidanceInstruction extends Equatable {
  final int id;
  final String title;
  final String? description;
  final GuidanceInstructionType instructionType;
  final GuidancePriority priority;
  final String? aiModel;
  final double? aiConfidence;
  final bool isActive;
  final bool isRequired;
  final List<String> targetRoles;
  final int? durationMinutes;
  final int estimatedSteps;
  final List<GuidanceStep> steps;
  final int? workOrderId;
  final int? inspectionId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const GuidanceInstruction({
    required this.id,
    required this.title,
    this.description,
    this.instructionType = GuidanceInstructionType.manual,
    this.priority = GuidancePriority.normal,
    this.aiModel,
    this.aiConfidence,
    this.isActive = true,
    this.isRequired = false,
    this.targetRoles = const [],
    this.durationMinutes,
    this.estimatedSteps = 0,
    this.steps = const [],
    this.workOrderId,
    this.inspectionId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GuidanceInstruction.fromJson(Map<String, dynamic> json) {
    return GuidanceInstruction(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      instructionType: GuidanceInstructionType.values.firstWhere(
        (e) => e.value == json['instruction_type'],
        orElse: () => GuidanceInstructionType.manual,
      ),
      priority: GuidancePriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => GuidancePriority.normal,
      ),
      aiModel: json['ai_model'] as String?,
      aiConfidence: (json['ai_confidence'] as num?)?.toDouble(),
      isActive: json['is_active'] as bool? ?? true,
      isRequired: json['is_required'] as bool? ?? false,
      targetRoles: List<String>.from(json['target_roles'] as List? ?? []),
      durationMinutes: json['duration_minutes'] as int?,
      estimatedSteps: json['estimated_steps'] as int? ?? 0,
      steps:
          (json['steps'] as List?)
              ?.map((s) => GuidanceStep.fromJson(s))
              .toList() ??
          [],
      workOrderId: json['work_order_id'] as int?,
      inspectionId: json['inspection_id'] as int?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'instruction_type': instructionType.value,
    'priority': priority.name,
    'ai_model': aiModel,
    'ai_confidence': aiConfidence,
    'is_active': isActive,
    'is_required': isRequired,
    'target_roles': targetRoles,
    'duration_minutes': durationMinutes,
    'estimated_steps': estimatedSteps,
    'steps': steps.map((s) => s.toJson()).toList(),
    'work_order_id': workOrderId,
    'inspection_id': inspectionId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [id, title, priority];
}

// ============================================================================
// GUIDANCE STEP EXECUTION MODEL
// ============================================================================

class GuidanceStepExecution extends Equatable {
  final int id;
  final int stepId;
  final int sessionId;
  final GuidanceStepStatus executionStatus;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int? actualDurationMinutes;
  final int? executedById;
  final String? userComment;
  final String? evidencePhotoUrl;
  final String? evidenceVideoUrl;
  final int? validatedById;
  final String? validationNotes;
  final bool isOverdue;
  final DateTime createdAt;

  const GuidanceStepExecution({
    required this.id,
    required this.stepId,
    required this.sessionId,
    this.executionStatus = GuidanceStepStatus.pending,
    this.startedAt,
    this.completedAt,
    this.actualDurationMinutes,
    this.executedById,
    this.userComment,
    this.evidencePhotoUrl,
    this.evidenceVideoUrl,
    this.validatedById,
    this.validationNotes,
    this.isOverdue = false,
    required this.createdAt,
  });

  factory GuidanceStepExecution.fromJson(Map<String, dynamic> json) {
    return GuidanceStepExecution(
      id: json['id'] as int,
      stepId: json['step_id'] as int,
      sessionId: json['session_id'] as int,
      executionStatus: GuidanceStepStatus.values.firstWhere(
        (e) => e.value == json['execution_status'],
        orElse: () => GuidanceStepStatus.pending,
      ),
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'] as String)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      actualDurationMinutes: json['actual_duration_minutes'] as int?,
      executedById: json['executed_by_id'] as int?,
      userComment: json['user_comment'] as String?,
      evidencePhotoUrl: json['evidence_photo_url'] as String?,
      evidenceVideoUrl: json['evidence_video_url'] as String?,
      validatedById: json['validated_by_id'] as int?,
      validationNotes: json['validation_notes'] as String?,
      isOverdue: json['is_overdue'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'step_id': stepId,
    'session_id': sessionId,
    'execution_status': executionStatus.value,
    'started_at': startedAt?.toIso8601String(),
    'completed_at': completedAt?.toIso8601String(),
    'actual_duration_minutes': actualDurationMinutes,
    'executed_by_id': executedById,
    'user_comment': userComment,
    'evidence_photo_url': evidencePhotoUrl,
    'evidence_video_url': evidenceVideoUrl,
    'validated_by_id': validatedById,
    'validation_notes': validationNotes,
    'is_overdue': isOverdue,
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [id, stepId, executionStatus];
}

// ============================================================================
// GUIDANCE SESSION MODEL
// ============================================================================

class GuidanceSession extends Equatable {
  final int id;
  final int guidanceId;
  final GuidanceInstruction? guidance;
  final int assignedToId;
  final int? assignedById;
  final GuidanceSessionStatus sessionStatus;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int totalSteps;
  final int completedSteps;
  final int skippedSteps;
  final int failedSteps;
  final int completionPercentage;
  final bool isOverdue;
  final int? actualDurationMinutes;
  final List<GuidanceStepExecution> stepExecutions;
  final int? workOrderId;
  final int? inspectionId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const GuidanceSession({
    required this.id,
    required this.guidanceId,
    this.guidance,
    required this.assignedToId,
    this.assignedById,
    this.sessionStatus = GuidanceSessionStatus.active,
    required this.startedAt,
    this.completedAt,
    this.totalSteps = 0,
    this.completedSteps = 0,
    this.skippedSteps = 0,
    this.failedSteps = 0,
    this.completionPercentage = 0,
    this.isOverdue = false,
    this.actualDurationMinutes,
    this.stepExecutions = const [],
    this.workOrderId,
    this.inspectionId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GuidanceSession.fromJson(Map<String, dynamic> json) {
    return GuidanceSession(
      id: json['id'] as int,
      guidanceId: json['guidance_id'] as int,
      guidance: json['guidance'] != null
          ? GuidanceInstruction.fromJson(json['guidance'])
          : null,
      assignedToId: json['assigned_to_id'] as int,
      assignedById: json['assigned_by_id'] as int?,
      sessionStatus: GuidanceSessionStatus.values.firstWhere(
        (e) => e.name == json['session_status'],
        orElse: () => GuidanceSessionStatus.active,
      ),
      startedAt: DateTime.parse(json['started_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      totalSteps: json['total_steps'] as int? ?? 0,
      completedSteps: json['completed_steps'] as int? ?? 0,
      skippedSteps: json['skipped_steps'] as int? ?? 0,
      failedSteps: json['failed_steps'] as int? ?? 0,
      completionPercentage: json['completion_percentage'] as int? ?? 0,
      isOverdue: json['is_overdue'] as bool? ?? false,
      actualDurationMinutes: json['actual_duration_minutes'] as int?,
      stepExecutions:
          (json['step_executions'] as List?)
              ?.map((e) => GuidanceStepExecution.fromJson(e))
              .toList() ??
          [],
      workOrderId: json['work_order_id'] as int?,
      inspectionId: json['inspection_id'] as int?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'guidance_id': guidanceId,
    'guidance': guidance?.toJson(),
    'assigned_to_id': assignedToId,
    'assigned_by_id': assignedById,
    'session_status': sessionStatus.name,
    'started_at': startedAt.toIso8601String(),
    'completed_at': completedAt?.toIso8601String(),
    'total_steps': totalSteps,
    'completed_steps': completedSteps,
    'skipped_steps': skippedSteps,
    'failed_steps': failedSteps,
    'completion_percentage': completionPercentage,
    'is_overdue': isOverdue,
    'actual_duration_minutes': actualDurationMinutes,
    'step_executions': stepExecutions.map((e) => e.toJson()).toList(),
    'work_order_id': workOrderId,
    'inspection_id': inspectionId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  bool get isCompleted => sessionStatus == GuidanceSessionStatus.completed;
  bool get isActive => sessionStatus == GuidanceSessionStatus.active;

  @override
  List<Object?> get props => [
    id,
    guidanceId,
    sessionStatus,
    completionPercentage,
  ];
}

// ============================================================================
// NOTIFICATION MODEL
// ============================================================================

class GuidanceNotification extends Equatable {
  final int id;
  final String title;
  final String? titleAr;
  final String message;
  final String? messageAr;
  final String eventType;
  final bool isRead;
  final bool isSent;
  final DateTime? readAt;
  final String deliveryMethod;
  final String deliveryStatus;
  final String? actionUrl;
  final DateTime createdAt;

  const GuidanceNotification({
    required this.id,
    required this.title,
    this.titleAr,
    required this.message,
    this.messageAr,
    required this.eventType,
    this.isRead = false,
    this.isSent = true,
    this.readAt,
    this.deliveryMethod = 'in_app',
    this.deliveryStatus = 'sent',
    this.actionUrl,
    required this.createdAt,
  });

  factory GuidanceNotification.fromJson(Map<String, dynamic> json) {
    return GuidanceNotification(
      id: json['id'] as int,
      title: json['title'] as String,
      titleAr: json['title_ar'] as String?,
      message: json['message'] as String,
      messageAr: json['message_ar'] as String?,
      eventType: json['event_type'] as String,
      isRead: json['is_read'] as bool? ?? false,
      isSent: json['is_sent'] as bool? ?? true,
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at'] as String)
          : null,
      deliveryMethod: json['delivery_method'] as String? ?? 'in_app',
      deliveryStatus: json['delivery_status'] as String? ?? 'sent',
      actionUrl: json['action_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'title_ar': titleAr,
    'message': message,
    'message_ar': messageAr,
    'event_type': eventType,
    'is_read': isRead,
    'is_sent': isSent,
    'read_at': readAt?.toIso8601String(),
    'delivery_method': deliveryMethod,
    'delivery_status': deliveryStatus,
    'action_url': actionUrl,
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [id, eventType, isRead];
}

// ============================================================================
// END OF MODELS
// ============================================================================
