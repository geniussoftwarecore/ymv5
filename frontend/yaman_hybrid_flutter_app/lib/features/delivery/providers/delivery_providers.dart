// Providers لإدارة حالة التسليم
// Delivery Providers - State Management
// 2025-01-14

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/delivery_models.dart';
import '../services/delivery_service.dart';

// ================================
// Service Provider
// ================================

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

final deliveryServiceProvider = Provider((ref) {
  return DeliveryService(dio: ref.watch(dioProvider));
});

// ================================
// Providers للقائمة الرئيسية
// ================================

/// مزود قائمة أوامر التسليم الجاهزة
final deliveryOrdersProvider =
    FutureProvider.family<List<DeliveryWorkOrder>, ({int page, int pageSize})>((
      ref,
      params,
    ) async {
      final service = ref.watch(deliveryServiceProvider);
      return await service.getReadyDeliveryOrders(
        page: params.page,
        pageSize: params.pageSize,
      );
    });

/// مزود تحديث قائمة التسليم بشكل دوري
final deliveryOrdersRefreshProvider = StreamProvider<List<DeliveryWorkOrder>>((
  ref,
) async* {
  final service = ref.watch(deliveryServiceProvider);

  while (true) {
    try {
      final orders = await service.getReadyDeliveryOrders();
      yield orders;
    } catch (e) {
      // ignore errors for stream
    }

    // تحديث كل 30 ثانية
    await Future.delayed(const Duration(seconds: 30));
  }
});

// ================================
// Providers للتفاصيل
// ================================

/// مزود تفاصيل أمر التسليم
final deliveryDetailsProvider = FutureProvider.family<DeliveryWorkOrder, int>((
  ref,
  workOrderId,
) async {
  final service = ref.watch(deliveryServiceProvider);
  return await service.getDeliveryDetails(workOrderId);
});

/// مزود حالة التسليم
final deliveryStatusProvider = FutureProvider.family<DeliveryStatus, int>((
  ref,
  workOrderId,
) async {
  final service = ref.watch(deliveryServiceProvider);
  return await service.getDeliveryStatus(workOrderId);
});

// ================================
// Providers للإشعارات
// ================================

/// مزود سجل الإشعارات
final notificationsLogProvider =
    FutureProvider.family<List<NotificationLogEntry>, int>((
      ref,
      workOrderId,
    ) async {
      final service = ref.watch(deliveryServiceProvider);
      return await service.getNotificationsLog(workOrderId);
    });

// ================================
// StateNotifiers لعمليات التسليم
// ================================

/// حالة عملية الإرسال
class SendNotificationState {
  final bool isLoading;
  final bool success;
  final String? error;
  final String? message;

  SendNotificationState({
    this.isLoading = false,
    this.success = false,
    this.error,
    this.message,
  });

  SendNotificationState copyWith({
    bool? isLoading,
    bool? success,
    String? error,
    String? message,
  }) {
    return SendNotificationState(
      isLoading: isLoading ?? this.isLoading,
      success: success ?? this.success,
      error: error ?? this.error,
      message: message ?? this.message,
    );
  }
}

/// StateNotifier لإرسال الإشعارات
class SendNotificationNotifier extends StateNotifier<SendNotificationState> {
  final Ref ref;

  SendNotificationNotifier(this.ref) : super(SendNotificationState());

  Future<void> sendNotification(
    int workOrderId,
    NotificationRequest request,
  ) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final service = ref.read(deliveryServiceProvider);
      final response = await service.notifyDelivery(workOrderId, request);

      if (response.success) {
        state = state.copyWith(
          isLoading: false,
          success: true,
          message: response.message,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'فشل في إرسال الإشعارات',
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = SendNotificationState();
  }
}

/// مزود StateNotifier للإشعارات
final sendNotificationProvider =
    StateNotifierProvider<SendNotificationNotifier, SendNotificationState>(
      (ref) => SendNotificationNotifier(ref),
    );

// ================================
// حالة عملية حفظ التوقيع
// ================================

class UploadSignatureState {
  final bool isLoading;
  final bool success;
  final String? error;
  final String? signatureUrl;

  UploadSignatureState({
    this.isLoading = false,
    this.success = false,
    this.error,
    this.signatureUrl,
  });

  UploadSignatureState copyWith({
    bool? isLoading,
    bool? success,
    String? error,
    String? signatureUrl,
  }) {
    return UploadSignatureState(
      isLoading: isLoading ?? this.isLoading,
      success: success ?? this.success,
      error: error ?? this.error,
      signatureUrl: signatureUrl ?? this.signatureUrl,
    );
  }
}

/// StateNotifier لحفظ التوقيع
class UploadSignatureNotifier extends StateNotifier<UploadSignatureState> {
  final Ref ref;

  UploadSignatureNotifier(this.ref) : super(UploadSignatureState());

  Future<void> uploadSignature(SignatureRequest request) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final service = ref.read(deliveryServiceProvider);
      final response = await service.uploadSignature(request);

      if (response.success) {
        state = state.copyWith(
          isLoading: false,
          success: true,
          signatureUrl: response.signatureUrl,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = UploadSignatureState();
  }
}

/// مزود StateNotifier للتوقيع
final uploadSignatureProvider =
    StateNotifierProvider<UploadSignatureNotifier, UploadSignatureState>(
      (ref) => UploadSignatureNotifier(ref),
    );

// ================================
// حالة عملية إغلاق التسليم
// ================================

class CloseDeliveryState {
  final bool isLoading;
  final bool success;
  final String? error;
  final String? message;

  CloseDeliveryState({
    this.isLoading = false,
    this.success = false,
    this.error,
    this.message,
  });

  CloseDeliveryState copyWith({
    bool? isLoading,
    bool? success,
    String? error,
    String? message,
  }) {
    return CloseDeliveryState(
      isLoading: isLoading ?? this.isLoading,
      success: success ?? this.success,
      error: error ?? this.error,
      message: message ?? this.message,
    );
  }
}

/// StateNotifier لإغلاق التسليم
class CloseDeliveryNotifier extends StateNotifier<CloseDeliveryState> {
  final Ref ref;

  CloseDeliveryNotifier(this.ref) : super(CloseDeliveryState());

  Future<void> closeDelivery(
    int workOrderId, {
    String? deliveryNotes,
    String? customerFeedback,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final service = ref.read(deliveryServiceProvider);
      final response = await service.closeDelivery(
        workOrderId,
        deliveryNotes: deliveryNotes,
        customerFeedback: customerFeedback,
      );

      if (response.success) {
        state = state.copyWith(
          isLoading: false,
          success: true,
          message: response.message,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = CloseDeliveryState();
  }
}

/// مزود StateNotifier لإغلاق التسليم
final closeDeliveryProvider =
    StateNotifierProvider<CloseDeliveryNotifier, CloseDeliveryState>(
      (ref) => CloseDeliveryNotifier(ref),
    );
