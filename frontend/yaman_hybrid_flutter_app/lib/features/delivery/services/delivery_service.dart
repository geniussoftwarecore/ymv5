// خدمة التسليم - Delivery Service
// API Client for Delivery Operations
// 2025-01-14

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/delivery_models.dart';

final dioProvider = Provider(
  (ref) => Dio(
    BaseOptions(
      baseUrl: 'http://localhost:8008/api/v1',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      contentType: 'application/json',
    ),
  ),
);

/// خدمة التسليم - Delivery Service
class DeliveryService {
  final Dio dio;

  DeliveryService({required this.dio});

  /// الحصول على أوامر التسليم الجاهزة
  Future<List<DeliveryWorkOrder>> getReadyDeliveryOrders({
    int page = 1,
    int pageSize = 20,
    String? status,
  }) async {
    try {
      final response = await dio.get(
        '/work-orders/delivery-ready',
        queryParameters: {
          'page': page,
          'page_size': pageSize,
          if (status != null) 'status': status,
        },
      );

      final data = response.data['data'] as List;
      return data
          .map(
            (item) => DeliveryWorkOrder.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على تفاصيل أمر التسليم
  Future<DeliveryWorkOrder> getDeliveryDetails(int workOrderId) async {
    try {
      final response = await dio.get('/work-orders/$workOrderId/details');
      return DeliveryWorkOrder.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  /// إرسال إشعارات التسليم
  Future<NotificationResponse> notifyDelivery(
    int workOrderId,
    NotificationRequest request,
  ) async {
    try {
      final response = await dio.post(
        '/work-orders/$workOrderId/notify-delivery',
        data: request.toJson(),
      );
      return NotificationResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// حفظ التوقيع الإلكتروني
  Future<SignatureResponse> uploadSignature(SignatureRequest request) async {
    try {
      final response = await dio.post(
        '/work-orders/${request.workOrderId}/signature',
        data: request.toJson(),
      );
      return SignatureResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// إغلاق أمر التسليم
  Future<CloseDeliveryResponse> closeDelivery(
    int workOrderId, {
    String? deliveryNotes,
    String? customerFeedback,
  }) async {
    try {
      final response = await dio.put(
        '/work-orders/$workOrderId/close',
        data: {
          'work_order_id': workOrderId,
          'delivery_notes': deliveryNotes,
          'customer_feedback': customerFeedback,
        },
      );
      return CloseDeliveryResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على حالة التسليم
  Future<DeliveryStatus> getDeliveryStatus(int workOrderId) async {
    try {
      final response = await dio.get(
        '/work-orders/$workOrderId/delivery-status',
      );
      return DeliveryStatus.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على سجل الإشعارات
  Future<List<NotificationLogEntry>> getNotificationsLog(
    int workOrderId,
  ) async {
    try {
      final response = await dio.get('/notifications/$workOrderId/log');
      final data = response.data['notifications'] as List;
      return data.map((item) => NotificationLogEntry.fromJson(item)).toList();
    } catch (e) {
      rethrow;
    }
  }
}

/// مزود خدمة التسليم
final deliveryServiceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  return DeliveryService(dio: dio);
});
