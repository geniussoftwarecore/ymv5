// ============================================================================
// PHASE 15: SALES MANAGEMENT SERVICE
// HTTP client for sales API endpoints
// ============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/sales_models_phase15.dart';

class SalesService {
  static const String _baseUrl = 'http://localhost:8001/api/v1';
  static const String _salesEndpoint = '/sales';

  late final Dio _dio;

  SalesService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        contentType: 'application/json',
      ),
    );

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            print('🚀 REQUEST: ${options.method} ${options.path}');
            print('📦 Data: ${options.data}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print(
              '🟢 RESPONSE: ${response.statusCode} ${response.requestOptions.path}',
            );
          }
          return handler.next(response);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            print('🔴 ERROR: ${error.message}');
            print('📋 Response: ${error.response?.data}');
          }
          return handler.next(error);
        },
      ),
    );
  }

  // ============================================================================
  // ERROR HANDLING
  // ============================================================================

  void _handleError(dynamic error) {
    if (error is DioException) {
      final response = error.response;
      if (response != null && response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        final message =
            data['message_ar'] ?? data['message_en'] ?? error.message;
        if (kDebugMode) print('❌ API Error: $message');
      }
    }
  }

  // ============================================================================
  // DISCOUNT ENDPOINTS
  // ============================================================================

  Future<List<DiscountCode>> getAvailableDiscounts() async {
    try {
      final response = await _dio.get('$_salesEndpoint/discounts');
      final data = response.data as List;
      return data
          .map((e) => DiscountCode.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<DiscountCode> getDiscountByCode(String code) async {
    try {
      final response = await _dio.get('$_salesEndpoint/discounts/code/$code');
      return DiscountCode.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> applyDiscount(
    String code,
    double amount,
    int quantity,
  ) async {
    try {
      final response = await _dio.post(
        '$_salesEndpoint/discounts/apply',
        data: {'discount_code': code, 'amount': amount, 'quantity': quantity},
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // PAYMENT METHOD ENDPOINTS
  // ============================================================================

  Future<List<PaymentMethod>> getPaymentMethods() async {
    try {
      final response = await _dio.get('$_salesEndpoint/payment-methods');
      final data = response.data as List;
      return data
          .map((e) => PaymentMethod.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<InstallmentPlan>> getInstallmentPlans() async {
    try {
      final response = await _dio.get('$_salesEndpoint/installment-plans');
      final data = response.data as List;
      return data
          .map((e) => InstallmentPlan.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // SALES ORDER ENDPOINTS
  // ============================================================================

  Future<SalesOrder> createOrder({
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
      final response = await _dio.post(
        '$_salesEndpoint/orders',
        data: {
          'customer_id': customerId,
          'service_id': serviceId,
          'base_price': basePrice,
          'engineer_id': engineerId,
          'discount_code_id': discountCodeId,
          'payment_method_id': paymentMethodId,
          'installment_plan_id': installmentPlanId,
          'description_ar': descriptionAr,
          'description_en': descriptionEn,
          'notes': notes,
          'delivery_date': deliveryDate?.toIso8601String(),
        },
      );
      return SalesOrder.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<SalesOrder> getSalesOrder(int orderId) async {
    try {
      final response = await _dio.get('$_salesEndpoint/orders/$orderId');
      return SalesOrder.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<({List<SalesOrder> orders, int total, bool hasMore})> getSalesOrders({
    int skip = 0,
    int limit = 50,
    String? status,
    int? customerId,
    int? serviceId,
    int? engineerId,
  }) async {
    try {
      final response = await _dio.get(
        '$_salesEndpoint/orders',
        queryParameters: {
          'skip': skip,
          'limit': limit,
          if (status != null) 'sale_status': status,
          if (customerId != null) 'customer_id': customerId,
          if (serviceId != null) 'service_id': serviceId,
          if (engineerId != null) 'engineer_id': engineerId,
        },
      );

      final data = response.data as Map<String, dynamic>;
      final orders = (data['items'] as List)
          .map((e) => SalesOrder.fromJson(e as Map<String, dynamic>))
          .toList();
      final total = data['total'] as int;
      final hasMore = data['has_more'] as bool;

      return (orders: orders, total: total, hasMore: hasMore);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<SalesOrder> updateOrderStatus(int orderId, String status) async {
    try {
      final response = await _dio.put(
        '$_salesEndpoint/orders/$orderId',
        data: {'sale_status': status},
      );
      return SalesOrder.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<void> cancelOrder(int orderId, String? reason) async {
    try {
      await _dio.post(
        '$_salesEndpoint/orders/$orderId/cancel',
        data: {'reason': reason},
      );
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<SalesOrder>> searchSalesOrders(String query) async {
    try {
      final response = await _dio.get(
        '$_salesEndpoint/orders',
        queryParameters: {'search': query},
      );

      final data = response.data as Map<String, dynamic>;
      final orders = (data['items'] as List)
          .map((e) => SalesOrder.fromJson(e as Map<String, dynamic>))
          .toList();

      return orders;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // PAYMENT ENDPOINTS
  // ============================================================================

  Future<PaymentTransaction> recordPayment({
    required int orderId,
    required int paymentMethodId,
    required double amount,
    String? transactionId,
    String? referenceNumber,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        '$_salesEndpoint/orders/$orderId/payments',
        data: {
          'payment_method_id': paymentMethodId,
          'amount': amount,
          'transaction_id': transactionId,
          'reference_number': referenceNumber,
          'notes': notes,
        },
      );
      return PaymentTransaction.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<PaymentTransaction>> getOrderPayments(int orderId) async {
    try {
      final response = await _dio.get(
        '$_salesEndpoint/orders/$orderId/payments',
      );
      final data = response.data as List;
      return data
          .map((e) => PaymentTransaction.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<InstallmentPayment>> getInstallmentSchedule(int orderId) async {
    try {
      final response = await _dio.get(
        '$_salesEndpoint/orders/$orderId/installments',
      );
      final data = response.data as List;
      return data
          .map((e) => InstallmentPayment.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // ANALYTICS ENDPOINTS
  // ============================================================================

  Future<Map<String, dynamic>> getSalesSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final response = await _dio.get(
        '$_salesEndpoint/analytics/summary',
        queryParameters: {
          if (startDate != null) 'start_date': startDate.toIso8601String(),
          if (endDate != null) 'end_date': endDate.toIso8601String(),
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getDailyMetrics({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _dio.get(
        '$_salesEndpoint/analytics/daily-metrics',
        queryParameters: {
          'start_date': startDate.toIso8601String(),
          'end_date': endDate.toIso8601String(),
        },
      );
      return (response.data as List)
          .map((e) => e as Map<String, dynamic>)
          .toList();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getEngineerStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final response = await _dio.get(
        '$_salesEndpoint/analytics/by-engineer',
        queryParameters: {
          if (startDate != null) 'start_date': startDate.toIso8601String(),
          if (endDate != null) 'end_date': endDate.toIso8601String(),
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getServiceStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final response = await _dio.get(
        '$_salesEndpoint/analytics/by-service',
        queryParameters: {
          if (startDate != null) 'start_date': startDate.toIso8601String(),
          if (endDate != null) 'end_date': endDate.toIso8601String(),
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // PIPELINE ENDPOINTS
  // ============================================================================

  Future<SalesPipeline> createPipeline({
    required int customerId,
    required int serviceId,
    double? estimatedValue,
    double? probabilityPercentage,
    DateTime? nextFollowupDate,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        '$_salesEndpoint/pipeline',
        data: {
          'customer_id': customerId,
          'service_id': serviceId,
          'estimated_value': estimatedValue,
          'probability_percentage': probabilityPercentage,
          'next_followup_date': nextFollowupDate?.toIso8601String(),
          'notes': notes,
        },
      );
      return SalesPipeline.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<SalesPipeline> updatePipelineStage(
    int pipelineId,
    String stage,
  ) async {
    try {
      final response = await _dio.put(
        '$_salesEndpoint/pipeline/$pipelineId',
        data: {'pipeline_stage': stage},
      );
      return SalesPipeline.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  // ============================================================================
  // HEALTH CHECK
  // ============================================================================

  Future<bool> healthCheck() async {
    try {
      final response = await _dio.get('$_salesEndpoint/health');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}

// ============================================================================
// END OF PHASE 15 SERVICE
// ============================================================================
