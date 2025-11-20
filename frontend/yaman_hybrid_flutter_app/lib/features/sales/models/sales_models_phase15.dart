// ============================================================================
// PHASE 15: SALES MANAGEMENT MODELS
// Equatable models for Flutter
// ============================================================================

import 'package:equatable/equatable.dart';

// ============================================================================
// ENUMS
// ============================================================================

enum DiscountType { percentage, fixedAmount, tiered }

enum SaleStatus { pending, confirmed, inProgress, delivered, canceled, onHold }

enum PaymentStatus { unpaid, partial, paid }

enum TransactionStatus { pending, processing, completed, failed, refunded }

enum SalePriority { low, normal, high, urgent }

enum PipelineStage {
  lead,
  qualified,
  negotiation,
  proposal,
  closedWon,
  closedLost,
}

extension DiscountTypeExtension on DiscountType {
  String toStringValue() {
    switch (this) {
      case DiscountType.percentage:
        return 'percentage';
      case DiscountType.fixedAmount:
        return 'fixed_amount';
      case DiscountType.tiered:
        return 'tiered';
    }
  }

  String toDisplayName() {
    switch (this) {
      case DiscountType.percentage:
        return 'نسبة مئوية';
      case DiscountType.fixedAmount:
        return 'مبلغ ثابت';
      case DiscountType.tiered:
        return 'تدريجي';
    }
  }
}

extension SaleStatusExtension on SaleStatus {
  String toStringValue() {
    switch (this) {
      case SaleStatus.pending:
        return 'pending';
      case SaleStatus.confirmed:
        return 'confirmed';
      case SaleStatus.inProgress:
        return 'in_progress';
      case SaleStatus.delivered:
        return 'delivered';
      case SaleStatus.canceled:
        return 'canceled';
      case SaleStatus.onHold:
        return 'on_hold';
    }
  }

  String toDisplayName() {
    switch (this) {
      case SaleStatus.pending:
        return '⏳ قيد الانتظار';
      case SaleStatus.confirmed:
        return '✅ مؤكد';
      case SaleStatus.inProgress:
        return '🔄 قيد التنفيذ';
      case SaleStatus.delivered:
        return '📦 تم التسليم';
      case SaleStatus.canceled:
        return '❌ ملغى';
      case SaleStatus.onHold:
        return '⏸️ موقوف';
    }
  }

  String toArabicName() {
    switch (this) {
      case SaleStatus.pending:
        return 'قيد الانتظار';
      case SaleStatus.confirmed:
        return 'مؤكد';
      case SaleStatus.inProgress:
        return 'قيد التنفيذ';
      case SaleStatus.delivered:
        return 'تم التسليم';
      case SaleStatus.canceled:
        return 'ملغى';
      case SaleStatus.onHold:
        return 'موقوف';
    }
  }
}

extension PaymentStatusExtension on PaymentStatus {
  String toArabicName() {
    switch (this) {
      case PaymentStatus.unpaid:
        return 'لم يتم الدفع';
      case PaymentStatus.partial:
        return 'دفع جزئي';
      case PaymentStatus.paid:
        return 'تم الدفع';
    }
  }
}

extension SalePriorityExtension on SalePriority {
  String toDisplayName() {
    switch (this) {
      case SalePriority.low:
        return '🟢 منخفضة';
      case SalePriority.normal:
        return '🟡 عادية';
      case SalePriority.high:
        return '🟠 عالية';
      case SalePriority.urgent:
        return '🔴 طارئة';
    }
  }
}

// ============================================================================
// DISCOUNT MODELS
// ============================================================================

class DiscountCode extends Equatable {
  final int id;
  final String code;
  final DiscountType discountType;
  final double discountValue;
  final String? descriptionAr;
  final String? descriptionEn;
  final bool isActive;
  final int currentUses;
  final int? maxUses;
  final double? minPurchaseAmount;
  final double? maxDiscountAmount;
  final DateTime startDate;
  final DateTime expiryDate;

  const DiscountCode({
    required this.id,
    required this.code,
    required this.discountType,
    required this.discountValue,
    this.descriptionAr,
    this.descriptionEn,
    this.isActive = true,
    this.currentUses = 0,
    this.maxUses,
    this.minPurchaseAmount,
    this.maxDiscountAmount,
    required this.startDate,
    required this.expiryDate,
  });

  factory DiscountCode.fromJson(Map<String, dynamic> json) {
    return DiscountCode(
      id: json['id'] as int,
      code: json['code'] as String,
      discountType: DiscountType.values.firstWhere(
        (e) => e.toStringValue() == json['discount_type'],
        orElse: () => DiscountType.percentage,
      ),
      discountValue: (json['discount_value'] as num).toDouble(),
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      currentUses: json['current_uses'] as int? ?? 0,
      maxUses: json['max_uses'] as int?,
      minPurchaseAmount: (json['min_purchase_amount'] as num?)?.toDouble(),
      maxDiscountAmount: (json['max_discount_amount'] as num?)?.toDouble(),
      startDate: DateTime.parse(json['start_date'] as String),
      expiryDate: DateTime.parse(json['expiry_date'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'discount_type': discountType.toStringValue(),
    'discount_value': discountValue,
    'description_ar': descriptionAr,
    'description_en': descriptionEn,
    'is_active': isActive,
    'current_uses': currentUses,
    'max_uses': maxUses,
    'min_purchase_amount': minPurchaseAmount,
    'max_discount_amount': maxDiscountAmount,
    'start_date': startDate.toIso8601String(),
    'expiry_date': expiryDate.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    id,
    code,
    discountType,
    discountValue,
    descriptionAr,
    descriptionEn,
    isActive,
    currentUses,
    maxUses,
    minPurchaseAmount,
    maxDiscountAmount,
    startDate,
    expiryDate,
  ];
}

// ============================================================================
// PAYMENT METHOD MODELS
// ============================================================================

class PaymentMethod extends Equatable {
  final int id;
  final String methodNameAr;
  final String methodNameEn;
  final String methodCode;
  final String? description;
  final bool isActive;
  final bool requiresGateway;
  final double transactionFeePercentage;
  final int? processingTimeHours;

  const PaymentMethod({
    required this.id,
    required this.methodNameAr,
    required this.methodNameEn,
    required this.methodCode,
    this.description,
    this.isActive = true,
    this.requiresGateway = false,
    this.transactionFeePercentage = 0,
    this.processingTimeHours,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'] as int,
      methodNameAr: json['method_name_ar'] as String,
      methodNameEn: json['method_name_en'] as String,
      methodCode: json['method_code'] as String,
      description: json['description'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      requiresGateway: json['requires_gateway'] as bool? ?? false,
      transactionFeePercentage:
          (json['transaction_fee_percentage'] as num?)?.toDouble() ?? 0,
      processingTimeHours: json['processing_time_hours'] as int?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    methodNameAr,
    methodNameEn,
    methodCode,
    description,
    isActive,
    requiresGateway,
    transactionFeePercentage,
    processingTimeHours,
  ];
}

class InstallmentPlan extends Equatable {
  final int id;
  final String planNameAr;
  final String planNameEn;
  final int numberOfInstallments;
  final double interestRate;
  final double? minimumAmount;
  final double? maximumAmount;
  final double earlyPaymentDiscount;
  final bool isActive;

  const InstallmentPlan({
    required this.id,
    required this.planNameAr,
    required this.planNameEn,
    required this.numberOfInstallments,
    this.interestRate = 0,
    this.minimumAmount,
    this.maximumAmount,
    this.earlyPaymentDiscount = 0,
    this.isActive = true,
  });

  factory InstallmentPlan.fromJson(Map<String, dynamic> json) {
    return InstallmentPlan(
      id: json['id'] as int,
      planNameAr: json['plan_name_ar'] as String,
      planNameEn: json['plan_name_en'] as String,
      numberOfInstallments: json['number_of_installments'] as int,
      interestRate: (json['interest_rate'] as num?)?.toDouble() ?? 0,
      minimumAmount: (json['minimum_amount'] as num?)?.toDouble(),
      maximumAmount: (json['maximum_amount'] as num?)?.toDouble(),
      earlyPaymentDiscount:
          (json['early_payment_discount'] as num?)?.toDouble() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
    id,
    planNameAr,
    planNameEn,
    numberOfInstallments,
    interestRate,
    minimumAmount,
    maximumAmount,
    earlyPaymentDiscount,
    isActive,
  ];
}

// ============================================================================
// SALES ORDER MODELS
// ============================================================================

class SalesOrderItem extends Equatable {
  final int id;
  final int serviceId;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? description;

  const SalesOrderItem({
    required this.id,
    required this.serviceId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.description,
  });

  factory SalesOrderItem.fromJson(Map<String, dynamic> json) {
    return SalesOrderItem(
      id: json['id'] as int,
      serviceId: json['service_id'] as int,
      quantity: json['quantity'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
      description: json['description'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    serviceId,
    quantity,
    unitPrice,
    totalPrice,
    description,
  ];
}

class SalesOrder extends Equatable {
  final int id;
  final String orderNumber;
  final int customerId;
  final int serviceId;
  final int? engineerId;
  final double basePrice;
  final double discountAmount;
  final double discountPercentage;
  final double taxAmount;
  final double finalAmount;
  final SaleStatus saleStatus;
  final SalePriority salePriority;
  final PaymentStatus paymentStatus;
  final double totalPaid;
  final String? descriptionAr;
  final String? descriptionEn;
  final DateTime? deliveryDate;
  final DateTime? completedDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<SalesOrderItem> items;

  const SalesOrder({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.serviceId,
    this.engineerId,
    required this.basePrice,
    this.discountAmount = 0,
    this.discountPercentage = 0,
    this.taxAmount = 0,
    required this.finalAmount,
    required this.saleStatus,
    this.salePriority = SalePriority.normal,
    required this.paymentStatus,
    this.totalPaid = 0,
    this.descriptionAr,
    this.descriptionEn,
    this.deliveryDate,
    this.completedDate,
    required this.createdAt,
    required this.updatedAt,
    this.items = const [],
  });

  factory SalesOrder.fromJson(Map<String, dynamic> json) {
    return SalesOrder(
      id: json['id'] as int,
      orderNumber: json['order_number'] as String,
      customerId: json['customer_id'] as int,
      serviceId: json['service_id'] as int,
      engineerId: json['engineer_id'] as int?,
      basePrice: (json['base_price'] as num).toDouble(),
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      discountPercentage:
          (json['discount_percentage'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      finalAmount: (json['final_amount'] as num).toDouble(),
      saleStatus: SaleStatus.values.firstWhere(
        (e) => e.toStringValue() == json['sale_status'],
        orElse: () => SaleStatus.pending,
      ),
      salePriority: SalePriority.values.firstWhere(
        (e) => e.name == json['sale_priority'],
        orElse: () => SalePriority.normal,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.name == json['payment_status'],
        orElse: () => PaymentStatus.unpaid,
      ),
      totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0,
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      deliveryDate: json['delivery_date'] != null
          ? DateTime.parse(json['delivery_date'] as String)
          : null,
      completedDate: json['completed_date'] != null
          ? DateTime.parse(json['completed_date'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      items:
          (json['items'] as List?)
              ?.map((i) => SalesOrderItem.fromJson(i as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'order_number': orderNumber,
    'customer_id': customerId,
    'service_id': serviceId,
    'engineer_id': engineerId,
    'base_price': basePrice,
    'discount_amount': discountAmount,
    'discount_percentage': discountPercentage,
    'tax_amount': taxAmount,
    'final_amount': finalAmount,
    'sale_status': saleStatus.toStringValue(),
    'sale_priority': salePriority.name,
    'payment_status': paymentStatus.name,
    'total_paid': totalPaid,
    'description_ar': descriptionAr,
    'description_en': descriptionEn,
    'delivery_date': deliveryDate?.toIso8601String(),
    'completed_date': completedDate?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'items': items.map((i) => i).toList(),
  };

  double get remainingAmount => finalAmount - totalPaid;

  bool get isPaid => paymentStatus == PaymentStatus.paid;

  bool get isPartiallyPaid => paymentStatus == PaymentStatus.partial;

  @override
  List<Object?> get props => [
    id,
    orderNumber,
    customerId,
    serviceId,
    engineerId,
    basePrice,
    discountAmount,
    discountPercentage,
    taxAmount,
    finalAmount,
    saleStatus,
    salePriority,
    paymentStatus,
    totalPaid,
    descriptionAr,
    descriptionEn,
    deliveryDate,
    completedDate,
    createdAt,
    updatedAt,
    items,
  ];
}

// ============================================================================
// PAYMENT TRANSACTION MODELS
// ============================================================================

class PaymentTransaction extends Equatable {
  final int id;
  final int salesOrderId;
  final String? transactionId;
  final PaymentMethod? paymentMethod;
  final double amount;
  final double transactionFee;
  final TransactionStatus transactionStatus;
  final DateTime? paymentDate;
  final String? referenceNumber;
  final DateTime createdAt;

  const PaymentTransaction({
    required this.id,
    required this.salesOrderId,
    this.transactionId,
    this.paymentMethod,
    required this.amount,
    this.transactionFee = 0,
    required this.transactionStatus,
    this.paymentDate,
    this.referenceNumber,
    required this.createdAt,
  });

  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      id: json['id'] as int,
      salesOrderId: json['sales_order_id'] as int,
      transactionId: json['transaction_id'] as String?,
      paymentMethod: json['payment_method'] != null
          ? PaymentMethod.fromJson(
              json['payment_method'] as Map<String, dynamic>,
            )
          : null,
      amount: (json['amount'] as num).toDouble(),
      transactionFee: (json['transaction_fee'] as num?)?.toDouble() ?? 0,
      transactionStatus: TransactionStatus.values.firstWhere(
        (e) => e.name == json['transaction_status'],
        orElse: () => TransactionStatus.pending,
      ),
      paymentDate: json['payment_date'] != null
          ? DateTime.parse(json['payment_date'] as String)
          : null,
      referenceNumber: json['reference_number'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => [
    id,
    salesOrderId,
    transactionId,
    paymentMethod,
    amount,
    transactionFee,
    transactionStatus,
    paymentDate,
    referenceNumber,
    createdAt,
  ];
}

// ============================================================================
// INSTALLMENT PAYMENT MODELS
// ============================================================================

class InstallmentPayment extends Equatable {
  final int id;
  final int installmentNumber;
  final DateTime dueDate;
  final double amount;
  final double paidAmount;
  final String paymentStatus;
  final DateTime? paymentDate;

  const InstallmentPayment({
    required this.id,
    required this.installmentNumber,
    required this.dueDate,
    required this.amount,
    this.paidAmount = 0,
    required this.paymentStatus,
    this.paymentDate,
  });

  factory InstallmentPayment.fromJson(Map<String, dynamic> json) {
    return InstallmentPayment(
      id: json['id'] as int,
      installmentNumber: json['installment_number'] as int,
      dueDate: DateTime.parse(json['due_date'] as String),
      amount: (json['amount'] as num).toDouble(),
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0,
      paymentStatus: json['payment_status'] as String,
      paymentDate: json['payment_date'] != null
          ? DateTime.parse(json['payment_date'] as String)
          : null,
    );
  }

  bool get isPending => paymentStatus == 'pending';
  bool get isPaid => paymentStatus == 'paid';
  bool get isOverdue => paymentStatus == 'overdue';

  @override
  List<Object?> get props => [
    id,
    installmentNumber,
    dueDate,
    amount,
    paidAmount,
    paymentStatus,
    paymentDate,
  ];
}

// ============================================================================
// SALES PIPELINE MODELS
// ============================================================================

class SalesPipeline extends Equatable {
  final int id;
  final int customerId;
  final int serviceId;
  final PipelineStage pipelineStage;
  final double? estimatedValue;
  final double? probabilityPercentage;
  final DateTime? nextFollowupDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SalesPipeline({
    required this.id,
    required this.customerId,
    required this.serviceId,
    required this.pipelineStage,
    this.estimatedValue,
    this.probabilityPercentage,
    this.nextFollowupDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SalesPipeline.fromJson(Map<String, dynamic> json) {
    return SalesPipeline(
      id: json['id'] as int,
      customerId: json['customer_id'] as int,
      serviceId: json['service_id'] as int,
      pipelineStage: PipelineStage.values.firstWhere(
        (e) => e.name == json['pipeline_stage'].replaceAll('_', ''),
        orElse: () => PipelineStage.lead,
      ),
      estimatedValue: (json['estimated_value'] as num?)?.toDouble(),
      probabilityPercentage: (json['probability_percentage'] as num?)
          ?.toDouble(),
      nextFollowupDate: json['next_followup_date'] != null
          ? DateTime.parse(json['next_followup_date'] as String)
          : null,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  @override
  List<Object?> get props => [
    id,
    customerId,
    serviceId,
    pipelineStage,
    estimatedValue,
    probabilityPercentage,
    nextFollowupDate,
    notes,
    createdAt,
    updatedAt,
  ];
}

// ============================================================================
// END OF PHASE 15 MODELS
// ============================================================================
