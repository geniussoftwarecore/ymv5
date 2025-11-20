// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DeliveryWorkOrderImpl _$$DeliveryWorkOrderImplFromJson(
        Map<String, dynamic> json) =>
    _$DeliveryWorkOrderImpl(
      id: (json['id'] as num).toInt(),
      workOrderId: (json['workOrderId'] as num).toInt(),
      orderNumber: json['orderNumber'] as String,
      customerId: (json['customerId'] as num).toInt(),
      customerName: json['customerName'] as String,
      customerEmail: json['customerEmail'] as String,
      customerPhone: json['customerPhone'] as String,
      vehicleMake: json['vehicleMake'] as String,
      vehicleModel: json['vehicleModel'] as String,
      vehicleLicensePlate: json['vehicleLicensePlate'] as String,
      status: json['status'] as String,
      deliveryStatus: json['deliveryStatus'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      currency: json['currency'] as String,
      services: (json['services'] as List<dynamic>?)
              ?.map((e) => Service.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      notes: json['notes'] as String? ?? '',
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
      deliveredAt: json['deliveredAt'] == null
          ? null
          : DateTime.parse(json['deliveredAt'] as String),
    );

Map<String, dynamic> _$$DeliveryWorkOrderImplToJson(
        _$DeliveryWorkOrderImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'workOrderId': instance.workOrderId,
      'orderNumber': instance.orderNumber,
      'customerId': instance.customerId,
      'customerName': instance.customerName,
      'customerEmail': instance.customerEmail,
      'customerPhone': instance.customerPhone,
      'vehicleMake': instance.vehicleMake,
      'vehicleModel': instance.vehicleModel,
      'vehicleLicensePlate': instance.vehicleLicensePlate,
      'status': instance.status,
      'deliveryStatus': instance.deliveryStatus,
      'totalAmount': instance.totalAmount,
      'currency': instance.currency,
      'services': instance.services,
      'notes': instance.notes,
      'completedAt': instance.completedAt?.toIso8601String(),
      'deliveredAt': instance.deliveredAt?.toIso8601String(),
    };

_$ServiceImpl _$$ServiceImplFromJson(Map<String, dynamic> json) =>
    _$ServiceImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      nameAr: json['nameAr'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      status: json['status'] as String,
      engineerId: (json['engineerId'] as num?)?.toInt(),
      engineerName: json['engineerName'] as String?,
    );

Map<String, dynamic> _$$ServiceImplToJson(_$ServiceImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'nameAr': instance.nameAr,
      'category': instance.category,
      'price': instance.price,
      'status': instance.status,
      'engineerId': instance.engineerId,
      'engineerName': instance.engineerName,
    };

_$NotificationRequestImpl _$$NotificationRequestImplFromJson(
        Map<String, dynamic> json) =>
    _$NotificationRequestImpl(
      workOrderId: (json['workOrderId'] as num).toInt(),
      customerEmail: json['customerEmail'] as String,
      customerPhone: json['customerPhone'] as String,
      customerName: json['customerName'] as String,
      orderNumber: json['orderNumber'] as String,
      vehicleMake: json['vehicleMake'] as String,
      vehicleModel: json['vehicleModel'] as String,
      vehicleLicensePlate: json['vehicleLicensePlate'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      channels: (json['channels'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const ['email', 'sms', 'whatsapp'],
      language: json['language'] as String? ?? 'ar',
      servicesList: (json['servicesList'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$$NotificationRequestImplToJson(
        _$NotificationRequestImpl instance) =>
    <String, dynamic>{
      'workOrderId': instance.workOrderId,
      'customerEmail': instance.customerEmail,
      'customerPhone': instance.customerPhone,
      'customerName': instance.customerName,
      'orderNumber': instance.orderNumber,
      'vehicleMake': instance.vehicleMake,
      'vehicleModel': instance.vehicleModel,
      'vehicleLicensePlate': instance.vehicleLicensePlate,
      'totalAmount': instance.totalAmount,
      'channels': instance.channels,
      'language': instance.language,
      'servicesList': instance.servicesList,
    };

_$SignatureRequestImpl _$$SignatureRequestImplFromJson(
        Map<String, dynamic> json) =>
    _$SignatureRequestImpl(
      workOrderId: (json['workOrderId'] as num).toInt(),
      customerId: (json['customerId'] as num).toInt(),
      signatureData: json['signatureData'] as String,
      deviceType: json['deviceType'] as String?,
      ipAddress: json['ipAddress'] as String?,
    );

Map<String, dynamic> _$$SignatureRequestImplToJson(
        _$SignatureRequestImpl instance) =>
    <String, dynamic>{
      'workOrderId': instance.workOrderId,
      'customerId': instance.customerId,
      'signatureData': instance.signatureData,
      'deviceType': instance.deviceType,
      'ipAddress': instance.ipAddress,
    };

_$SignatureResponseImpl _$$SignatureResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$SignatureResponseImpl(
      success: json['success'] as bool,
      message: json['message'] as String,
      workOrderId: (json['workOrderId'] as num).toInt(),
      signatureUrl: json['signatureUrl'] as String,
      signatureId: (json['signatureId'] as num).toInt(),
    );

Map<String, dynamic> _$$SignatureResponseImplToJson(
        _$SignatureResponseImpl instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'workOrderId': instance.workOrderId,
      'signatureUrl': instance.signatureUrl,
      'signatureId': instance.signatureId,
    };

_$CloseDeliveryResponseImpl _$$CloseDeliveryResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$CloseDeliveryResponseImpl(
      success: json['success'] as bool,
      message: json['message'] as String,
      workOrderId: (json['workOrderId'] as num).toInt(),
      status: json['status'] as String,
      deliveryConfirmedAt: json['deliveryConfirmedAt'] as String?,
    );

Map<String, dynamic> _$$CloseDeliveryResponseImplToJson(
        _$CloseDeliveryResponseImpl instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'workOrderId': instance.workOrderId,
      'status': instance.status,
      'deliveryConfirmedAt': instance.deliveryConfirmedAt,
    };

_$DeliveryStatusImpl _$$DeliveryStatusImplFromJson(Map<String, dynamic> json) =>
    _$DeliveryStatusImpl(
      workOrderId: (json['workOrderId'] as num).toInt(),
      notificationSent: json['notificationSent'] as bool,
      signatureVerified: json['signatureVerified'] as bool,
      signatureUrl: json['signatureUrl'] as String?,
      deliveryStatus: json['deliveryStatus'] as String,
      deliveryConfirmedAt: json['deliveryConfirmedAt'] as String?,
      notifications: (json['notifications'] as List<dynamic>?)
              ?.map((e) =>
                  NotificationLogEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$DeliveryStatusImplToJson(
        _$DeliveryStatusImpl instance) =>
    <String, dynamic>{
      'workOrderId': instance.workOrderId,
      'notificationSent': instance.notificationSent,
      'signatureVerified': instance.signatureVerified,
      'signatureUrl': instance.signatureUrl,
      'deliveryStatus': instance.deliveryStatus,
      'deliveryConfirmedAt': instance.deliveryConfirmedAt,
      'notifications': instance.notifications,
    };

_$NotificationLogEntryImpl _$$NotificationLogEntryImplFromJson(
        Map<String, dynamic> json) =>
    _$NotificationLogEntryImpl(
      channel: json['channel'] as String,
      status: json['status'] as String,
      sentAt: json['sentAt'] as String?,
      errorMessage: json['errorMessage'] as String?,
    );

Map<String, dynamic> _$$NotificationLogEntryImplToJson(
        _$NotificationLogEntryImpl instance) =>
    <String, dynamic>{
      'channel': instance.channel,
      'status': instance.status,
      'sentAt': instance.sentAt,
      'errorMessage': instance.errorMessage,
    };

_$NotificationResponseImpl _$$NotificationResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$NotificationResponseImpl(
      success: json['success'] as bool,
      message: json['message'] as String,
      workOrderId: (json['workOrderId'] as num).toInt(),
      channels: (json['channels'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$NotificationResponseImplToJson(
        _$NotificationResponseImpl instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'workOrderId': instance.workOrderId,
      'channels': instance.channels,
    };
