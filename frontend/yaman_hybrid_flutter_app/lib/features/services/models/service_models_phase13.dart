// ============================================================================
// PHASE 13: Services Management System - Models
// Equatable models for Flutter frontend with full Arabic support
// ============================================================================

import 'package:equatable/equatable.dart';

// ============================================================================
// ENUMS
// ============================================================================

enum ExpertiseLevel { beginner, intermediate, expert }

enum DiscountType { percentage, fixed }

enum NotificationType { priceChange, availabilityChange, deletion, creation }

enum NotificationSeverity { info, warning, critical }

// ============================================================================
// SERVICE CATEGORY MODEL
// ============================================================================

class ServiceCategory extends Equatable {
  final String id;
  final String nameAr;
  final String nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? iconName;
  final bool isActive;
  final int displayOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ServiceCategory({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    this.iconName,
    this.isActive = true,
    this.displayOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  String get displayName => nameAr;
  String get displayNameEn => nameEn;

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      id: json['id'],
      nameAr: json['name_ar'],
      nameEn: json['name_en'],
      descriptionAr: json['description_ar'],
      descriptionEn: json['description_en'],
      iconName: json['icon_name'],
      isActive: json['is_active'] ?? true,
      displayOrder: json['display_order'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name_ar': nameAr,
    'name_en': nameEn,
    'description_ar': descriptionAr,
    'description_en': descriptionEn,
    'icon_name': iconName,
    'is_active': isActive,
    'display_order': displayOrder,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    id,
    nameAr,
    nameEn,
    descriptionAr,
    descriptionEn,
    iconName,
    isActive,
    displayOrder,
    createdAt,
    updatedAt,
  ];
}

// ============================================================================
// SERVICE IMAGE MODEL
// ============================================================================

class ServiceImage extends Equatable {
  final String id;
  final String serviceId;
  final String imageUrl;
  final String? imageBase64;
  final String? altTextAr;
  final String? altTextEn;
  final bool isPrimary;
  final int displayOrder;
  final DateTime createdAt;

  const ServiceImage({
    required this.id,
    required this.serviceId,
    required this.imageUrl,
    this.imageBase64,
    this.altTextAr,
    this.altTextEn,
    this.isPrimary = false,
    this.displayOrder = 0,
    required this.createdAt,
  });

  factory ServiceImage.fromJson(Map<String, dynamic> json) {
    return ServiceImage(
      id: json['id'],
      serviceId: json['service_id'],
      imageUrl: json['image_url'],
      imageBase64: json['image_base64'],
      altTextAr: json['alt_text_ar'],
      altTextEn: json['alt_text_en'],
      isPrimary: json['is_primary'] ?? false,
      displayOrder: json['display_order'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'service_id': serviceId,
    'image_url': imageUrl,
    'image_base64': imageBase64,
    'alt_text_ar': altTextAr,
    'alt_text_en': altTextEn,
    'is_primary': isPrimary,
    'display_order': displayOrder,
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    id,
    serviceId,
    imageUrl,
    imageBase64,
    altTextAr,
    altTextEn,
    isPrimary,
    displayOrder,
    createdAt,
  ];
}

// ============================================================================
// VEHICLE TYPE MODEL
// ============================================================================

class VehicleType extends Equatable {
  final String id;
  final String makeAr;
  final String makeEn;
  final String modelAr;
  final String modelEn;
  final int? yearFrom;
  final int? yearTo;
  final String? engineType;
  final bool isActive;
  final DateTime createdAt;

  const VehicleType({
    required this.id,
    required this.makeAr,
    required this.makeEn,
    required this.modelAr,
    required this.modelEn,
    this.yearFrom,
    this.yearTo,
    this.engineType,
    this.isActive = true,
    required this.createdAt,
  });

  String get displayName => '$makeAr $modelAr';
  String get displayNameEn => '$makeEn $modelEn';
  String get yearRange => yearFrom != null && yearTo != null
      ? '$yearFrom - $yearTo'
      : yearFrom?.toString() ?? '';

  factory VehicleType.fromJson(Map<String, dynamic> json) {
    return VehicleType(
      id: json['id'],
      makeAr: json['make_ar'],
      makeEn: json['make_en'],
      modelAr: json['model_ar'],
      modelEn: json['model_en'],
      yearFrom: json['year_from'],
      yearTo: json['year_to'],
      engineType: json['engine_type'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'make_ar': makeAr,
    'make_en': makeEn,
    'model_ar': modelAr,
    'model_en': modelEn,
    'year_from': yearFrom,
    'year_to': yearTo,
    'engine_type': engineType,
    'is_active': isActive,
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    id,
    makeAr,
    makeEn,
    modelAr,
    modelEn,
    yearFrom,
    yearTo,
    engineType,
    isActive,
    createdAt,
  ];
}

// ============================================================================
// SERVICE VEHICLE COMPATIBILITY MODEL
// ============================================================================

class ServiceVehicleCompatibility extends Equatable {
  final String id;
  final String serviceId;
  final String vehicleTypeId;
  final double priceAdjustment;
  final int estimatedMinutesAdjustment;
  final String? notesAr;
  final String? notesEn;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;
  final VehicleType? vehicleType;

  const ServiceVehicleCompatibility({
    required this.id,
    required this.serviceId,
    required this.vehicleTypeId,
    this.priceAdjustment = 0,
    this.estimatedMinutesAdjustment = 0,
    this.notesAr,
    this.notesEn,
    this.isAvailable = true,
    required this.createdAt,
    required this.updatedAt,
    this.vehicleType,
  });

  factory ServiceVehicleCompatibility.fromJson(Map<String, dynamic> json) {
    return ServiceVehicleCompatibility(
      id: json['id'],
      serviceId: json['service_id'],
      vehicleTypeId: json['vehicle_type_id'],
      priceAdjustment: (json['price_adjustment'] as num?)?.toDouble() ?? 0,
      estimatedMinutesAdjustment: json['estimated_minutes_adjustment'] ?? 0,
      notesAr: json['notes_ar'],
      notesEn: json['notes_en'],
      isAvailable: json['is_available'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      vehicleType: json['vehicle_type'] != null
          ? VehicleType.fromJson(json['vehicle_type'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'service_id': serviceId,
    'vehicle_type_id': vehicleTypeId,
    'price_adjustment': priceAdjustment,
    'estimated_minutes_adjustment': estimatedMinutesAdjustment,
    'notes_ar': notesAr,
    'notes_en': notesEn,
    'is_available': isAvailable,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'vehicle_type': vehicleType?.toJson(),
  };

  @override
  List<Object?> get props => [
    id,
    serviceId,
    vehicleTypeId,
    priceAdjustment,
    estimatedMinutesAdjustment,
    notesAr,
    notesEn,
    isAvailable,
    createdAt,
    updatedAt,
    vehicleType,
  ];
}

// ============================================================================
// ENGINEER SPECIALIZATION MODEL
// ============================================================================

class EngineerSpecialization extends Equatable {
  final String id;
  final String engineerId;
  final String serviceId;
  final ExpertiseLevel expertiseLevel;
  final String? certificationNumber;
  final DateTime? certificationExpiry;
  final bool isPrimarySpecialization;
  final int experienceYears;
  final double rating;
  final int totalServicesCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  const EngineerSpecialization({
    required this.id,
    required this.engineerId,
    required this.serviceId,
    this.expertiseLevel = ExpertiseLevel.intermediate,
    this.certificationNumber,
    this.certificationExpiry,
    this.isPrimarySpecialization = false,
    this.experienceYears = 0,
    this.rating = 0,
    this.totalServicesCompleted = 0,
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

  factory EngineerSpecialization.fromJson(Map<String, dynamic> json) {
    return EngineerSpecialization(
      id: json['id'],
      engineerId: json['engineer_id'],
      serviceId: json['service_id'],
      expertiseLevel: ExpertiseLevel.values.firstWhere(
        (e) => e.toString().split('.').last == json['expertise_level'],
        orElse: () => ExpertiseLevel.intermediate,
      ),
      certificationNumber: json['certification_number'],
      certificationExpiry: json['certification_expiry'] != null
          ? DateTime.parse(json['certification_expiry'])
          : null,
      isPrimarySpecialization: json['is_primary_specialization'] ?? false,
      experienceYears: json['experience_years'] ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      totalServicesCompleted: json['total_services_completed'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'engineer_id': engineerId,
    'service_id': serviceId,
    'expertise_level': expertiseLevel.toString().split('.').last,
    'certification_number': certificationNumber,
    'certification_expiry': certificationExpiry?.toIso8601String(),
    'is_primary_specialization': isPrimarySpecialization,
    'experience_years': experienceYears,
    'rating': rating,
    'total_services_completed': totalServicesCompleted,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    id,
    engineerId,
    serviceId,
    expertiseLevel,
    certificationNumber,
    certificationExpiry,
    isPrimarySpecialization,
    experienceYears,
    rating,
    totalServicesCompleted,
    createdAt,
    updatedAt,
  ];
}

// ============================================================================
// SERVICE PRICING TIER MODEL
// ============================================================================

class ServicePricingTier extends Equatable {
  final String id;
  final String serviceId;
  final String tierNameAr;
  final String tierNameEn;
  final int minQuantity;
  final int? maxQuantity;
  final double discountPercentage;
  final double fixedDiscount;
  final double? customPrice;
  final bool isActive;
  final DateTime validFrom;
  final DateTime? validUntil;
  final DateTime createdAt;

  const ServicePricingTier({
    required this.id,
    required this.serviceId,
    required this.tierNameAr,
    required this.tierNameEn,
    this.minQuantity = 1,
    this.maxQuantity,
    this.discountPercentage = 0,
    this.fixedDiscount = 0,
    this.customPrice,
    this.isActive = true,
    required this.validFrom,
    this.validUntil,
    required this.createdAt,
  });

  bool get isValid {
    final now = DateTime.now();
    return isActive &&
        now.isAfter(validFrom) &&
        (validUntil == null || now.isBefore(validUntil!));
  }

  factory ServicePricingTier.fromJson(Map<String, dynamic> json) {
    return ServicePricingTier(
      id: json['id'],
      serviceId: json['service_id'],
      tierNameAr: json['tier_name_ar'],
      tierNameEn: json['tier_name_en'],
      minQuantity: json['min_quantity'] ?? 1,
      maxQuantity: json['max_quantity'],
      discountPercentage:
          (json['discount_percentage'] as num?)?.toDouble() ?? 0,
      fixedDiscount: (json['fixed_discount'] as num?)?.toDouble() ?? 0,
      customPrice: (json['custom_price'] as num?)?.toDouble(),
      isActive: json['is_active'] ?? true,
      validFrom: DateTime.parse(json['valid_from']),
      validUntil: json['valid_until'] != null
          ? DateTime.parse(json['valid_until'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'service_id': serviceId,
    'tier_name_ar': tierNameAr,
    'tier_name_en': tierNameEn,
    'min_quantity': minQuantity,
    'max_quantity': maxQuantity,
    'discount_percentage': discountPercentage,
    'fixed_discount': fixedDiscount,
    'custom_price': customPrice,
    'is_active': isActive,
    'valid_from': validFrom.toIso8601String(),
    'valid_until': validUntil?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    id,
    serviceId,
    tierNameAr,
    tierNameEn,
    minQuantity,
    maxQuantity,
    discountPercentage,
    fixedDiscount,
    customPrice,
    isActive,
    validFrom,
    validUntil,
    createdAt,
  ];
}

// ============================================================================
// DISCOUNT CODE MODEL
// ============================================================================

class DiscountCode extends Equatable {
  final String id;
  final String code;
  final String? descriptionAr;
  final String? descriptionEn;
  final DiscountType discountType;
  final double discountValue;
  final int maxUsage;
  final int usageCount;
  final List<String>? applicableServices;
  final List<String>? applicableCategories;
  final List<String>? applicableRoles;
  final double minOrderValue;
  final bool isActive;
  final DateTime validFrom;
  final DateTime? validUntil;
  final DateTime createdAt;

  const DiscountCode({
    required this.id,
    required this.code,
    this.descriptionAr,
    this.descriptionEn,
    required this.discountType,
    required this.discountValue,
    this.maxUsage = -1,
    this.usageCount = 0,
    this.applicableServices,
    this.applicableCategories,
    this.applicableRoles,
    this.minOrderValue = 0,
    this.isActive = true,
    required this.validFrom,
    this.validUntil,
    required this.createdAt,
  });

  bool get isExpired =>
      validUntil != null && validUntil!.isBefore(DateTime.now());

  bool get isUsageLimitReached => maxUsage > 0 && usageCount >= maxUsage;

  bool get isValid => isActive && !isExpired && !isUsageLimitReached;

  factory DiscountCode.fromJson(Map<String, dynamic> json) {
    return DiscountCode(
      id: json['id'],
      code: json['code'],
      descriptionAr: json['description_ar'],
      descriptionEn: json['description_en'],
      discountType: DiscountType.values.firstWhere(
        (e) => e.toString().split('.').last == json['discount_type'],
        orElse: () => DiscountType.percentage,
      ),
      discountValue: (json['discount_value'] as num?)?.toDouble() ?? 0,
      maxUsage: json['max_usage'] ?? -1,
      usageCount: json['usage_count'] ?? 0,
      applicableServices: (json['applicable_services'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      applicableCategories: (json['applicable_categories'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      applicableRoles: (json['applicable_roles'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      minOrderValue: (json['min_order_value'] as num?)?.toDouble() ?? 0,
      isActive: json['is_active'] ?? true,
      validFrom: DateTime.parse(json['valid_from']),
      validUntil: json['valid_until'] != null
          ? DateTime.parse(json['valid_until'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'description_ar': descriptionAr,
    'description_en': descriptionEn,
    'discount_type': discountType.toString().split('.').last,
    'discount_value': discountValue,
    'max_usage': maxUsage,
    'usage_count': usageCount,
    'applicable_services': applicableServices,
    'applicable_categories': applicableCategories,
    'applicable_roles': applicableRoles,
    'min_order_value': minOrderValue,
    'is_active': isActive,
    'valid_from': validFrom.toIso8601String(),
    'valid_until': validUntil?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    id,
    code,
    descriptionAr,
    descriptionEn,
    discountType,
    discountValue,
    maxUsage,
    usageCount,
    applicableServices,
    applicableCategories,
    applicableRoles,
    minOrderValue,
    isActive,
    validFrom,
    validUntil,
    createdAt,
  ];
}

// ============================================================================
// SERVICE MODEL (Main)
// ============================================================================

class Service extends Equatable {
  final String id;
  final String categoryId;
  final String nameAr;
  final String nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final double basePrice;
  final int estimatedMinutes;
  final bool isTimeBased;
  final double? pricePerMinute;
  final bool isActive;
  final bool isFeatured;
  final List<String>? visibilityRoles;
  final Map<String, dynamic>? serviceMetadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? createdBy;
  final String? updatedBy;
  final ServiceCategory? category;
  final List<ServiceImage>? images;
  final List<ServiceVehicleCompatibility>? vehicleCompatibility;
  final List<EngineerSpecialization>? engineerSpecializations;
  final List<ServicePricingTier>? pricingTiers;
  final int? imageCount;
  final int? vehicleCompatibilityCount;
  final int? availableEngineers;
  final String? primaryImage;

  const Service({
    required this.id,
    required this.categoryId,
    required this.nameAr,
    required this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.basePrice,
    required this.estimatedMinutes,
    this.isTimeBased = false,
    this.pricePerMinute,
    this.isActive = true,
    this.isFeatured = false,
    this.visibilityRoles,
    this.serviceMetadata,
    required this.createdAt,
    required this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.category,
    this.images,
    this.vehicleCompatibility,
    this.engineerSpecializations,
    this.pricingTiers,
    this.imageCount,
    this.vehicleCompatibilityCount,
    this.availableEngineers,
    this.primaryImage,
  });

  String get displayName => nameAr;
  String get displayNameEn => nameEn;

  String get priceFormatted => 'ر.س ${basePrice.toStringAsFixed(2)}';
  String get durationFormatted => '$estimatedMinutes دقيقة';

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      categoryId: json['category_id'],
      nameAr: json['name_ar'],
      nameEn: json['name_en'],
      descriptionAr: json['description_ar'],
      descriptionEn: json['description_en'],
      basePrice: (json['base_price'] as num?)?.toDouble() ?? 0,
      estimatedMinutes: json['estimated_minutes'] ?? 0,
      isTimeBased: json['is_time_based'] ?? false,
      pricePerMinute: (json['price_per_minute'] as num?)?.toDouble(),
      isActive: json['is_active'] ?? true,
      isFeatured: json['is_featured'] ?? false,
      visibilityRoles: (json['visibility_roles'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      serviceMetadata: json['service_metadata'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      category: json['category'] != null
          ? ServiceCategory.fromJson(json['category'])
          : null,
      images: (json['images'] as List?)
          ?.map((e) => ServiceImage.fromJson(e))
          .toList(),
      vehicleCompatibility: (json['vehicle_compatibility'] as List?)
          ?.map((e) => ServiceVehicleCompatibility.fromJson(e))
          .toList(),
      engineerSpecializations: (json['engineer_specializations'] as List?)
          ?.map((e) => EngineerSpecialization.fromJson(e))
          .toList(),
      pricingTiers: (json['pricing_tiers'] as List?)
          ?.map((e) => ServicePricingTier.fromJson(e))
          .toList(),
      imageCount: json['image_count'],
      vehicleCompatibilityCount: json['vehicle_compatibility_count'],
      availableEngineers: json['available_engineers'],
      primaryImage: json['primary_image'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'category_id': categoryId,
    'name_ar': nameAr,
    'name_en': nameEn,
    'description_ar': descriptionAr,
    'description_en': descriptionEn,
    'base_price': basePrice,
    'estimated_minutes': estimatedMinutes,
    'is_time_based': isTimeBased,
    'price_per_minute': pricePerMinute,
    'is_active': isActive,
    'is_featured': isFeatured,
    'visibility_roles': visibilityRoles,
    'service_metadata': serviceMetadata,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'created_by': createdBy,
    'updated_by': updatedBy,
  };

  @override
  List<Object?> get props => [
    id,
    categoryId,
    nameAr,
    nameEn,
    descriptionAr,
    descriptionEn,
    basePrice,
    estimatedMinutes,
    isTimeBased,
    pricePerMinute,
    isActive,
    isFeatured,
    visibilityRoles,
    serviceMetadata,
    createdAt,
    updatedAt,
    createdBy,
    updatedBy,
    category,
    images,
    vehicleCompatibility,
    engineerSpecializations,
    pricingTiers,
    imageCount,
    vehicleCompatibilityCount,
    availableEngineers,
    primaryImage,
  ];
}

// ============================================================================
// SERVICE PRICING RESPONSE MODEL
// ============================================================================

class ServicePricingResponse extends Equatable {
  final String serviceId;
  final double basePrice;
  final double vehicleAdjustment;
  final double quantityDiscount;
  final String? appliedDiscountCode;
  final double discountAmount;
  final double finalPrice;
  final int estimatedMinutes;
  final String currency;

  const ServicePricingResponse({
    required this.serviceId,
    required this.basePrice,
    this.vehicleAdjustment = 0,
    this.quantityDiscount = 0,
    this.appliedDiscountCode,
    this.discountAmount = 0,
    required this.finalPrice,
    required this.estimatedMinutes,
    this.currency = 'SAR',
  });

  String get finalPriceFormatted => 'ر.س ${finalPrice.toStringAsFixed(2)}';
  String get savingsFormatted => discountAmount > 0
      ? 'توفير: ر.س ${discountAmount.toStringAsFixed(2)}'
      : '';

  factory ServicePricingResponse.fromJson(Map<String, dynamic> json) {
    return ServicePricingResponse(
      serviceId: json['service_id'],
      basePrice: (json['base_price'] as num?)?.toDouble() ?? 0,
      vehicleAdjustment: (json['vehicle_adjustment'] as num?)?.toDouble() ?? 0,
      quantityDiscount: (json['quantity_discount'] as num?)?.toDouble() ?? 0,
      appliedDiscountCode: json['applied_discount_code'],
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      finalPrice: (json['final_price'] as num?)?.toDouble() ?? 0,
      estimatedMinutes: json['estimated_minutes'] ?? 0,
      currency: json['currency'] ?? 'SAR',
    );
  }

  @override
  List<Object?> get props => [
    serviceId,
    basePrice,
    vehicleAdjustment,
    quantityDiscount,
    appliedDiscountCode,
    discountAmount,
    finalPrice,
    estimatedMinutes,
    currency,
  ];
}

// ============================================================================
// SERVICE NOTIFICATION MODEL
// ============================================================================

class ServiceNotification extends Equatable {
  final String id;
  final String? serviceId;
  final String notificationType;
  final String titleAr;
  final String titleEn;
  final String messageAr;
  final String messageEn;
  final String severity;
  final bool isRead;
  final DateTime createdAt;

  const ServiceNotification({
    required this.id,
    this.serviceId,
    required this.notificationType,
    required this.titleAr,
    required this.titleEn,
    required this.messageAr,
    required this.messageEn,
    required this.severity,
    this.isRead = false,
    required this.createdAt,
  });

  String get displayTitle => titleAr;
  String get displayMessage => messageAr;

  factory ServiceNotification.fromJson(Map<String, dynamic> json) {
    return ServiceNotification(
      id: json['id'],
      serviceId: json['service_id'],
      notificationType: json['notification_type'],
      titleAr: json['title_ar'],
      titleEn: json['title_en'],
      messageAr: json['message_ar'],
      messageEn: json['message_en'],
      severity: json['severity'] ?? 'info',
      isRead: json['is_read'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    serviceId,
    notificationType,
    titleAr,
    titleEn,
    messageAr,
    messageEn,
    severity,
    isRead,
    createdAt,
  ];
}
