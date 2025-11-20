// مزودات إدارة حالة الفحص - Riverpod
// Inspection State Management Providers - Riverpod

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/inspection_models.dart';
import '../services/inspection_service.dart';

// =========================================================================
// Service Providers
// =========================================================================

final inspectionServiceProvider = Provider((ref) => InspectionService());

// =========================================================================
// Form State Providers
// =========================================================================

/// حالة نموذج الفحص الجديد
final newInspectionFormProvider = StateProvider<NewInspectionForm>((ref) {
  return NewInspectionForm();
});

/// حالة نموذج إضافة مشكلة
final newProblemFormProvider = StateProvider<NewProblemForm>((ref) {
  return NewProblemForm();
});

/// حالة نموذج إضافة خدمة مقترحة
final newServiceFormProvider = StateProvider<NewServiceForm>((ref) {
  return NewServiceForm();
});

// =========================================================================
// Data Providers (Async)
// =========================================================================

/// أنواع الفحص المتاحة
final inspectionTypesProvider = FutureProvider<List<InspectionType>>((
  ref,
) async {
  final service = ref.watch(inspectionServiceProvider);
  return service.getInspectionTypes();
});

/// قوالب الفحص حسب النوع
final inspectionTemplatesProvider =
    FutureProvider.family<List<InspectionTemplate>, int>((ref, typeId) async {
      final service = ref.watch(inspectionServiceProvider);
      return service.getTemplatesByType(typeId);
    });

/// قائمة الفحوصات
final inspectionsListProvider = FutureProvider<(List<Inspection>, int)>((
  ref,
) async {
  final service = ref.watch(inspectionServiceProvider);
  final status = ref.watch(inspectionStatusFilterProvider);
  final customerId = ref.watch(customerFilterProvider);

  return service.listInspections(
    status: status,
    customerId: customerId,
    skip: 0,
    limit: 50,
  );
});

/// تفاصيل فحص محدد
final inspectionDetailProvider = FutureProvider.family<Inspection, int>((
  ref,
  inspectionId,
) async {
  final service = ref.watch(inspectionServiceProvider);
  return service.getInspection(inspectionId);
});

/// مشاكل الفحص
final inspectionProblemsProvider =
    FutureProvider.family<List<InspectionProblem>, int>((
      ref,
      inspectionId,
    ) async {
      final service = ref.watch(inspectionServiceProvider);
      return service.getProblems(inspectionId);
    });

/// الخدمات المقترحة
final recommendedServicesProvider =
    FutureProvider.family<List<RecommendedService>, int>((
      ref,
      inspectionId,
    ) async {
      final service = ref.watch(inspectionServiceProvider);
      return service.getRecommendedServices(inspectionId);
    });

/// المرفقات
final attachmentsProvider = FutureProvider.family<List<Attachment>, int>((
  ref,
  inspectionId,
) async {
  final service = ref.watch(inspectionServiceProvider);
  return service.getAttachments(inspectionId);
});

/// التقييمات
final ratingsProvider = FutureProvider.family<List<InspectionRating>, int>((
  ref,
  inspectionId,
) async {
  final service = ref.watch(inspectionServiceProvider);
  return service.getRatings(inspectionId);
});

/// إحصائيات المهندس
final inspectorStatsProvider = FutureProvider<InspectorStats>((ref) async {
  final service = ref.watch(inspectionServiceProvider);
  return service.getInspectorStats();
});

/// تاريخ الفحص
final inspectionHistoryProvider =
    FutureProvider.family<List<InspectionHistory>, int>((
      ref,
      inspectionId,
    ) async {
      final service = ref.watch(inspectionServiceProvider);
      return service.getInspectionHistory(inspectionId);
    });

// =========================================================================
// Filter Providers
// =========================================================================

/// مرشح الحالة
final inspectionStatusFilterProvider = StateProvider<String?>((ref) => null);

/// مرشح العميل
final customerFilterProvider = StateProvider<int?>((ref) => null);

/// مرشح نوع الفحص
final inspectionTypeFilterProvider = StateProvider<int?>((ref) => null);

// =========================================================================
// Current Selection Providers
// =========================================================================

/// الفحص المختار حالياً
final selectedInspectionProvider = StateProvider<Inspection?>((ref) => null);

/// الفحص المختار تفصيلاً
final selectedInspectionDetailProvider = StateProvider<Inspection?>(
  (ref) => null,
);

// =========================================================================
// Pagination Provider
// =========================================================================

final inspectionPaginationProvider = StateProvider<PaginationState>((ref) {
  return PaginationState(skip: 0, limit: 50);
});

class PaginationState {
  final int skip;
  final int limit;

  PaginationState({required this.skip, required this.limit});

  PaginationState copyWith({int? skip, int? limit}) {
    return PaginationState(skip: skip ?? this.skip, limit: limit ?? this.limit);
  }
}

// =========================================================================
// Search Provider
// =========================================================================

final inspectionSearchProvider = StateProvider<String>((ref) => '');

// =========================================================================
// Computed/Derived Providers
// =========================================================================

/// الفحوصات المحلية المرشحة والمبحوث عنها
final filteredInspectionsProvider = Provider<List<Inspection>>((ref) {
  final inspectionsAsync = ref.watch(inspectionsListProvider);
  final searchQuery = ref.watch(inspectionSearchProvider);

  return inspectionsAsync.when(
    data: (data) {
      var filtered = data.$1;

      if (searchQuery.isNotEmpty) {
        filtered = filtered.where((inspection) {
          return inspection.inspectionCode.contains(searchQuery) ||
              inspection.status.displayName.contains(searchQuery);
        }).toList();
      }

      return filtered;
    },
    loading: () => [],
    error: (err, stack) => [],
  );
});

// =========================================================================
// Form Model Classes
// =========================================================================

class NewInspectionForm {
  int? inspectionTypeId;
  int? templateId;
  int? customerId;
  int? vehicleId;
  int priorityLevel = 1;
  String? internalNotes;
  String? customerNotes;

  NewInspectionForm({
    this.inspectionTypeId,
    this.templateId,
    this.customerId,
    this.vehicleId,
    this.priorityLevel = 1,
    this.internalNotes,
    this.customerNotes,
  });

  bool get isValid =>
      inspectionTypeId != null && customerId != null && vehicleId != null;

  NewInspectionForm copyWith({
    int? inspectionTypeId,
    int? templateId,
    int? customerId,
    int? vehicleId,
    int? priorityLevel,
    String? internalNotes,
    String? customerNotes,
  }) {
    return NewInspectionForm(
      inspectionTypeId: inspectionTypeId ?? this.inspectionTypeId,
      templateId: templateId ?? this.templateId,
      customerId: customerId ?? this.customerId,
      vehicleId: vehicleId ?? this.vehicleId,
      priorityLevel: priorityLevel ?? this.priorityLevel,
      internalNotes: internalNotes ?? this.internalNotes,
      customerNotes: customerNotes ?? this.customerNotes,
    );
  }
}

class NewProblemForm {
  int? categoryId;
  String? titleAr;
  String? titleEn;
  String? descriptionAr;
  String? descriptionEn;
  String severity = 'low';
  Decimal? repairCost;
  int? estimatedRepairTime;

  bool get isValid =>
      categoryId != null &&
      titleAr != null &&
      titleAr!.isNotEmpty &&
      titleEn != null &&
      titleEn!.isNotEmpty;
}

class NewServiceForm {
  int? serviceId;
  int quantity = 1;
  Decimal? unitPrice;
  int priority = 1;
  String urgency = 'normal';
  String? notesAr;
  String? notesEn;

  bool get isValid =>
      serviceId != null && quantity > 0 && unitPrice != null && unitPrice! > 0;
}

// =========================================================================
// Action Providers - للعمليات
// =========================================================================

/// إنشاء فحص جديد
final createInspectionProvider = FutureProvider.autoDispose
    .family<Inspection, NewInspectionForm>((ref, form) async {
      final service = ref.watch(inspectionServiceProvider);
      if (form.inspectionTypeId == null ||
          form.customerId == null ||
          form.vehicleId == null) {
        throw Exception(
          'Missing required fields: inspectionTypeId, customerId, or vehicleId',
        );
      }
      return service.createInspection(
        form.inspectionTypeId!,
        form.customerId!,
        form.vehicleId!,
      );
    });

/// تحديث الفحص
final updateInspectionProvider = FutureProvider.autoDispose
    .family<Inspection, (int, Map<String, dynamic>)>((ref, params) async {
      final service = ref.watch(inspectionServiceProvider);
      return service.updateInspection(params.$1, params.$2);
    });

/// إكمال الفحص
final completeInspectionProvider = FutureProvider.autoDispose
    .family<Inspection, (int, CompleteInspectionRequest)>((ref, params) async {
      final service = ref.watch(inspectionServiceProvider);
      return service.completeInspection(params.$1, params.$2);
    });

/// نقل الفحص للمبيعات
final transferToSalesProvider = FutureProvider.autoDispose
    .family<Inspection, (int, String?)>((ref, params) async {
      final service = ref.watch(inspectionServiceProvider);
      return service.transferToSales(params.$1, params.$2);
    });

/// إضافة مشكلة
final addProblemProvider = FutureProvider.autoDispose
    .family<InspectionProblem, (int, NewProblemForm)>((ref, params) async {
      final service = ref.watch(inspectionServiceProvider);
      final form = params.$2;
      return service.addProblem(
        params.$1,
        categoryId: form.categoryId!,
        titleAr: form.titleAr!,
        titleEn: form.titleEn!,
        descriptionAr: form.descriptionAr,
        descriptionEn: form.descriptionEn,
        severity: form.severity,
        repairCost: form.repairCost,
        estimatedRepairTime: form.estimatedRepairTime,
      );
    });

/// إضافة خدمة مقترحة
final addRecommendedServiceProvider = FutureProvider.autoDispose
    .family<RecommendedService, (int, NewServiceForm)>((ref, params) async {
      final service = ref.watch(inspectionServiceProvider);
      final form = params.$2;
      return service.addRecommendedService(
        params.$1,
        serviceId: form.serviceId!,
        quantity: form.quantity,
        unitPrice: form.unitPrice!.toDouble(),
        priority: form.priority,
        urgency: form.urgency,
        notesAr: form.notesAr,
        notesEn: form.notesEn,
      );
    });

/// رفع مرفق
final uploadAttachmentProvider = FutureProvider.autoDispose
    .family<
      Attachment,
      (int, String, String) // inspectionId, filePath, category
    >((ref, params) async {
      final service = ref.watch(inspectionServiceProvider);
      return service.uploadAttachment(
        params.$1,
        params.$2,
        uploadCategory: params.$3,
      );
    });

/// إضافة تقييم
final addRatingProvider = FutureProvider.autoDispose
    .family<InspectionRating, (int, CreateRatingRequest)>((ref, params) async {
      final service = ref.watch(inspectionServiceProvider);
      return service.addRating(params.$1, params.$2);
    });

// =========================================================================
// Refresh Helpers
// =========================================================================

/// إعادة تحميل الفحوصات
final refreshInspectionsProvider = Provider((ref) {
  return () => ref.refresh(inspectionsListProvider);
});

/// إعادة تحميل تفاصيل فحص محدد
final refreshInspectionDetailProvider = Provider.family<void Function(), int>((
  ref,
  inspectionId,
) {
  return () => ref.refresh(inspectionDetailProvider(inspectionId));
});
