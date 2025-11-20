// نماذج الفحص
// Inspection Models

import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import '../../../shared/models/vehicle_model.dart';
import '../../../shared/models/customer_model.dart';

// =========================================================================
// Enums
// =========================================================================

enum InspectionStatusEnum {
  draft,
  inProgress,
  completed,
  review,
  approved,
  transferredToSales,
}

extension InspectionStatusExtension on InspectionStatusEnum {
  String get displayName {
    switch (this) {
      case InspectionStatusEnum.draft:
        return 'draft';
      case InspectionStatusEnum.inProgress:
        return 'in_progress';
      case InspectionStatusEnum.completed:
        return 'completed';
      case InspectionStatusEnum.review:
        return 'review';
      case InspectionStatusEnum.approved:
        return 'approved';
      case InspectionStatusEnum.transferredToSales:
        return 'transferred_to_sales';
    }
  }
}

enum ProblemSeverity { low, medium, high, critical }

enum UrgencyLevel { low, normal, high, critical }

// =========================================================================
// Inspection Type
// =========================================================================

class InspectionType extends Equatable {
  final int id;
  final String code;
  final String nameAr;
  final String nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? icon;
  final String? colorCode;
  final bool isDynamic;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const InspectionType({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    this.icon,
    this.colorCode,
    this.isDynamic = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  String get displayName => nameAr; // Default to Arabic

  factory InspectionType.fromJson(Map<String, dynamic> json) {
    return InspectionType(
      id: json['id'] as int,
      code: json['code'] as String,
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      icon: json['icon'] as String?,
      colorCode: json['color_code'] as String?,
      isDynamic: json['is_dynamic'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'name_ar': nameAr,
    'name_en': nameEn,
    'description_ar': descriptionAr,
    'description_en': descriptionEn,
    'icon': icon,
    'color_code': colorCode,
    'is_dynamic': isDynamic,
    'is_active': isActive,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [id, code, nameAr];
}

// =========================================================================
// Inspection Template
// =========================================================================

class InspectionTemplate extends Equatable {
  final int id;
  final int inspectionTypeId;
  final String nameAr;
  final String nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final Map<String, dynamic> sections;
  final List<String> requiredFields;
  final int? estimatedDurationMinutes;
  final int difficultyLevel;
  final bool isActive;
  final DateTime createdAt;

  const InspectionTemplate({
    required this.id,
    required this.inspectionTypeId,
    required this.nameAr,
    required this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.sections,
    this.requiredFields = const [],
    this.estimatedDurationMinutes,
    this.difficultyLevel = 1,
    this.isActive = true,
    required this.createdAt,
  });

  factory InspectionTemplate.fromJson(Map<String, dynamic> json) {
    return InspectionTemplate(
      id: json['id'] as int,
      inspectionTypeId: json['inspection_type_id'] as int,
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      sections: json['sections'] as Map<String, dynamic>,
      requiredFields: List<String>.from(json['required_fields'] as List? ?? []),
      estimatedDurationMinutes: json['estimated_duration_minutes'] as int?,
      difficultyLevel: json['difficulty_level'] as int? ?? 1,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [id, inspectionTypeId, nameAr];
}

// =========================================================================
// Inspection Problem
// =========================================================================

class ProblemCategory extends Equatable {
  final int id;
  final String code;
  final String nameAr;
  final String nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? icon;
  final String? colorCode;

  const ProblemCategory({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    this.icon,
    this.colorCode,
  });

  factory ProblemCategory.fromJson(Map<String, dynamic> json) {
    return ProblemCategory(
      id: json['id'] as int,
      code: json['code'] as String,
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      icon: json['icon'] as String?,
      colorCode: json['color_code'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, code];
}

class InspectionProblem extends Equatable {
  final int id;
  final int inspectionId;
  final int problemCategoryId;
  final String titleAr;
  final String titleEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final ProblemSeverity severity;
  final String status;
  final double? repairCost;
  final int? estimatedRepairTime;
  final String? photoBeforeUrl;
  final String? photoAfterUrl;
  final DateTime createdAt;

  const InspectionProblem({
    required this.id,
    required this.inspectionId,
    required this.problemCategoryId,
    required this.titleAr,
    required this.titleEn,
    this.descriptionAr,
    this.descriptionEn,
    this.severity = ProblemSeverity.low,
    this.status = 'noted',
    this.repairCost,
    this.estimatedRepairTime,
    this.photoBeforeUrl,
    this.photoAfterUrl,
    required this.createdAt,
  });

  String get severityDisplay {
    switch (severity) {
      case ProblemSeverity.low:
        return 'منخفضة';
      case ProblemSeverity.medium:
        return 'متوسطة';
      case ProblemSeverity.high:
        return 'عالية';
      case ProblemSeverity.critical:
        return 'حرجة';
    }
  }

  factory InspectionProblem.fromJson(Map<String, dynamic> json) {
    return InspectionProblem(
      id: json['id'] as int,
      inspectionId: json['inspection_id'] as int,
      problemCategoryId: json['problem_category_id'] as int,
      titleAr: json['title_ar'] as String,
      titleEn: json['title_en'] as String,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      severity: ProblemSeverity.values.byName(
        json['severity'] as String? ?? 'low',
      ),
      status: json['status'] as String? ?? 'noted',
      repairCost: (json['repair_cost'] as num?)?.toDouble(),
      estimatedRepairTime: json['estimated_repair_time'] as int?,
      photoBeforeUrl: json['photo_before'] as String?,
      photoAfterUrl: json['photo_after'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [id, inspectionId];
}

// =========================================================================
// Recommended Service
// =========================================================================

class RecommendedService extends Equatable {
  final int id;
  final int inspectionId;
  final int serviceId;
  final String serviceName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final int priority;
  final UrgencyLevel urgency;
  final String? notesAr;
  final String? notesEn;
  final bool isApproved;
  final DateTime createdAt;

  const RecommendedService({
    required this.id,
    required this.inspectionId,
    required this.serviceId,
    required this.serviceName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.priority = 1,
    this.urgency = UrgencyLevel.normal,
    this.notesAr,
    this.notesEn,
    this.isApproved = false,
    required this.createdAt,
  });

  factory RecommendedService.fromJson(Map<String, dynamic> json) {
    return RecommendedService(
      id: json['id'] as int,
      inspectionId: json['inspection_id'] as int,
      serviceId: json['service_id'] as int,
      serviceName: json['service_name'] as String? ?? 'Unknown',
      quantity: json['quantity'] as int? ?? 1,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0,
      priority: json['priority'] as int? ?? 1,
      urgency: UrgencyLevel.values.byName(
        json['urgency'] as String? ?? 'normal',
      ),
      notesAr: json['notes_ar'] as String?,
      notesEn: json['notes_en'] as String?,
      isApproved: json['is_approved'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [id, inspectionId];
}

// =========================================================================
// Attachment
// =========================================================================

class Attachment extends Equatable {
  final int id;
  final int inspectionId;
  final String fileName;
  final String filePath;
  final String? fileType;
  final int? fileSize;
  final String? mimeType;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? uploadCategory;
  final bool isVisibleToCustomer;
  final bool isVisibleToSales;
  final bool isVerified;
  final DateTime uploadedAt;

  const Attachment({
    required this.id,
    required this.inspectionId,
    required this.fileName,
    required this.filePath,
    this.fileType,
    this.fileSize,
    this.mimeType,
    this.descriptionAr,
    this.descriptionEn,
    this.uploadCategory,
    this.isVisibleToCustomer = true,
    this.isVisibleToSales = false,
    this.isVerified = false,
    required this.uploadedAt,
  });

  bool get isImage => fileType?.toLowerCase() == 'image';
  bool get isPdf => mimeType?.contains('pdf') ?? false;

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] as int,
      inspectionId: json['inspection_id'] as int,
      fileName: json['file_name'] as String,
      filePath: json['file_path'] as String,
      fileType: json['file_type'] as String?,
      fileSize: json['file_size'] as int?,
      mimeType: json['mime_type'] as String?,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      uploadCategory: json['upload_category'] as String?,
      isVisibleToCustomer: json['is_visible_to_customer'] as bool? ?? true,
      isVisibleToSales: json['is_visible_to_sales'] as bool? ?? false,
      isVerified: json['is_verified'] as bool? ?? false,
      uploadedAt: DateTime.parse(json['uploaded_at'] as String),
    );
  }

  @override
  List<Object?> get props => [id, inspectionId];
}

// =========================================================================
// Rating
// =========================================================================

class InspectionRating extends Equatable {
  final int id;
  final int inspectionId;
  final int ratedById;
  final String ratedRole;
  final int? overallRating;
  final int? inspectorProfessionalism;
  final int? reportQuality;
  final int? timeliness;
  final String? comments;
  final String? suggestionsAr;
  final String? suggestionsEn;
  final DateTime createdAt;

  const InspectionRating({
    required this.id,
    required this.inspectionId,
    required this.ratedById,
    required this.ratedRole,
    this.overallRating,
    this.inspectorProfessionalism,
    this.reportQuality,
    this.timeliness,
    this.comments,
    this.suggestionsAr,
    this.suggestionsEn,
    required this.createdAt,
  });

  factory InspectionRating.fromJson(Map<String, dynamic> json) {
    return InspectionRating(
      id: json['id'] as int,
      inspectionId: json['inspection_id'] as int,
      ratedById: json['rated_by_id'] as int,
      ratedRole: json['rated_role'] as String? ?? 'unknown',
      overallRating: json['overall_rating'] as int?,
      inspectorProfessionalism: json['inspector_professionalism'] as int?,
      reportQuality: json['report_quality'] as int?,
      timeliness: json['timeliness'] as int?,
      comments: json['comments'] as String?,
      suggestionsAr: json['suggestions_ar'] as String?,
      suggestionsEn: json['suggestions_en'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [id, inspectionId];
}

// =========================================================================
// Main Inspection
// =========================================================================

class Inspection extends Equatable {
  final int id;
  final String inspectionCode;
  final int inspectionTypeId;
  final InspectionType? inspectionType;
  final int? templateId;
  final int customerId;
  final Customer? customer;
  final int vehicleId;
  final Vehicle? vehicle;
  final int inspectorId;
  final int? supervisorId;
  final InspectionStatusEnum status;
  final int priorityLevel;
  final Map<String, dynamic>? findings;
  final Map<String, dynamic>? recommendations;
  final double? estimatedCost;
  final double? actualCost;
  final int? estimatedDurationHours;
  final int? actualDurationHours;
  final String? internalNotes;
  final String? customerNotes;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? transferredAt;

  // القوائم
  final List<InspectionProblem>? problems;
  final List<RecommendedService>? recommendedServices;
  final List<Attachment>? attachments;
  final List<InspectionRating>? ratings;

  const Inspection({
    required this.id,
    required this.inspectionCode,
    required this.inspectionTypeId,
    this.inspectionType,
    this.templateId,
    required this.customerId,
    this.customer,
    required this.vehicleId,
    this.vehicle,
    required this.inspectorId,
    this.supervisorId,
    this.status = InspectionStatusEnum.draft,
    this.priorityLevel = 1,
    this.findings,
    this.recommendations,
    this.estimatedCost,
    this.actualCost,
    this.estimatedDurationHours,
    this.actualDurationHours,
    this.internalNotes,
    this.customerNotes,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    this.transferredAt,
    this.problems,
    this.recommendedServices,
    this.attachments,
    this.ratings,
  });

  String get statusDisplay {
    switch (status) {
      case InspectionStatusEnum.draft:
        return 'مسودة';
      case InspectionStatusEnum.inProgress:
        return 'قيد التنفيذ';
      case InspectionStatusEnum.completed:
        return 'مكتمل';
      case InspectionStatusEnum.review:
        return 'قيد المراجعة';
      case InspectionStatusEnum.approved:
        return 'موافق عليه';
      case InspectionStatusEnum.transferredToSales:
        return 'منقول للمبيعات';
    }
  }

  String get createdAtFormatted {
    return DateFormat('yyyy-MM-dd HH:mm', 'ar_SA').format(createdAt);
  }

  double get totalRecommendedCost {
    if (recommendedServices == null) return 0.0;
    return recommendedServices!.fold<double>(
      0.0,
      (sum, service) => sum + service.totalPrice,
    );
  }

  double get avgRating {
    if (ratings == null || ratings!.isEmpty) return 0;
    final sum = ratings!.fold(
      0.0,
      (sum, rating) => sum + (rating.overallRating ?? 0),
    );
    return sum / ratings!.length;
  }

  factory Inspection.fromJson(Map<String, dynamic> json) {
    return Inspection(
      id: json['id'] as int,
      inspectionCode: json['inspection_code'] as String,
      inspectionTypeId: json['inspection_type_id'] as int,
      inspectionType: json['inspection_type'] != null
          ? InspectionType.fromJson(json['inspection_type'])
          : null,
      templateId: json['template_id'] as int?,
      customerId: json['customer_id'] as int,
      customer: json['customer'] != null
          ? Customer.fromJson(json['customer'])
          : null,
      vehicleId: json['vehicle_id'] as int,
      vehicle: json['vehicle'] != null
          ? Vehicle.fromJson(json['vehicle'])
          : null,
      inspectorId: json['inspector_id'] as int,
      supervisorId: json['supervisor_id'] as int?,
      status: InspectionStatusEnum.values.byName(
        json['status'] as String? ?? 'draft',
      ),
      priorityLevel: json['priority_level'] as int? ?? 1,
      findings: json['findings'] as Map<String, dynamic>?,
      recommendations: json['recommendations'] as Map<String, dynamic>?,
      estimatedCost: (json['estimated_cost'] as num?)?.toDouble(),
      actualCost: (json['actual_cost'] as num?)?.toDouble(),
      estimatedDurationHours: json['estimated_duration_hours'] as int?,
      actualDurationHours: json['actual_duration_hours'] as int?,
      internalNotes: json['internal_notes'] as String?,
      customerNotes: json['customer_notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'])
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
      transferredAt: json['transferred_at'] != null
          ? DateTime.parse(json['transferred_at'])
          : null,
      problems: json['problems'] != null
          ? (json['problems'] as List)
                .map((p) => InspectionProblem.fromJson(p))
                .toList()
          : null,
      recommendedServices: json['recommended_services'] != null
          ? (json['recommended_services'] as List)
                .map((s) => RecommendedService.fromJson(s))
                .toList()
          : null,
      attachments: json['attachments'] != null
          ? (json['attachments'] as List)
                .map((a) => Attachment.fromJson(a))
                .toList()
          : null,
      ratings: json['ratings'] != null
          ? (json['ratings'] as List)
                .map((r) => InspectionRating.fromJson(r))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'inspection_code': inspectionCode,
    'inspection_type_id': inspectionTypeId,
    'template_id': templateId,
    'customer_id': customerId,
    'vehicle_id': vehicleId,
    'inspector_id': inspectorId,
    'supervisor_id': supervisorId,
    'status': status.name,
    'priority_level': priorityLevel,
    'findings': findings,
    'recommendations': recommendations,
    'estimated_cost': estimatedCost,
    'actual_cost': actualCost,
    'estimated_duration_hours': estimatedDurationHours,
    'actual_duration_hours': actualDurationHours,
    'internal_notes': internalNotes,
    'customer_notes': customerNotes,
  };

  @override
  List<Object?> get props => [id, inspectionCode, status];
}

// =========================================================================
// History
// =========================================================================

class InspectionHistory extends Equatable {
  final int id;
  final int inspectionId;
  final String action;
  final Map<String, dynamic>? oldValues;
  final Map<String, dynamic>? newValues;
  final String? changeReason;
  final DateTime createdAt;

  const InspectionHistory({
    required this.id,
    required this.inspectionId,
    required this.action,
    this.oldValues,
    this.newValues,
    this.changeReason,
    required this.createdAt,
  });

  factory InspectionHistory.fromJson(Map<String, dynamic> json) {
    return InspectionHistory(
      id: json['id'] as int,
      inspectionId: json['inspection_id'] as int,
      action: json['action'] as String,
      oldValues: json['old_values'] as Map<String, dynamic>?,
      newValues: json['new_values'] as Map<String, dynamic>?,
      changeReason: json['change_reason'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [id, inspectionId];
}

// =========================================================================
// Statistics
// =========================================================================

class InspectorStats extends Equatable {
  final int totalInspections;
  final int completedCount;
  final int inProgressCount;
  final double avgRating;

  const InspectorStats({
    required this.totalInspections,
    required this.completedCount,
    required this.inProgressCount,
    required this.avgRating,
  });

  factory InspectorStats.fromJson(Map<String, dynamic> json) {
    return InspectorStats(
      totalInspections: json['total_inspections'] as int? ?? 0,
      completedCount: json['completed_count'] as int? ?? 0,
      inProgressCount: json['in_progress_count'] as int? ?? 0,
      avgRating: (json['avg_rating'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  List<Object?> get props => [totalInspections, completedCount];
}

// =========================================================================
// Requests
// =========================================================================

class CompleteInspectionRequest extends Equatable {
  final Map<String, dynamic> findings;
  final Map<String, dynamic> recommendations;
  final double? actualCost;
  final int? actualDurationHours;
  final String? internalNotes;

  const CompleteInspectionRequest({
    required this.findings,
    required this.recommendations,
    this.actualCost,
    this.actualDurationHours,
    this.internalNotes,
  });

  Map<String, dynamic> toJson() => {
    'findings': findings,
    'recommendations': recommendations,
    'actual_cost': actualCost,
    'actual_duration_hours': actualDurationHours,
    'internal_notes': internalNotes,
  };

  @override
  List<Object?> get props => [findings, recommendations];
}

class CreateInspectionRequest extends Equatable {
  final int customerId;
  final int vehicleId;
  final String inspectionType;
  final int priorityLevel;
  final String? findings;
  final String? recommendations;

  const CreateInspectionRequest({
    required this.customerId,
    required this.vehicleId,
    this.inspectionType = 'standard',
    this.priorityLevel = 1,
    this.findings,
    this.recommendations,
  });

  Map<String, dynamic> toJson() => {
    'customer_id': customerId,
    'vehicle_id': vehicleId,
    'inspection_type': inspectionType,
    'priority_level': priorityLevel,
    'findings': findings,
    'recommendations': recommendations,
  };

  @override
  List<Object?> get props => [
    customerId,
    vehicleId,
    inspectionType,
    priorityLevel,
    findings,
    recommendations,
  ];
}

class CreateRatingRequest extends Equatable {
  final String ratedRole;
  final int? overallRating;
  final int? inspectorProfessionalism;
  final int? reportQuality;
  final int? timeliness;
  final String? comments;
  final String? suggestionsAr;
  final String? suggestionsEn;

  const CreateRatingRequest({
    required this.ratedRole,
    this.overallRating,
    this.inspectorProfessionalism,
    this.reportQuality,
    this.timeliness,
    this.comments,
    this.suggestionsAr,
    this.suggestionsEn,
  });

  Map<String, dynamic> toJson() => {
    'rated_role': ratedRole,
    'overall_rating': overallRating,
    'inspector_professionalism': inspectorProfessionalism,
    'report_quality': reportQuality,
    'timeliness': timeliness,
    'comments': comments,
    'suggestions_ar': suggestionsAr,
    'suggestions_en': suggestionsEn,
  };

  @override
  List<Object?> get props => [
    ratedRole,
    overallRating,
    inspectorProfessionalism,
    reportQuality,
    timeliness,
    comments,
    suggestionsAr,
    suggestionsEn,
  ];
}

// Type alias for Decimal
typedef Decimal = double;
