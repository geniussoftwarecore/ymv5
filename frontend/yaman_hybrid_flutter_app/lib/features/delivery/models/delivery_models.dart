// نماذج خدمة التسليم
// Delivery Service Models
// 2025-01-14

import 'package:freezed_annotation/freezed_annotation.dart';

part 'delivery_models.freezed.dart';
part 'delivery_models.g.dart';

/// نموذج أمر العمل الجاهز للتسليم
@freezed
class DeliveryWorkOrder with _$DeliveryWorkOrder {
  const factory DeliveryWorkOrder({
    required int id,
    required int workOrderId,
    required String orderNumber,
    required int customerId,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String vehicleMake,
    required String vehicleModel,
    required String vehicleLicensePlate,
    required String status,
    required String deliveryStatus,
    required double totalAmount,
    required String currency,
    @Default([]) List<Service> services,
    @Default('') String notes,
    DateTime? completedAt,
    DateTime? deliveredAt,
  }) = _DeliveryWorkOrder;

  factory DeliveryWorkOrder.fromJson(Map<String, dynamic> json) =>
      _$DeliveryWorkOrderFromJson(json);
}

/// نموذج الخدمة
@freezed
class Service with _$Service {
  const factory Service({
    required int id,
    required String name,
    required String nameAr,
    required String category,
    required double price,
    required String status,
    int? engineerId,
    String? engineerName,
  }) = _Service;

  factory Service.fromJson(Map<String, dynamic> json) =>
      _$ServiceFromJson(json);
}

/// طلب إرسال إشعار
@freezed
class NotificationRequest with _$NotificationRequest {
  const factory NotificationRequest({
    required int workOrderId,
    required String customerEmail,
    required String customerPhone,
    required String customerName,
    required String orderNumber,
    required String vehicleMake,
    required String vehicleModel,
    required String vehicleLicensePlate,
    required double totalAmount,
    @Default(['email', 'sms', 'whatsapp']) List<String> channels,
    @Default('ar') String language,
    List<String>? servicesList,
  }) = _NotificationRequest;

  factory NotificationRequest.fromJson(Map<String, dynamic> json) =>
      _$NotificationRequestFromJson(json);
}

/// طلب حفظ التوقيع
@freezed
class SignatureRequest with _$SignatureRequest {
  const factory SignatureRequest({
    required int workOrderId,
    required int customerId,
    required String signatureData,
    String? deviceType,
    String? ipAddress,
  }) = _SignatureRequest;

  factory SignatureRequest.fromJson(Map<String, dynamic> json) =>
      _$SignatureRequestFromJson(json);
}

/// استجابة حفظ التوقيع
@freezed
class SignatureResponse with _$SignatureResponse {
  const factory SignatureResponse({
    required bool success,
    required String message,
    required int workOrderId,
    required String signatureUrl,
    required int signatureId,
  }) = _SignatureResponse;

  factory SignatureResponse.fromJson(Map<String, dynamic> json) =>
      _$SignatureResponseFromJson(json);
}

/// استجابة إغلاق الطلب
@freezed
class CloseDeliveryResponse with _$CloseDeliveryResponse {
  const factory CloseDeliveryResponse({
    required bool success,
    required String message,
    required int workOrderId,
    required String status,
    String? deliveryConfirmedAt,
  }) = _CloseDeliveryResponse;

  factory CloseDeliveryResponse.fromJson(Map<String, dynamic> json) =>
      _$CloseDeliveryResponseFromJson(json);
}

/// حالة التسليم
@freezed
class DeliveryStatus with _$DeliveryStatus {
  const factory DeliveryStatus({
    required int workOrderId,
    required bool notificationSent,
    required bool signatureVerified,
    String? signatureUrl,
    required String deliveryStatus,
    String? deliveryConfirmedAt,
    @Default([]) List<NotificationLogEntry> notifications,
  }) = _DeliveryStatus;

  factory DeliveryStatus.fromJson(Map<String, dynamic> json) =>
      _$DeliveryStatusFromJson(json);
}

/// سجل الإشعار
@freezed
class NotificationLogEntry with _$NotificationLogEntry {
  const factory NotificationLogEntry({
    required String channel,
    required String status,
    String? sentAt,
    String? errorMessage,
  }) = _NotificationLogEntry;

  factory NotificationLogEntry.fromJson(Map<String, dynamic> json) =>
      _$NotificationLogEntryFromJson(json);
}

/// استجابة الإشعارات
@freezed
class NotificationResponse with _$NotificationResponse {
  const factory NotificationResponse({
    required bool success,
    required String message,
    required int workOrderId,
    @Default([]) List<String> channels,
  }) = _NotificationResponse;

  factory NotificationResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationResponseFromJson(json);
}
