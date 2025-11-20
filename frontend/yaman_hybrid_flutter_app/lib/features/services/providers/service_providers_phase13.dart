// ============================================================================
// PHASE 13: Services Management System - Riverpod Providers
// State management for Services with real-time updates
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/service_models_phase13.dart';
import '../services/service_service_phase13.dart';
import 'package:yaman_hybrid_flutter_app/core/providers/rbac_provider.dart';

// ============================================================================
// SERVICE PROVIDER (Singleton)
// ============================================================================

final serviceServiceProvider = Provider<ServiceService>((ref) {
  final rbac = ref.watch(rbacProvider);
  return ServiceService(rbac?.token ?? '');
});

// ============================================================================
// SERVICE CATEGORIES PROVIDERS
// ============================================================================

final serviceCategoriesProvider = FutureProvider<List<ServiceCategory>>((
  ref,
) async {
  final service = ref.watch(serviceServiceProvider);
  return service.getCategories();
});

final serviceCategoryProvider = FutureProvider.family<ServiceCategory?, String>(
  (ref, id) async {
    final categories = await ref.watch(serviceCategoriesProvider.future);
    return categories.firstWhere(
      (c) => c.id == id,
      orElse: () => null as dynamic,
    );
  },
);

// ============================================================================
// SERVICES LIST PROVIDERS
// ============================================================================

class ServiceFilters {
  final String? categoryId;
  final bool? isActive;
  final bool? isFeatured;
  final double? minPrice;
  final double? maxPrice;
  final String? searchQuery;
  final int page;
  final int pageSize;

  const ServiceFilters({
    this.categoryId,
    this.isActive = true,
    this.isFeatured,
    this.minPrice,
    this.maxPrice,
    this.searchQuery,
    this.page = 0,
    this.pageSize = 20,
  });

  ServiceFilters copyWith({
    String? categoryId,
    bool? isActive,
    bool? isFeatured,
    double? minPrice,
    double? maxPrice,
    String? searchQuery,
    int? page,
    int? pageSize,
  }) {
    return ServiceFilters(
      categoryId: categoryId ?? this.categoryId,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }
}

final serviceFiltersProvider = StateProvider<ServiceFilters>((ref) {
  return const ServiceFilters();
});

final servicesProvider = FutureProvider.autoDispose<List<Service>>((ref) async {
  final service = ref.watch(serviceServiceProvider);
  final filters = ref.watch(serviceFiltersProvider);

  return service.getServices(
    categoryId: filters.categoryId,
    isActive: filters.isActive,
    isFeatured: filters.isFeatured,
    minPrice: filters.minPrice,
    maxPrice: filters.maxPrice,
    searchQuery: filters.searchQuery,
    skip: filters.page * filters.pageSize,
    limit: filters.pageSize,
  );
});

final featuredServicesProvider = FutureProvider.autoDispose<List<Service>>((
  ref,
) async {
  final service = ref.watch(serviceServiceProvider);
  return service.getServices(isActive: true, isFeatured: true, limit: 10);
});

final searchServicesProvider = FutureProvider.family<List<Service>, String>((
  ref,
  query,
) async {
  if (query.isEmpty) return [];
  final service = ref.watch(serviceServiceProvider);
  return service.searchServices(query);
});

// ============================================================================
// SINGLE SERVICE PROVIDER
// ============================================================================

final serviceDetailProvider = FutureProvider.autoDispose
    .family<Service?, String>((ref, id) async {
      final service = ref.watch(serviceServiceProvider);
      try {
        return await service.getServiceDetail(id);
      } catch (e) {
        return null;
      }
    });

// ============================================================================
// SERVICE CREATION/UPDATE/DELETE PROVIDERS
// ============================================================================

final createServiceProvider = FutureProvider.autoDispose
    .family<Service?, Map<String, dynamic>>((ref, data) async {
      final service = ref.watch(serviceServiceProvider);
      try {
        final created = await service.createService(data);
        ref.invalidate(servicesProvider);
        ref.invalidate(serviceCategoriesProvider);
        return created;
      } catch (e) {
        rethrow;
      }
    });

final updateServiceProvider = FutureProvider.autoDispose
    .family<Service?, Map<String, dynamic>>((ref, data) async {
      final service = ref.watch(serviceServiceProvider);
      final serviceId = data['id'] as String;
      try {
        final updated = await service.updateService(serviceId, data);
        ref.invalidate(servicesProvider);
        ref.invalidate(serviceDetailProvider(serviceId));
        return updated;
      } catch (e) {
        rethrow;
      }
    });

final deleteServiceProvider = FutureProvider.autoDispose.family<bool, String>((
  ref,
  id,
) async {
  final service = ref.watch(serviceServiceProvider);
  try {
    await service.deleteService(id);
    ref.invalidate(servicesProvider);
    ref.invalidate(serviceDetailProvider(id));
    return true;
  } catch (e) {
    rethrow;
  }
});

final toggleFeaturedProvider = FutureProvider.autoDispose
    .family<Service?, String>((ref, id) async {
      final service = ref.watch(serviceServiceProvider);
      try {
        final toggled = await service.toggleFeatured(id);
        ref.invalidate(servicesProvider);
        ref.invalidate(serviceDetailProvider(id));
        ref.invalidate(featuredServicesProvider);
        return toggled;
      } catch (e) {
        rethrow;
      }
    });

// ============================================================================
// SERVICE IMAGES PROVIDERS
// ============================================================================

final serviceImagesProvider = FutureProvider.family<List<ServiceImage>, String>(
  (ref, serviceId) async {
    final service = ref.watch(serviceServiceProvider);
    return service.getServiceImages(serviceId);
  },
);

final addImageProvider = FutureProvider.autoDispose
    .family<ServiceImage?, Map<String, dynamic>>((ref, data) async {
      final service = ref.watch(serviceServiceProvider);
      final serviceId = data['service_id'] as String;
      try {
        final image = await service.addServiceImage(data);
        ref.invalidate(serviceImagesProvider(serviceId));
        ref.invalidate(serviceDetailProvider(serviceId));
        return image;
      } catch (e) {
        rethrow;
      }
    });

final deleteImageProvider = FutureProvider.autoDispose.family<bool, String>((
  ref,
  imageId,
) async {
  final service = ref.watch(serviceServiceProvider);
  try {
    await service.deleteImage(imageId);
    ref.invalidate(servicesProvider);
    return true;
  } catch (e) {
    rethrow;
  }
});

// ============================================================================
// VEHICLE COMPATIBILITY PROVIDERS
// ============================================================================

final vehicleCompatibilitiesProvider =
    FutureProvider.family<List<ServiceVehicleCompatibility>, String>((
      ref,
      serviceId,
    ) async {
      final service = ref.watch(serviceServiceProvider);
      return service.getVehicleCompatibilities(serviceId);
    });

final addVehicleCompatibilityProvider = FutureProvider.autoDispose
    .family<ServiceVehicleCompatibility?, Map<String, dynamic>>((
      ref,
      data,
    ) async {
      final service = ref.watch(serviceServiceProvider);
      final serviceId = data['service_id'] as String;
      try {
        final compatibility = await service.addVehicleCompatibility(data);
        ref.invalidate(vehicleCompatibilitiesProvider(serviceId));
        ref.invalidate(serviceDetailProvider(serviceId));
        return compatibility;
      } catch (e) {
        rethrow;
      }
    });

// ============================================================================
// ENGINEER SPECIALIZATIONS PROVIDERS
// ============================================================================

final engineerSpecializationsProvider =
    FutureProvider.family<List<EngineerSpecialization>, String>((
      ref,
      engineerId,
    ) async {
      final service = ref.watch(serviceServiceProvider);
      return service.getEngineerSpecializations(engineerId);
    });

final availableEngineersProvider =
    FutureProvider.family<List<EngineerSpecialization>, String>((
      ref,
      serviceId,
    ) async {
      final service = ref.watch(serviceServiceProvider);
      return service.getAvailableEngineers(serviceId);
    });

final assignEngineerSpecializationProvider = FutureProvider.autoDispose
    .family<EngineerSpecialization?, Map<String, dynamic>>((ref, data) async {
      final service = ref.watch(serviceServiceProvider);
      try {
        final specialization = await service.assignEngineerSpecialization(data);
        ref.invalidate(
          engineerSpecializationsProvider(data['engineer_id'] as String),
        );
        ref.invalidate(
          availableEngineersProvider(data['service_id'] as String),
        );
        return specialization;
      } catch (e) {
        rethrow;
      }
    });

// ============================================================================
// PRICING CALCULATION PROVIDERS
// ============================================================================

class PricingRequest {
  final String serviceId;
  final String? vehicleTypeId;
  final int quantity;
  final String? discountCode;
  final String userRole;

  const PricingRequest({
    required this.serviceId,
    this.vehicleTypeId,
    this.quantity = 1,
    this.discountCode,
    this.userRole = 'customer',
  });
}

final calculatePricingProvider = FutureProvider.autoDispose
    .family<ServicePricingResponse?, PricingRequest>((ref, request) async {
      final service = ref.watch(serviceServiceProvider);
      try {
        return await service.calculatePricing(
          serviceId: request.serviceId,
          vehicleTypeId: request.vehicleTypeId,
          quantity: request.quantity,
          discountCode: request.discountCode,
          userRole: request.userRole,
        );
      } catch (e) {
        rethrow;
      }
    });

final validateDiscountCodeProvider = FutureProvider.autoDispose
    .family<bool, String>((ref, code) async {
      final service = ref.watch(serviceServiceProvider);
      try {
        return await service.validateDiscountCode(code);
      } catch (e) {
        return false;
      }
    });

// ============================================================================
// DISCOUNT CODES PROVIDERS
// ============================================================================

final discountCodesProvider = FutureProvider<List<DiscountCode>>((ref) async {
  final service = ref.watch(serviceServiceProvider);
  return service.getDiscountCodes();
});

final createDiscountCodeProvider = FutureProvider.autoDispose
    .family<DiscountCode?, Map<String, dynamic>>((ref, data) async {
      final service = ref.watch(serviceServiceProvider);
      try {
        final code = await service.createDiscountCode(data);
        ref.invalidate(discountCodesProvider);
        return code;
      } catch (e) {
        rethrow;
      }
    });

// ============================================================================
// SERVICE CHANGE LOGS PROVIDERS
// ============================================================================

final serviceChangeLogsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((
      ref,
      serviceId,
    ) async {
      final service = ref.watch(serviceServiceProvider);
      return service.getServiceLogs(serviceId);
    });

// ============================================================================
// SERVICE NOTIFICATIONS PROVIDERS
// ============================================================================

final serviceNotificationsProvider = FutureProvider<List<ServiceNotification>>((
  ref,
) async {
  final service = ref.watch(serviceServiceProvider);
  return service.getNotifications();
});

final markNotificationReadProvider = FutureProvider.autoDispose
    .family<bool, String>((ref, notificationId) async {
      final service = ref.watch(serviceServiceProvider);
      try {
        await service.markNotificationAsRead(notificationId);
        ref.invalidate(serviceNotificationsProvider);
        return true;
      } catch (e) {
        return false;
      }
    });

// ============================================================================
// ANALYTICS PROVIDERS
// ============================================================================

final serviceAnalyticsProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  final service = ref.watch(serviceServiceProvider);
  return service.getAnalytics();
});

// ============================================================================
// PRICING TIER PROVIDERS
// ============================================================================

final pricingTiersProvider =
    FutureProvider.family<List<ServicePricingTier>, String>((
      ref,
      serviceId,
    ) async {
      final service = ref.watch(serviceServiceProvider);
      return service.getPricingTiers(serviceId);
    });

// ============================================================================
// FORM STATE PROVIDERS
// ============================================================================

final servicFormStateProvider = StateProvider<Map<String, dynamic>>((ref) {
  return {};
});

final selectedCategoryProvider = StateProvider<String?>((ref) => null);
final selectedVehicleTypeProvider = StateProvider<String?>((ref) => null);
final quantityProvider = StateProvider<int>((ref) => 1);
final discountCodeProvider = StateProvider<String>((ref) => '');

// ============================================================================
// COMBINED/COMPUTED PROVIDERS
// ============================================================================

final activeServicesCountProvider = FutureProvider<int>((ref) async {
  final services = await ref.watch(servicesProvider.future);
  return services.where((s) => s.isActive).length;
});

final servicesGroupedByCategoryProvider =
    FutureProvider<Map<String, List<Service>>>((ref) async {
      final services = await ref.watch(servicesProvider.future);
      final grouped = <String, List<Service>>{};

      for (final service in services) {
        final categoryId = service.categoryId;
        if (!grouped.containsKey(categoryId)) {
          grouped[categoryId] = [];
        }
        grouped[categoryId]!.add(service);
      }

      return grouped;
    });

final totalServicesValueProvider = FutureProvider<double>((ref) async {
  final services = await ref.watch(servicesProvider.future);
  return services.fold<double>(0, (sum, s) => sum + s.basePrice);
});

// ============================================================================
// FILTERS & SEARCH ACTIONS
// ============================================================================

final filterByCategory = StateProvider<String?>((ref) => null);
final filterByPriceRange = StateProvider<({double min, double max})?>(
  (ref) => null,
);
final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredServicesProvider = FutureProvider<List<Service>>((ref) async {
  final query = ref.watch(searchQueryProvider);

  if (query.isEmpty) {
    return ref.watch(servicesProvider.future);
  }

  return ref.watch(searchServicesProvider(query).future);
});
