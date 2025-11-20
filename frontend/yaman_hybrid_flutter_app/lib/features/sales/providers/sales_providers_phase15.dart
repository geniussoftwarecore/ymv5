// ============================================================================
// PHASE 15: SALES MANAGEMENT PROVIDERS
// Riverpod state management for sales operations
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sales_models_phase15.dart';
import '../services/sales_service_phase15.dart';

// ============================================================================
// SERVICE PROVIDERS
// ============================================================================

final salesServiceProvider = Provider((ref) {
  return SalesService();
});

// ============================================================================
// DISCOUNT PROVIDERS
// ============================================================================

// Get available discount codes
final availableDiscountsProvider = FutureProvider<List<DiscountCode>>((
  ref,
) async {
  final service = ref.watch(salesServiceProvider);
  return service.getAvailableDiscounts();
});

// Get discount by code
final discountByCodeProvider = FutureProvider.family<DiscountCode?, String>((
  ref,
  code,
) async {
  final service = ref.watch(salesServiceProvider);
  try {
    return await service.getDiscountByCode(code);
  } catch (e) {
    return null;
  }
});

// Apply discount calculation
final applyDiscountProvider =
    FutureProvider.family<
      Map<String, dynamic>?,
      ({String code, double amount, int quantity})
    >((ref, params) async {
      final service = ref.watch(salesServiceProvider);
      try {
        return await service.applyDiscount(
          params.code,
          params.amount,
          params.quantity,
        );
      } catch (e) {
        return null;
      }
    });

// ============================================================================
// PAYMENT METHOD PROVIDERS
// ============================================================================

// Get all payment methods
final paymentMethodsProvider = FutureProvider<List<PaymentMethod>>((ref) async {
  final service = ref.watch(salesServiceProvider);
  return service.getPaymentMethods();
});

// Get all installment plans
final installmentPlansProvider = FutureProvider<List<InstallmentPlan>>((
  ref,
) async {
  final service = ref.watch(salesServiceProvider);
  return service.getInstallmentPlans();
});

// ============================================================================
// SALES ORDER PROVIDERS
// ============================================================================

// Create new sales order state notifier
class SalesOrderNotifier extends StateNotifier<SalesOrder?> {
  final SalesService _service;

  SalesOrderNotifier(this._service) : super(null);

  Future<void> createOrder({
    required int customerId,
    required int serviceId,
    required double basePrice,
    int? engineerId,
    int? discountCodeId,
    int? paymentMethodId,
    int? installmentPlanId,
    String? descriptionAr,
    String? descriptionEn,
    String? notes,
    DateTime? deliveryDate,
  }) async {
    try {
      final order = await _service.createOrder(
        customerId: customerId,
        serviceId: serviceId,
        basePrice: basePrice,
        engineerId: engineerId,
        discountCodeId: discountCodeId,
        paymentMethodId: paymentMethodId,
        installmentPlanId: installmentPlanId,
        descriptionAr: descriptionAr,
        descriptionEn: descriptionEn,
        notes: notes,
        deliveryDate: deliveryDate,
      );
      state = order;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> loadOrder(int orderId) async {
    try {
      final order = await _service.getSalesOrder(orderId);
      state = order;
    } catch (e) {
      rethrow;
    }
  }

  void clear() {
    state = null;
  }
}

final currentSalesOrderProvider =
    StateNotifierProvider<SalesOrderNotifier, SalesOrder?>((ref) {
      final service = ref.watch(salesServiceProvider);
      return SalesOrderNotifier(service);
    });

// Get sales orders list with pagination
final salesOrdersProvider =
    FutureProvider.family<
      ({List<SalesOrder> orders, int total, bool hasMore}),
      ({
        int skip,
        int limit,
        String? status,
        int? customerId,
        int? serviceId,
        int? engineerId,
      })
    >((ref, params) async {
      final service = ref.watch(salesServiceProvider);
      return service.getSalesOrders(
        skip: params.skip,
        limit: params.limit,
        status: params.status,
        customerId: params.customerId,
        serviceId: params.serviceId,
        engineerId: params.engineerId,
      );
    });

// Get single sales order
final salesOrderDetailProvider = FutureProvider.family<SalesOrder, int>((
  ref,
  orderId,
) async {
  final service = ref.watch(salesServiceProvider);
  return service.getSalesOrder(orderId);
});

// Search sales orders
final searchSalesOrdersProvider =
    FutureProvider.family<List<SalesOrder>, String>((ref, query) async {
      final service = ref.watch(salesServiceProvider);
      return service.searchSalesOrders(query);
    });

// Update order status
class UpdateOrderStatusNotifier extends StateNotifier<AsyncValue<SalesOrder>> {
  final SalesService _service;

  UpdateOrderStatusNotifier(this._service) : super(const AsyncValue.loading());

  Future<void> updateStatus(int orderId, String status) async {
    state = const AsyncValue.loading();
    try {
      final order = await _service.updateOrderStatus(orderId, status);
      state = AsyncValue.data(order);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final updateOrderStatusProvider =
    StateNotifierProvider<UpdateOrderStatusNotifier, AsyncValue<SalesOrder>>((
      ref,
    ) {
      final service = ref.watch(salesServiceProvider);
      return UpdateOrderStatusNotifier(service);
    });

// Cancel order
class CancelOrderNotifier extends StateNotifier<AsyncValue<void>> {
  final SalesService _service;

  CancelOrderNotifier(this._service) : super(const AsyncValue.data(null));

  Future<void> cancelOrder(int orderId, String? reason) async {
    state = const AsyncValue.loading();
    try {
      await _service.cancelOrder(orderId, reason);
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final cancelOrderProvider =
    StateNotifierProvider<CancelOrderNotifier, AsyncValue<void>>((ref) {
      final service = ref.watch(salesServiceProvider);
      return CancelOrderNotifier(service);
    });

// ============================================================================
// PAYMENT PROVIDERS
// ============================================================================

// Get payments for order
final orderPaymentsProvider =
    FutureProvider.family<List<PaymentTransaction>, int>((ref, orderId) async {
      final service = ref.watch(salesServiceProvider);
      return service.getOrderPayments(orderId);
    });

// Record new payment
class RecordPaymentNotifier
    extends StateNotifier<AsyncValue<PaymentTransaction>> {
  final SalesService _service;

  RecordPaymentNotifier(this._service) : super(const AsyncValue.loading());

  Future<void> recordPayment({
    required int orderId,
    required int paymentMethodId,
    required double amount,
    String? transactionId,
    String? referenceNumber,
    String? notes,
  }) async {
    state = const AsyncValue.loading();
    try {
      final transaction = await _service.recordPayment(
        orderId: orderId,
        paymentMethodId: paymentMethodId,
        amount: amount,
        transactionId: transactionId,
        referenceNumber: referenceNumber,
        notes: notes,
      );
      state = AsyncValue.data(transaction);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final recordPaymentProvider =
    StateNotifierProvider<
      RecordPaymentNotifier,
      AsyncValue<PaymentTransaction>
    >((ref) {
      final service = ref.watch(salesServiceProvider);
      return RecordPaymentNotifier(service);
    });

// Get installment schedule
final installmentScheduleProvider =
    FutureProvider.family<List<InstallmentPayment>, int>((ref, orderId) async {
      final service = ref.watch(salesServiceProvider);
      return service.getInstallmentSchedule(orderId);
    });

// ============================================================================
// ANALYTICS PROVIDERS
// ============================================================================

// Sales summary
final salesSummaryProvider =
    FutureProvider.family<
      Map<String, dynamic>,
      ({DateTime? startDate, DateTime? endDate})
    >((ref, params) async {
      final service = ref.watch(salesServiceProvider);
      return service.getSalesSummary(
        startDate: params.startDate,
        endDate: params.endDate,
      );
    });

// Daily metrics
final dailyMetricsProvider =
    FutureProvider.family<
      List<Map<String, dynamic>>,
      ({DateTime startDate, DateTime endDate})
    >((ref, params) async {
      final service = ref.watch(salesServiceProvider);
      return service.getDailyMetrics(
        startDate: params.startDate,
        endDate: params.endDate,
      );
    });

// Engineer statistics
final engineerStatsProvider =
    FutureProvider.family<
      Map<String, dynamic>,
      ({DateTime? startDate, DateTime? endDate})
    >((ref, params) async {
      final service = ref.watch(salesServiceProvider);
      return service.getEngineerStatistics(
        startDate: params.startDate,
        endDate: params.endDate,
      );
    });

// Service statistics
final serviceStatsProvider =
    FutureProvider.family<
      Map<String, dynamic>,
      ({DateTime? startDate, DateTime? endDate})
    >((ref, params) async {
      final service = ref.watch(salesServiceProvider);
      return service.getServiceStatistics(
        startDate: params.startDate,
        endDate: params.endDate,
      );
    });

// ============================================================================
// SALES PIPELINE PROVIDERS
// ============================================================================

// Create pipeline opportunity
class CreatePipelineNotifier extends StateNotifier<AsyncValue<SalesPipeline>> {
  final SalesService _service;

  CreatePipelineNotifier(this._service) : super(const AsyncValue.loading());

  Future<void> createOpportunity({
    required int customerId,
    required int serviceId,
    double? estimatedValue,
    double? probabilityPercentage,
    DateTime? nextFollowupDate,
    String? notes,
  }) async {
    state = const AsyncValue.loading();
    try {
      final pipeline = await _service.createPipeline(
        customerId: customerId,
        serviceId: serviceId,
        estimatedValue: estimatedValue,
        probabilityPercentage: probabilityPercentage,
        nextFollowupDate: nextFollowupDate,
        notes: notes,
      );
      state = AsyncValue.data(pipeline);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final createPipelineProvider =
    StateNotifierProvider<CreatePipelineNotifier, AsyncValue<SalesPipeline>>((
      ref,
    ) {
      final service = ref.watch(salesServiceProvider);
      return CreatePipelineNotifier(service);
    });

// ============================================================================
// FORM STATE PROVIDERS
// ============================================================================

// Sales order form state
final salesOrderFormProvider =
    StateProvider<
      ({
        int? customerId,
        int? serviceId,
        double? basePrice,
        int? engineerId,
        int? discountCodeId,
        int? paymentMethodId,
        int? installmentPlanId,
        String? descriptionAr,
        String? descriptionEn,
        String? notes,
        DateTime? deliveryDate,
      })
    >((ref) {
      return (
        customerId: null,
        serviceId: null,
        basePrice: null,
        engineerId: null,
        discountCodeId: null,
        paymentMethodId: null,
        installmentPlanId: null,
        descriptionAr: null,
        descriptionEn: null,
        notes: null,
        deliveryDate: null,
      );
    });

// Discount filter
final discountFilterProvider = StateProvider<String>((ref) => '');

// Payment status filter
final paymentStatusFilterProvider = StateProvider<String?>((ref) => null);

// Sales status filter
final salesStatusFilterProvider = StateProvider<String?>((ref) => null);

// Date range filter
final dateRangeFilterProvider =
    StateProvider<({DateTime? start, DateTime? end})>((ref) {
      return (start: null, end: null);
    });

// ============================================================================
// ERROR AND LOADING STATE PROVIDERS
// ============================================================================

// Loading state for order creation
final creatingOrderProvider = StateProvider<bool>((ref) => false);

// Loading state for payment recording
final recordingPaymentProvider = StateProvider<bool>((ref) => false);

// Error message provider
final errorMessageProvider = StateProvider<String?>((ref) => null);

// Success message provider
final successMessageProvider = StateProvider<String?>((ref) => null);

// ============================================================================
// COMPUTED PROVIDERS
// ============================================================================

// Total revenue from orders
final totalRevenueProvider = FutureProvider<double>((ref) async {
  final summary = await ref.watch(
    salesSummaryProvider((startDate: null, endDate: null)).future,
  );
  return (summary['total_revenue'] as num?)?.toDouble() ?? 0;
});

// Total unpaid amount
final totalUnpaidProvider = FutureProvider<double>((ref) async {
  final summary = await ref.watch(
    salesSummaryProvider((startDate: null, endDate: null)).future,
  );
  return (summary['pending_payment'] as num?)?.toDouble() ?? 0;
});

// Conversion rate
final conversionRateProvider = FutureProvider<double>((ref) async {
  final summary = await ref.watch(
    salesSummaryProvider((startDate: null, endDate: null)).future,
  );
  return (summary['conversion_rate'] as num?)?.toDouble() ?? 0;
});

// ============================================================================
// END OF PHASE 15 PROVIDERS
// ============================================================================
