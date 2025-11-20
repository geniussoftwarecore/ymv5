// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delivery_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DeliveryWorkOrder _$DeliveryWorkOrderFromJson(Map<String, dynamic> json) {
  return _DeliveryWorkOrder.fromJson(json);
}

/// @nodoc
mixin _$DeliveryWorkOrder {
  int get id => throw _privateConstructorUsedError;
  int get workOrderId => throw _privateConstructorUsedError;
  String get orderNumber => throw _privateConstructorUsedError;
  int get customerId => throw _privateConstructorUsedError;
  String get customerName => throw _privateConstructorUsedError;
  String get customerEmail => throw _privateConstructorUsedError;
  String get customerPhone => throw _privateConstructorUsedError;
  String get vehicleMake => throw _privateConstructorUsedError;
  String get vehicleModel => throw _privateConstructorUsedError;
  String get vehicleLicensePlate => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String get deliveryStatus => throw _privateConstructorUsedError;
  double get totalAmount => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  List<Service> get services => throw _privateConstructorUsedError;
  String get notes => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  DateTime? get deliveredAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $DeliveryWorkOrderCopyWith<DeliveryWorkOrder> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DeliveryWorkOrderCopyWith<$Res> {
  factory $DeliveryWorkOrderCopyWith(
          DeliveryWorkOrder value, $Res Function(DeliveryWorkOrder) then) =
      _$DeliveryWorkOrderCopyWithImpl<$Res, DeliveryWorkOrder>;
  @useResult
  $Res call(
      {int id,
      int workOrderId,
      String orderNumber,
      int customerId,
      String customerName,
      String customerEmail,
      String customerPhone,
      String vehicleMake,
      String vehicleModel,
      String vehicleLicensePlate,
      String status,
      String deliveryStatus,
      double totalAmount,
      String currency,
      List<Service> services,
      String notes,
      DateTime? completedAt,
      DateTime? deliveredAt});
}

/// @nodoc
class _$DeliveryWorkOrderCopyWithImpl<$Res, $Val extends DeliveryWorkOrder>
    implements $DeliveryWorkOrderCopyWith<$Res> {
  _$DeliveryWorkOrderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? workOrderId = null,
    Object? orderNumber = null,
    Object? customerId = null,
    Object? customerName = null,
    Object? customerEmail = null,
    Object? customerPhone = null,
    Object? vehicleMake = null,
    Object? vehicleModel = null,
    Object? vehicleLicensePlate = null,
    Object? status = null,
    Object? deliveryStatus = null,
    Object? totalAmount = null,
    Object? currency = null,
    Object? services = null,
    Object? notes = null,
    Object? completedAt = freezed,
    Object? deliveredAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      orderNumber: null == orderNumber
          ? _value.orderNumber
          : orderNumber // ignore: cast_nullable_to_non_nullable
              as String,
      customerId: null == customerId
          ? _value.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as int,
      customerName: null == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String,
      customerEmail: null == customerEmail
          ? _value.customerEmail
          : customerEmail // ignore: cast_nullable_to_non_nullable
              as String,
      customerPhone: null == customerPhone
          ? _value.customerPhone
          : customerPhone // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleMake: null == vehicleMake
          ? _value.vehicleMake
          : vehicleMake // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleModel: null == vehicleModel
          ? _value.vehicleModel
          : vehicleModel // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleLicensePlate: null == vehicleLicensePlate
          ? _value.vehicleLicensePlate
          : vehicleLicensePlate // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      deliveryStatus: null == deliveryStatus
          ? _value.deliveryStatus
          : deliveryStatus // ignore: cast_nullable_to_non_nullable
              as String,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as double,
      currency: null == currency
          ? _value.currency
          : currency // ignore: cast_nullable_to_non_nullable
              as String,
      services: null == services
          ? _value.services
          : services // ignore: cast_nullable_to_non_nullable
              as List<Service>,
      notes: null == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      deliveredAt: freezed == deliveredAt
          ? _value.deliveredAt
          : deliveredAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DeliveryWorkOrderImplCopyWith<$Res>
    implements $DeliveryWorkOrderCopyWith<$Res> {
  factory _$$DeliveryWorkOrderImplCopyWith(_$DeliveryWorkOrderImpl value,
          $Res Function(_$DeliveryWorkOrderImpl) then) =
      __$$DeliveryWorkOrderImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      int workOrderId,
      String orderNumber,
      int customerId,
      String customerName,
      String customerEmail,
      String customerPhone,
      String vehicleMake,
      String vehicleModel,
      String vehicleLicensePlate,
      String status,
      String deliveryStatus,
      double totalAmount,
      String currency,
      List<Service> services,
      String notes,
      DateTime? completedAt,
      DateTime? deliveredAt});
}

/// @nodoc
class __$$DeliveryWorkOrderImplCopyWithImpl<$Res>
    extends _$DeliveryWorkOrderCopyWithImpl<$Res, _$DeliveryWorkOrderImpl>
    implements _$$DeliveryWorkOrderImplCopyWith<$Res> {
  __$$DeliveryWorkOrderImplCopyWithImpl(_$DeliveryWorkOrderImpl _value,
      $Res Function(_$DeliveryWorkOrderImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? workOrderId = null,
    Object? orderNumber = null,
    Object? customerId = null,
    Object? customerName = null,
    Object? customerEmail = null,
    Object? customerPhone = null,
    Object? vehicleMake = null,
    Object? vehicleModel = null,
    Object? vehicleLicensePlate = null,
    Object? status = null,
    Object? deliveryStatus = null,
    Object? totalAmount = null,
    Object? currency = null,
    Object? services = null,
    Object? notes = null,
    Object? completedAt = freezed,
    Object? deliveredAt = freezed,
  }) {
    return _then(_$DeliveryWorkOrderImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      orderNumber: null == orderNumber
          ? _value.orderNumber
          : orderNumber // ignore: cast_nullable_to_non_nullable
              as String,
      customerId: null == customerId
          ? _value.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as int,
      customerName: null == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String,
      customerEmail: null == customerEmail
          ? _value.customerEmail
          : customerEmail // ignore: cast_nullable_to_non_nullable
              as String,
      customerPhone: null == customerPhone
          ? _value.customerPhone
          : customerPhone // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleMake: null == vehicleMake
          ? _value.vehicleMake
          : vehicleMake // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleModel: null == vehicleModel
          ? _value.vehicleModel
          : vehicleModel // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleLicensePlate: null == vehicleLicensePlate
          ? _value.vehicleLicensePlate
          : vehicleLicensePlate // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      deliveryStatus: null == deliveryStatus
          ? _value.deliveryStatus
          : deliveryStatus // ignore: cast_nullable_to_non_nullable
              as String,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as double,
      currency: null == currency
          ? _value.currency
          : currency // ignore: cast_nullable_to_non_nullable
              as String,
      services: null == services
          ? _value._services
          : services // ignore: cast_nullable_to_non_nullable
              as List<Service>,
      notes: null == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      deliveredAt: freezed == deliveredAt
          ? _value.deliveredAt
          : deliveredAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DeliveryWorkOrderImpl implements _DeliveryWorkOrder {
  const _$DeliveryWorkOrderImpl(
      {required this.id,
      required this.workOrderId,
      required this.orderNumber,
      required this.customerId,
      required this.customerName,
      required this.customerEmail,
      required this.customerPhone,
      required this.vehicleMake,
      required this.vehicleModel,
      required this.vehicleLicensePlate,
      required this.status,
      required this.deliveryStatus,
      required this.totalAmount,
      required this.currency,
      final List<Service> services = const [],
      this.notes = '',
      this.completedAt,
      this.deliveredAt})
      : _services = services;

  factory _$DeliveryWorkOrderImpl.fromJson(Map<String, dynamic> json) =>
      _$$DeliveryWorkOrderImplFromJson(json);

  @override
  final int id;
  @override
  final int workOrderId;
  @override
  final String orderNumber;
  @override
  final int customerId;
  @override
  final String customerName;
  @override
  final String customerEmail;
  @override
  final String customerPhone;
  @override
  final String vehicleMake;
  @override
  final String vehicleModel;
  @override
  final String vehicleLicensePlate;
  @override
  final String status;
  @override
  final String deliveryStatus;
  @override
  final double totalAmount;
  @override
  final String currency;
  final List<Service> _services;
  @override
  @JsonKey()
  List<Service> get services {
    if (_services is EqualUnmodifiableListView) return _services;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_services);
  }

  @override
  @JsonKey()
  final String notes;
  @override
  final DateTime? completedAt;
  @override
  final DateTime? deliveredAt;

  @override
  String toString() {
    return 'DeliveryWorkOrder(id: $id, workOrderId: $workOrderId, orderNumber: $orderNumber, customerId: $customerId, customerName: $customerName, customerEmail: $customerEmail, customerPhone: $customerPhone, vehicleMake: $vehicleMake, vehicleModel: $vehicleModel, vehicleLicensePlate: $vehicleLicensePlate, status: $status, deliveryStatus: $deliveryStatus, totalAmount: $totalAmount, currency: $currency, services: $services, notes: $notes, completedAt: $completedAt, deliveredAt: $deliveredAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DeliveryWorkOrderImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.workOrderId, workOrderId) ||
                other.workOrderId == workOrderId) &&
            (identical(other.orderNumber, orderNumber) ||
                other.orderNumber == orderNumber) &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName) &&
            (identical(other.customerEmail, customerEmail) ||
                other.customerEmail == customerEmail) &&
            (identical(other.customerPhone, customerPhone) ||
                other.customerPhone == customerPhone) &&
            (identical(other.vehicleMake, vehicleMake) ||
                other.vehicleMake == vehicleMake) &&
            (identical(other.vehicleModel, vehicleModel) ||
                other.vehicleModel == vehicleModel) &&
            (identical(other.vehicleLicensePlate, vehicleLicensePlate) ||
                other.vehicleLicensePlate == vehicleLicensePlate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.deliveryStatus, deliveryStatus) ||
                other.deliveryStatus == deliveryStatus) &&
            (identical(other.totalAmount, totalAmount) ||
                other.totalAmount == totalAmount) &&
            (identical(other.currency, currency) ||
                other.currency == currency) &&
            const DeepCollectionEquality().equals(other._services, _services) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.deliveredAt, deliveredAt) ||
                other.deliveredAt == deliveredAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      workOrderId,
      orderNumber,
      customerId,
      customerName,
      customerEmail,
      customerPhone,
      vehicleMake,
      vehicleModel,
      vehicleLicensePlate,
      status,
      deliveryStatus,
      totalAmount,
      currency,
      const DeepCollectionEquality().hash(_services),
      notes,
      completedAt,
      deliveredAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DeliveryWorkOrderImplCopyWith<_$DeliveryWorkOrderImpl> get copyWith =>
      __$$DeliveryWorkOrderImplCopyWithImpl<_$DeliveryWorkOrderImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DeliveryWorkOrderImplToJson(
      this,
    );
  }
}

abstract class _DeliveryWorkOrder implements DeliveryWorkOrder {
  const factory _DeliveryWorkOrder(
      {required final int id,
      required final int workOrderId,
      required final String orderNumber,
      required final int customerId,
      required final String customerName,
      required final String customerEmail,
      required final String customerPhone,
      required final String vehicleMake,
      required final String vehicleModel,
      required final String vehicleLicensePlate,
      required final String status,
      required final String deliveryStatus,
      required final double totalAmount,
      required final String currency,
      final List<Service> services,
      final String notes,
      final DateTime? completedAt,
      final DateTime? deliveredAt}) = _$DeliveryWorkOrderImpl;

  factory _DeliveryWorkOrder.fromJson(Map<String, dynamic> json) =
      _$DeliveryWorkOrderImpl.fromJson;

  @override
  int get id;
  @override
  int get workOrderId;
  @override
  String get orderNumber;
  @override
  int get customerId;
  @override
  String get customerName;
  @override
  String get customerEmail;
  @override
  String get customerPhone;
  @override
  String get vehicleMake;
  @override
  String get vehicleModel;
  @override
  String get vehicleLicensePlate;
  @override
  String get status;
  @override
  String get deliveryStatus;
  @override
  double get totalAmount;
  @override
  String get currency;
  @override
  List<Service> get services;
  @override
  String get notes;
  @override
  DateTime? get completedAt;
  @override
  DateTime? get deliveredAt;
  @override
  @JsonKey(ignore: true)
  _$$DeliveryWorkOrderImplCopyWith<_$DeliveryWorkOrderImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Service _$ServiceFromJson(Map<String, dynamic> json) {
  return _Service.fromJson(json);
}

/// @nodoc
mixin _$Service {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get nameAr => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  double get price => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  int? get engineerId => throw _privateConstructorUsedError;
  String? get engineerName => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ServiceCopyWith<Service> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ServiceCopyWith<$Res> {
  factory $ServiceCopyWith(Service value, $Res Function(Service) then) =
      _$ServiceCopyWithImpl<$Res, Service>;
  @useResult
  $Res call(
      {int id,
      String name,
      String nameAr,
      String category,
      double price,
      String status,
      int? engineerId,
      String? engineerName});
}

/// @nodoc
class _$ServiceCopyWithImpl<$Res, $Val extends Service>
    implements $ServiceCopyWith<$Res> {
  _$ServiceCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? nameAr = null,
    Object? category = null,
    Object? price = null,
    Object? status = null,
    Object? engineerId = freezed,
    Object? engineerName = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      nameAr: null == nameAr
          ? _value.nameAr
          : nameAr // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      price: null == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as double,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      engineerId: freezed == engineerId
          ? _value.engineerId
          : engineerId // ignore: cast_nullable_to_non_nullable
              as int?,
      engineerName: freezed == engineerName
          ? _value.engineerName
          : engineerName // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ServiceImplCopyWith<$Res> implements $ServiceCopyWith<$Res> {
  factory _$$ServiceImplCopyWith(
          _$ServiceImpl value, $Res Function(_$ServiceImpl) then) =
      __$$ServiceImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      String nameAr,
      String category,
      double price,
      String status,
      int? engineerId,
      String? engineerName});
}

/// @nodoc
class __$$ServiceImplCopyWithImpl<$Res>
    extends _$ServiceCopyWithImpl<$Res, _$ServiceImpl>
    implements _$$ServiceImplCopyWith<$Res> {
  __$$ServiceImplCopyWithImpl(
      _$ServiceImpl _value, $Res Function(_$ServiceImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? nameAr = null,
    Object? category = null,
    Object? price = null,
    Object? status = null,
    Object? engineerId = freezed,
    Object? engineerName = freezed,
  }) {
    return _then(_$ServiceImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      nameAr: null == nameAr
          ? _value.nameAr
          : nameAr // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String,
      price: null == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as double,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      engineerId: freezed == engineerId
          ? _value.engineerId
          : engineerId // ignore: cast_nullable_to_non_nullable
              as int?,
      engineerName: freezed == engineerName
          ? _value.engineerName
          : engineerName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ServiceImpl implements _Service {
  const _$ServiceImpl(
      {required this.id,
      required this.name,
      required this.nameAr,
      required this.category,
      required this.price,
      required this.status,
      this.engineerId,
      this.engineerName});

  factory _$ServiceImpl.fromJson(Map<String, dynamic> json) =>
      _$$ServiceImplFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  final String nameAr;
  @override
  final String category;
  @override
  final double price;
  @override
  final String status;
  @override
  final int? engineerId;
  @override
  final String? engineerName;

  @override
  String toString() {
    return 'Service(id: $id, name: $name, nameAr: $nameAr, category: $category, price: $price, status: $status, engineerId: $engineerId, engineerName: $engineerName)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ServiceImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.nameAr, nameAr) || other.nameAr == nameAr) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.engineerId, engineerId) ||
                other.engineerId == engineerId) &&
            (identical(other.engineerName, engineerName) ||
                other.engineerName == engineerName));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, nameAr, category,
      price, status, engineerId, engineerName);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ServiceImplCopyWith<_$ServiceImpl> get copyWith =>
      __$$ServiceImplCopyWithImpl<_$ServiceImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ServiceImplToJson(
      this,
    );
  }
}

abstract class _Service implements Service {
  const factory _Service(
      {required final int id,
      required final String name,
      required final String nameAr,
      required final String category,
      required final double price,
      required final String status,
      final int? engineerId,
      final String? engineerName}) = _$ServiceImpl;

  factory _Service.fromJson(Map<String, dynamic> json) = _$ServiceImpl.fromJson;

  @override
  int get id;
  @override
  String get name;
  @override
  String get nameAr;
  @override
  String get category;
  @override
  double get price;
  @override
  String get status;
  @override
  int? get engineerId;
  @override
  String? get engineerName;
  @override
  @JsonKey(ignore: true)
  _$$ServiceImplCopyWith<_$ServiceImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NotificationRequest _$NotificationRequestFromJson(Map<String, dynamic> json) {
  return _NotificationRequest.fromJson(json);
}

/// @nodoc
mixin _$NotificationRequest {
  int get workOrderId => throw _privateConstructorUsedError;
  String get customerEmail => throw _privateConstructorUsedError;
  String get customerPhone => throw _privateConstructorUsedError;
  String get customerName => throw _privateConstructorUsedError;
  String get orderNumber => throw _privateConstructorUsedError;
  String get vehicleMake => throw _privateConstructorUsedError;
  String get vehicleModel => throw _privateConstructorUsedError;
  String get vehicleLicensePlate => throw _privateConstructorUsedError;
  double get totalAmount => throw _privateConstructorUsedError;
  List<String> get channels => throw _privateConstructorUsedError;
  String get language => throw _privateConstructorUsedError;
  List<String>? get servicesList => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $NotificationRequestCopyWith<NotificationRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationRequestCopyWith<$Res> {
  factory $NotificationRequestCopyWith(
          NotificationRequest value, $Res Function(NotificationRequest) then) =
      _$NotificationRequestCopyWithImpl<$Res, NotificationRequest>;
  @useResult
  $Res call(
      {int workOrderId,
      String customerEmail,
      String customerPhone,
      String customerName,
      String orderNumber,
      String vehicleMake,
      String vehicleModel,
      String vehicleLicensePlate,
      double totalAmount,
      List<String> channels,
      String language,
      List<String>? servicesList});
}

/// @nodoc
class _$NotificationRequestCopyWithImpl<$Res, $Val extends NotificationRequest>
    implements $NotificationRequestCopyWith<$Res> {
  _$NotificationRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workOrderId = null,
    Object? customerEmail = null,
    Object? customerPhone = null,
    Object? customerName = null,
    Object? orderNumber = null,
    Object? vehicleMake = null,
    Object? vehicleModel = null,
    Object? vehicleLicensePlate = null,
    Object? totalAmount = null,
    Object? channels = null,
    Object? language = null,
    Object? servicesList = freezed,
  }) {
    return _then(_value.copyWith(
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      customerEmail: null == customerEmail
          ? _value.customerEmail
          : customerEmail // ignore: cast_nullable_to_non_nullable
              as String,
      customerPhone: null == customerPhone
          ? _value.customerPhone
          : customerPhone // ignore: cast_nullable_to_non_nullable
              as String,
      customerName: null == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String,
      orderNumber: null == orderNumber
          ? _value.orderNumber
          : orderNumber // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleMake: null == vehicleMake
          ? _value.vehicleMake
          : vehicleMake // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleModel: null == vehicleModel
          ? _value.vehicleModel
          : vehicleModel // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleLicensePlate: null == vehicleLicensePlate
          ? _value.vehicleLicensePlate
          : vehicleLicensePlate // ignore: cast_nullable_to_non_nullable
              as String,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as double,
      channels: null == channels
          ? _value.channels
          : channels // ignore: cast_nullable_to_non_nullable
              as List<String>,
      language: null == language
          ? _value.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      servicesList: freezed == servicesList
          ? _value.servicesList
          : servicesList // ignore: cast_nullable_to_non_nullable
              as List<String>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NotificationRequestImplCopyWith<$Res>
    implements $NotificationRequestCopyWith<$Res> {
  factory _$$NotificationRequestImplCopyWith(_$NotificationRequestImpl value,
          $Res Function(_$NotificationRequestImpl) then) =
      __$$NotificationRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int workOrderId,
      String customerEmail,
      String customerPhone,
      String customerName,
      String orderNumber,
      String vehicleMake,
      String vehicleModel,
      String vehicleLicensePlate,
      double totalAmount,
      List<String> channels,
      String language,
      List<String>? servicesList});
}

/// @nodoc
class __$$NotificationRequestImplCopyWithImpl<$Res>
    extends _$NotificationRequestCopyWithImpl<$Res, _$NotificationRequestImpl>
    implements _$$NotificationRequestImplCopyWith<$Res> {
  __$$NotificationRequestImplCopyWithImpl(_$NotificationRequestImpl _value,
      $Res Function(_$NotificationRequestImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workOrderId = null,
    Object? customerEmail = null,
    Object? customerPhone = null,
    Object? customerName = null,
    Object? orderNumber = null,
    Object? vehicleMake = null,
    Object? vehicleModel = null,
    Object? vehicleLicensePlate = null,
    Object? totalAmount = null,
    Object? channels = null,
    Object? language = null,
    Object? servicesList = freezed,
  }) {
    return _then(_$NotificationRequestImpl(
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      customerEmail: null == customerEmail
          ? _value.customerEmail
          : customerEmail // ignore: cast_nullable_to_non_nullable
              as String,
      customerPhone: null == customerPhone
          ? _value.customerPhone
          : customerPhone // ignore: cast_nullable_to_non_nullable
              as String,
      customerName: null == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String,
      orderNumber: null == orderNumber
          ? _value.orderNumber
          : orderNumber // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleMake: null == vehicleMake
          ? _value.vehicleMake
          : vehicleMake // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleModel: null == vehicleModel
          ? _value.vehicleModel
          : vehicleModel // ignore: cast_nullable_to_non_nullable
              as String,
      vehicleLicensePlate: null == vehicleLicensePlate
          ? _value.vehicleLicensePlate
          : vehicleLicensePlate // ignore: cast_nullable_to_non_nullable
              as String,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as double,
      channels: null == channels
          ? _value._channels
          : channels // ignore: cast_nullable_to_non_nullable
              as List<String>,
      language: null == language
          ? _value.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      servicesList: freezed == servicesList
          ? _value._servicesList
          : servicesList // ignore: cast_nullable_to_non_nullable
              as List<String>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$NotificationRequestImpl implements _NotificationRequest {
  const _$NotificationRequestImpl(
      {required this.workOrderId,
      required this.customerEmail,
      required this.customerPhone,
      required this.customerName,
      required this.orderNumber,
      required this.vehicleMake,
      required this.vehicleModel,
      required this.vehicleLicensePlate,
      required this.totalAmount,
      final List<String> channels = const ['email', 'sms', 'whatsapp'],
      this.language = 'ar',
      final List<String>? servicesList})
      : _channels = channels,
        _servicesList = servicesList;

  factory _$NotificationRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$NotificationRequestImplFromJson(json);

  @override
  final int workOrderId;
  @override
  final String customerEmail;
  @override
  final String customerPhone;
  @override
  final String customerName;
  @override
  final String orderNumber;
  @override
  final String vehicleMake;
  @override
  final String vehicleModel;
  @override
  final String vehicleLicensePlate;
  @override
  final double totalAmount;
  final List<String> _channels;
  @override
  @JsonKey()
  List<String> get channels {
    if (_channels is EqualUnmodifiableListView) return _channels;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_channels);
  }

  @override
  @JsonKey()
  final String language;
  final List<String>? _servicesList;
  @override
  List<String>? get servicesList {
    final value = _servicesList;
    if (value == null) return null;
    if (_servicesList is EqualUnmodifiableListView) return _servicesList;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'NotificationRequest(workOrderId: $workOrderId, customerEmail: $customerEmail, customerPhone: $customerPhone, customerName: $customerName, orderNumber: $orderNumber, vehicleMake: $vehicleMake, vehicleModel: $vehicleModel, vehicleLicensePlate: $vehicleLicensePlate, totalAmount: $totalAmount, channels: $channels, language: $language, servicesList: $servicesList)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationRequestImpl &&
            (identical(other.workOrderId, workOrderId) ||
                other.workOrderId == workOrderId) &&
            (identical(other.customerEmail, customerEmail) ||
                other.customerEmail == customerEmail) &&
            (identical(other.customerPhone, customerPhone) ||
                other.customerPhone == customerPhone) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName) &&
            (identical(other.orderNumber, orderNumber) ||
                other.orderNumber == orderNumber) &&
            (identical(other.vehicleMake, vehicleMake) ||
                other.vehicleMake == vehicleMake) &&
            (identical(other.vehicleModel, vehicleModel) ||
                other.vehicleModel == vehicleModel) &&
            (identical(other.vehicleLicensePlate, vehicleLicensePlate) ||
                other.vehicleLicensePlate == vehicleLicensePlate) &&
            (identical(other.totalAmount, totalAmount) ||
                other.totalAmount == totalAmount) &&
            const DeepCollectionEquality().equals(other._channels, _channels) &&
            (identical(other.language, language) ||
                other.language == language) &&
            const DeepCollectionEquality()
                .equals(other._servicesList, _servicesList));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      workOrderId,
      customerEmail,
      customerPhone,
      customerName,
      orderNumber,
      vehicleMake,
      vehicleModel,
      vehicleLicensePlate,
      totalAmount,
      const DeepCollectionEquality().hash(_channels),
      language,
      const DeepCollectionEquality().hash(_servicesList));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationRequestImplCopyWith<_$NotificationRequestImpl> get copyWith =>
      __$$NotificationRequestImplCopyWithImpl<_$NotificationRequestImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NotificationRequestImplToJson(
      this,
    );
  }
}

abstract class _NotificationRequest implements NotificationRequest {
  const factory _NotificationRequest(
      {required final int workOrderId,
      required final String customerEmail,
      required final String customerPhone,
      required final String customerName,
      required final String orderNumber,
      required final String vehicleMake,
      required final String vehicleModel,
      required final String vehicleLicensePlate,
      required final double totalAmount,
      final List<String> channels,
      final String language,
      final List<String>? servicesList}) = _$NotificationRequestImpl;

  factory _NotificationRequest.fromJson(Map<String, dynamic> json) =
      _$NotificationRequestImpl.fromJson;

  @override
  int get workOrderId;
  @override
  String get customerEmail;
  @override
  String get customerPhone;
  @override
  String get customerName;
  @override
  String get orderNumber;
  @override
  String get vehicleMake;
  @override
  String get vehicleModel;
  @override
  String get vehicleLicensePlate;
  @override
  double get totalAmount;
  @override
  List<String> get channels;
  @override
  String get language;
  @override
  List<String>? get servicesList;
  @override
  @JsonKey(ignore: true)
  _$$NotificationRequestImplCopyWith<_$NotificationRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SignatureRequest _$SignatureRequestFromJson(Map<String, dynamic> json) {
  return _SignatureRequest.fromJson(json);
}

/// @nodoc
mixin _$SignatureRequest {
  int get workOrderId => throw _privateConstructorUsedError;
  int get customerId => throw _privateConstructorUsedError;
  String get signatureData => throw _privateConstructorUsedError;
  String? get deviceType => throw _privateConstructorUsedError;
  String? get ipAddress => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SignatureRequestCopyWith<SignatureRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SignatureRequestCopyWith<$Res> {
  factory $SignatureRequestCopyWith(
          SignatureRequest value, $Res Function(SignatureRequest) then) =
      _$SignatureRequestCopyWithImpl<$Res, SignatureRequest>;
  @useResult
  $Res call(
      {int workOrderId,
      int customerId,
      String signatureData,
      String? deviceType,
      String? ipAddress});
}

/// @nodoc
class _$SignatureRequestCopyWithImpl<$Res, $Val extends SignatureRequest>
    implements $SignatureRequestCopyWith<$Res> {
  _$SignatureRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workOrderId = null,
    Object? customerId = null,
    Object? signatureData = null,
    Object? deviceType = freezed,
    Object? ipAddress = freezed,
  }) {
    return _then(_value.copyWith(
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      customerId: null == customerId
          ? _value.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as int,
      signatureData: null == signatureData
          ? _value.signatureData
          : signatureData // ignore: cast_nullable_to_non_nullable
              as String,
      deviceType: freezed == deviceType
          ? _value.deviceType
          : deviceType // ignore: cast_nullable_to_non_nullable
              as String?,
      ipAddress: freezed == ipAddress
          ? _value.ipAddress
          : ipAddress // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SignatureRequestImplCopyWith<$Res>
    implements $SignatureRequestCopyWith<$Res> {
  factory _$$SignatureRequestImplCopyWith(_$SignatureRequestImpl value,
          $Res Function(_$SignatureRequestImpl) then) =
      __$$SignatureRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int workOrderId,
      int customerId,
      String signatureData,
      String? deviceType,
      String? ipAddress});
}

/// @nodoc
class __$$SignatureRequestImplCopyWithImpl<$Res>
    extends _$SignatureRequestCopyWithImpl<$Res, _$SignatureRequestImpl>
    implements _$$SignatureRequestImplCopyWith<$Res> {
  __$$SignatureRequestImplCopyWithImpl(_$SignatureRequestImpl _value,
      $Res Function(_$SignatureRequestImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workOrderId = null,
    Object? customerId = null,
    Object? signatureData = null,
    Object? deviceType = freezed,
    Object? ipAddress = freezed,
  }) {
    return _then(_$SignatureRequestImpl(
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      customerId: null == customerId
          ? _value.customerId
          : customerId // ignore: cast_nullable_to_non_nullable
              as int,
      signatureData: null == signatureData
          ? _value.signatureData
          : signatureData // ignore: cast_nullable_to_non_nullable
              as String,
      deviceType: freezed == deviceType
          ? _value.deviceType
          : deviceType // ignore: cast_nullable_to_non_nullable
              as String?,
      ipAddress: freezed == ipAddress
          ? _value.ipAddress
          : ipAddress // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SignatureRequestImpl implements _SignatureRequest {
  const _$SignatureRequestImpl(
      {required this.workOrderId,
      required this.customerId,
      required this.signatureData,
      this.deviceType,
      this.ipAddress});

  factory _$SignatureRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$SignatureRequestImplFromJson(json);

  @override
  final int workOrderId;
  @override
  final int customerId;
  @override
  final String signatureData;
  @override
  final String? deviceType;
  @override
  final String? ipAddress;

  @override
  String toString() {
    return 'SignatureRequest(workOrderId: $workOrderId, customerId: $customerId, signatureData: $signatureData, deviceType: $deviceType, ipAddress: $ipAddress)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SignatureRequestImpl &&
            (identical(other.workOrderId, workOrderId) ||
                other.workOrderId == workOrderId) &&
            (identical(other.customerId, customerId) ||
                other.customerId == customerId) &&
            (identical(other.signatureData, signatureData) ||
                other.signatureData == signatureData) &&
            (identical(other.deviceType, deviceType) ||
                other.deviceType == deviceType) &&
            (identical(other.ipAddress, ipAddress) ||
                other.ipAddress == ipAddress));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, workOrderId, customerId,
      signatureData, deviceType, ipAddress);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SignatureRequestImplCopyWith<_$SignatureRequestImpl> get copyWith =>
      __$$SignatureRequestImplCopyWithImpl<_$SignatureRequestImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SignatureRequestImplToJson(
      this,
    );
  }
}

abstract class _SignatureRequest implements SignatureRequest {
  const factory _SignatureRequest(
      {required final int workOrderId,
      required final int customerId,
      required final String signatureData,
      final String? deviceType,
      final String? ipAddress}) = _$SignatureRequestImpl;

  factory _SignatureRequest.fromJson(Map<String, dynamic> json) =
      _$SignatureRequestImpl.fromJson;

  @override
  int get workOrderId;
  @override
  int get customerId;
  @override
  String get signatureData;
  @override
  String? get deviceType;
  @override
  String? get ipAddress;
  @override
  @JsonKey(ignore: true)
  _$$SignatureRequestImplCopyWith<_$SignatureRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SignatureResponse _$SignatureResponseFromJson(Map<String, dynamic> json) {
  return _SignatureResponse.fromJson(json);
}

/// @nodoc
mixin _$SignatureResponse {
  bool get success => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  int get workOrderId => throw _privateConstructorUsedError;
  String get signatureUrl => throw _privateConstructorUsedError;
  int get signatureId => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SignatureResponseCopyWith<SignatureResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SignatureResponseCopyWith<$Res> {
  factory $SignatureResponseCopyWith(
          SignatureResponse value, $Res Function(SignatureResponse) then) =
      _$SignatureResponseCopyWithImpl<$Res, SignatureResponse>;
  @useResult
  $Res call(
      {bool success,
      String message,
      int workOrderId,
      String signatureUrl,
      int signatureId});
}

/// @nodoc
class _$SignatureResponseCopyWithImpl<$Res, $Val extends SignatureResponse>
    implements $SignatureResponseCopyWith<$Res> {
  _$SignatureResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? workOrderId = null,
    Object? signatureUrl = null,
    Object? signatureId = null,
  }) {
    return _then(_value.copyWith(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      signatureUrl: null == signatureUrl
          ? _value.signatureUrl
          : signatureUrl // ignore: cast_nullable_to_non_nullable
              as String,
      signatureId: null == signatureId
          ? _value.signatureId
          : signatureId // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SignatureResponseImplCopyWith<$Res>
    implements $SignatureResponseCopyWith<$Res> {
  factory _$$SignatureResponseImplCopyWith(_$SignatureResponseImpl value,
          $Res Function(_$SignatureResponseImpl) then) =
      __$$SignatureResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool success,
      String message,
      int workOrderId,
      String signatureUrl,
      int signatureId});
}

/// @nodoc
class __$$SignatureResponseImplCopyWithImpl<$Res>
    extends _$SignatureResponseCopyWithImpl<$Res, _$SignatureResponseImpl>
    implements _$$SignatureResponseImplCopyWith<$Res> {
  __$$SignatureResponseImplCopyWithImpl(_$SignatureResponseImpl _value,
      $Res Function(_$SignatureResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? workOrderId = null,
    Object? signatureUrl = null,
    Object? signatureId = null,
  }) {
    return _then(_$SignatureResponseImpl(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      signatureUrl: null == signatureUrl
          ? _value.signatureUrl
          : signatureUrl // ignore: cast_nullable_to_non_nullable
              as String,
      signatureId: null == signatureId
          ? _value.signatureId
          : signatureId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SignatureResponseImpl implements _SignatureResponse {
  const _$SignatureResponseImpl(
      {required this.success,
      required this.message,
      required this.workOrderId,
      required this.signatureUrl,
      required this.signatureId});

  factory _$SignatureResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$SignatureResponseImplFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  @override
  final int workOrderId;
  @override
  final String signatureUrl;
  @override
  final int signatureId;

  @override
  String toString() {
    return 'SignatureResponse(success: $success, message: $message, workOrderId: $workOrderId, signatureUrl: $signatureUrl, signatureId: $signatureId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SignatureResponseImpl &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.workOrderId, workOrderId) ||
                other.workOrderId == workOrderId) &&
            (identical(other.signatureUrl, signatureUrl) ||
                other.signatureUrl == signatureUrl) &&
            (identical(other.signatureId, signatureId) ||
                other.signatureId == signatureId));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, success, message, workOrderId, signatureUrl, signatureId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SignatureResponseImplCopyWith<_$SignatureResponseImpl> get copyWith =>
      __$$SignatureResponseImplCopyWithImpl<_$SignatureResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SignatureResponseImplToJson(
      this,
    );
  }
}

abstract class _SignatureResponse implements SignatureResponse {
  const factory _SignatureResponse(
      {required final bool success,
      required final String message,
      required final int workOrderId,
      required final String signatureUrl,
      required final int signatureId}) = _$SignatureResponseImpl;

  factory _SignatureResponse.fromJson(Map<String, dynamic> json) =
      _$SignatureResponseImpl.fromJson;

  @override
  bool get success;
  @override
  String get message;
  @override
  int get workOrderId;
  @override
  String get signatureUrl;
  @override
  int get signatureId;
  @override
  @JsonKey(ignore: true)
  _$$SignatureResponseImplCopyWith<_$SignatureResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CloseDeliveryResponse _$CloseDeliveryResponseFromJson(
    Map<String, dynamic> json) {
  return _CloseDeliveryResponse.fromJson(json);
}

/// @nodoc
mixin _$CloseDeliveryResponse {
  bool get success => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  int get workOrderId => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String? get deliveryConfirmedAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $CloseDeliveryResponseCopyWith<CloseDeliveryResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CloseDeliveryResponseCopyWith<$Res> {
  factory $CloseDeliveryResponseCopyWith(CloseDeliveryResponse value,
          $Res Function(CloseDeliveryResponse) then) =
      _$CloseDeliveryResponseCopyWithImpl<$Res, CloseDeliveryResponse>;
  @useResult
  $Res call(
      {bool success,
      String message,
      int workOrderId,
      String status,
      String? deliveryConfirmedAt});
}

/// @nodoc
class _$CloseDeliveryResponseCopyWithImpl<$Res,
        $Val extends CloseDeliveryResponse>
    implements $CloseDeliveryResponseCopyWith<$Res> {
  _$CloseDeliveryResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? workOrderId = null,
    Object? status = null,
    Object? deliveryConfirmedAt = freezed,
  }) {
    return _then(_value.copyWith(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      deliveryConfirmedAt: freezed == deliveryConfirmedAt
          ? _value.deliveryConfirmedAt
          : deliveryConfirmedAt // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CloseDeliveryResponseImplCopyWith<$Res>
    implements $CloseDeliveryResponseCopyWith<$Res> {
  factory _$$CloseDeliveryResponseImplCopyWith(
          _$CloseDeliveryResponseImpl value,
          $Res Function(_$CloseDeliveryResponseImpl) then) =
      __$$CloseDeliveryResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool success,
      String message,
      int workOrderId,
      String status,
      String? deliveryConfirmedAt});
}

/// @nodoc
class __$$CloseDeliveryResponseImplCopyWithImpl<$Res>
    extends _$CloseDeliveryResponseCopyWithImpl<$Res,
        _$CloseDeliveryResponseImpl>
    implements _$$CloseDeliveryResponseImplCopyWith<$Res> {
  __$$CloseDeliveryResponseImplCopyWithImpl(_$CloseDeliveryResponseImpl _value,
      $Res Function(_$CloseDeliveryResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? workOrderId = null,
    Object? status = null,
    Object? deliveryConfirmedAt = freezed,
  }) {
    return _then(_$CloseDeliveryResponseImpl(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      deliveryConfirmedAt: freezed == deliveryConfirmedAt
          ? _value.deliveryConfirmedAt
          : deliveryConfirmedAt // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CloseDeliveryResponseImpl implements _CloseDeliveryResponse {
  const _$CloseDeliveryResponseImpl(
      {required this.success,
      required this.message,
      required this.workOrderId,
      required this.status,
      this.deliveryConfirmedAt});

  factory _$CloseDeliveryResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$CloseDeliveryResponseImplFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  @override
  final int workOrderId;
  @override
  final String status;
  @override
  final String? deliveryConfirmedAt;

  @override
  String toString() {
    return 'CloseDeliveryResponse(success: $success, message: $message, workOrderId: $workOrderId, status: $status, deliveryConfirmedAt: $deliveryConfirmedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CloseDeliveryResponseImpl &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.workOrderId, workOrderId) ||
                other.workOrderId == workOrderId) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.deliveryConfirmedAt, deliveryConfirmedAt) ||
                other.deliveryConfirmedAt == deliveryConfirmedAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, success, message, workOrderId, status, deliveryConfirmedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$CloseDeliveryResponseImplCopyWith<_$CloseDeliveryResponseImpl>
      get copyWith => __$$CloseDeliveryResponseImplCopyWithImpl<
          _$CloseDeliveryResponseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CloseDeliveryResponseImplToJson(
      this,
    );
  }
}

abstract class _CloseDeliveryResponse implements CloseDeliveryResponse {
  const factory _CloseDeliveryResponse(
      {required final bool success,
      required final String message,
      required final int workOrderId,
      required final String status,
      final String? deliveryConfirmedAt}) = _$CloseDeliveryResponseImpl;

  factory _CloseDeliveryResponse.fromJson(Map<String, dynamic> json) =
      _$CloseDeliveryResponseImpl.fromJson;

  @override
  bool get success;
  @override
  String get message;
  @override
  int get workOrderId;
  @override
  String get status;
  @override
  String? get deliveryConfirmedAt;
  @override
  @JsonKey(ignore: true)
  _$$CloseDeliveryResponseImplCopyWith<_$CloseDeliveryResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}

DeliveryStatus _$DeliveryStatusFromJson(Map<String, dynamic> json) {
  return _DeliveryStatus.fromJson(json);
}

/// @nodoc
mixin _$DeliveryStatus {
  int get workOrderId => throw _privateConstructorUsedError;
  bool get notificationSent => throw _privateConstructorUsedError;
  bool get signatureVerified => throw _privateConstructorUsedError;
  String? get signatureUrl => throw _privateConstructorUsedError;
  String get deliveryStatus => throw _privateConstructorUsedError;
  String? get deliveryConfirmedAt => throw _privateConstructorUsedError;
  List<NotificationLogEntry> get notifications =>
      throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $DeliveryStatusCopyWith<DeliveryStatus> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DeliveryStatusCopyWith<$Res> {
  factory $DeliveryStatusCopyWith(
          DeliveryStatus value, $Res Function(DeliveryStatus) then) =
      _$DeliveryStatusCopyWithImpl<$Res, DeliveryStatus>;
  @useResult
  $Res call(
      {int workOrderId,
      bool notificationSent,
      bool signatureVerified,
      String? signatureUrl,
      String deliveryStatus,
      String? deliveryConfirmedAt,
      List<NotificationLogEntry> notifications});
}

/// @nodoc
class _$DeliveryStatusCopyWithImpl<$Res, $Val extends DeliveryStatus>
    implements $DeliveryStatusCopyWith<$Res> {
  _$DeliveryStatusCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workOrderId = null,
    Object? notificationSent = null,
    Object? signatureVerified = null,
    Object? signatureUrl = freezed,
    Object? deliveryStatus = null,
    Object? deliveryConfirmedAt = freezed,
    Object? notifications = null,
  }) {
    return _then(_value.copyWith(
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      notificationSent: null == notificationSent
          ? _value.notificationSent
          : notificationSent // ignore: cast_nullable_to_non_nullable
              as bool,
      signatureVerified: null == signatureVerified
          ? _value.signatureVerified
          : signatureVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      signatureUrl: freezed == signatureUrl
          ? _value.signatureUrl
          : signatureUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      deliveryStatus: null == deliveryStatus
          ? _value.deliveryStatus
          : deliveryStatus // ignore: cast_nullable_to_non_nullable
              as String,
      deliveryConfirmedAt: freezed == deliveryConfirmedAt
          ? _value.deliveryConfirmedAt
          : deliveryConfirmedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      notifications: null == notifications
          ? _value.notifications
          : notifications // ignore: cast_nullable_to_non_nullable
              as List<NotificationLogEntry>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DeliveryStatusImplCopyWith<$Res>
    implements $DeliveryStatusCopyWith<$Res> {
  factory _$$DeliveryStatusImplCopyWith(_$DeliveryStatusImpl value,
          $Res Function(_$DeliveryStatusImpl) then) =
      __$$DeliveryStatusImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int workOrderId,
      bool notificationSent,
      bool signatureVerified,
      String? signatureUrl,
      String deliveryStatus,
      String? deliveryConfirmedAt,
      List<NotificationLogEntry> notifications});
}

/// @nodoc
class __$$DeliveryStatusImplCopyWithImpl<$Res>
    extends _$DeliveryStatusCopyWithImpl<$Res, _$DeliveryStatusImpl>
    implements _$$DeliveryStatusImplCopyWith<$Res> {
  __$$DeliveryStatusImplCopyWithImpl(
      _$DeliveryStatusImpl _value, $Res Function(_$DeliveryStatusImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? workOrderId = null,
    Object? notificationSent = null,
    Object? signatureVerified = null,
    Object? signatureUrl = freezed,
    Object? deliveryStatus = null,
    Object? deliveryConfirmedAt = freezed,
    Object? notifications = null,
  }) {
    return _then(_$DeliveryStatusImpl(
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      notificationSent: null == notificationSent
          ? _value.notificationSent
          : notificationSent // ignore: cast_nullable_to_non_nullable
              as bool,
      signatureVerified: null == signatureVerified
          ? _value.signatureVerified
          : signatureVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      signatureUrl: freezed == signatureUrl
          ? _value.signatureUrl
          : signatureUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      deliveryStatus: null == deliveryStatus
          ? _value.deliveryStatus
          : deliveryStatus // ignore: cast_nullable_to_non_nullable
              as String,
      deliveryConfirmedAt: freezed == deliveryConfirmedAt
          ? _value.deliveryConfirmedAt
          : deliveryConfirmedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      notifications: null == notifications
          ? _value._notifications
          : notifications // ignore: cast_nullable_to_non_nullable
              as List<NotificationLogEntry>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DeliveryStatusImpl implements _DeliveryStatus {
  const _$DeliveryStatusImpl(
      {required this.workOrderId,
      required this.notificationSent,
      required this.signatureVerified,
      this.signatureUrl,
      required this.deliveryStatus,
      this.deliveryConfirmedAt,
      final List<NotificationLogEntry> notifications = const []})
      : _notifications = notifications;

  factory _$DeliveryStatusImpl.fromJson(Map<String, dynamic> json) =>
      _$$DeliveryStatusImplFromJson(json);

  @override
  final int workOrderId;
  @override
  final bool notificationSent;
  @override
  final bool signatureVerified;
  @override
  final String? signatureUrl;
  @override
  final String deliveryStatus;
  @override
  final String? deliveryConfirmedAt;
  final List<NotificationLogEntry> _notifications;
  @override
  @JsonKey()
  List<NotificationLogEntry> get notifications {
    if (_notifications is EqualUnmodifiableListView) return _notifications;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_notifications);
  }

  @override
  String toString() {
    return 'DeliveryStatus(workOrderId: $workOrderId, notificationSent: $notificationSent, signatureVerified: $signatureVerified, signatureUrl: $signatureUrl, deliveryStatus: $deliveryStatus, deliveryConfirmedAt: $deliveryConfirmedAt, notifications: $notifications)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DeliveryStatusImpl &&
            (identical(other.workOrderId, workOrderId) ||
                other.workOrderId == workOrderId) &&
            (identical(other.notificationSent, notificationSent) ||
                other.notificationSent == notificationSent) &&
            (identical(other.signatureVerified, signatureVerified) ||
                other.signatureVerified == signatureVerified) &&
            (identical(other.signatureUrl, signatureUrl) ||
                other.signatureUrl == signatureUrl) &&
            (identical(other.deliveryStatus, deliveryStatus) ||
                other.deliveryStatus == deliveryStatus) &&
            (identical(other.deliveryConfirmedAt, deliveryConfirmedAt) ||
                other.deliveryConfirmedAt == deliveryConfirmedAt) &&
            const DeepCollectionEquality()
                .equals(other._notifications, _notifications));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      workOrderId,
      notificationSent,
      signatureVerified,
      signatureUrl,
      deliveryStatus,
      deliveryConfirmedAt,
      const DeepCollectionEquality().hash(_notifications));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DeliveryStatusImplCopyWith<_$DeliveryStatusImpl> get copyWith =>
      __$$DeliveryStatusImplCopyWithImpl<_$DeliveryStatusImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DeliveryStatusImplToJson(
      this,
    );
  }
}

abstract class _DeliveryStatus implements DeliveryStatus {
  const factory _DeliveryStatus(
      {required final int workOrderId,
      required final bool notificationSent,
      required final bool signatureVerified,
      final String? signatureUrl,
      required final String deliveryStatus,
      final String? deliveryConfirmedAt,
      final List<NotificationLogEntry> notifications}) = _$DeliveryStatusImpl;

  factory _DeliveryStatus.fromJson(Map<String, dynamic> json) =
      _$DeliveryStatusImpl.fromJson;

  @override
  int get workOrderId;
  @override
  bool get notificationSent;
  @override
  bool get signatureVerified;
  @override
  String? get signatureUrl;
  @override
  String get deliveryStatus;
  @override
  String? get deliveryConfirmedAt;
  @override
  List<NotificationLogEntry> get notifications;
  @override
  @JsonKey(ignore: true)
  _$$DeliveryStatusImplCopyWith<_$DeliveryStatusImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NotificationLogEntry _$NotificationLogEntryFromJson(Map<String, dynamic> json) {
  return _NotificationLogEntry.fromJson(json);
}

/// @nodoc
mixin _$NotificationLogEntry {
  String get channel => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String? get sentAt => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $NotificationLogEntryCopyWith<NotificationLogEntry> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationLogEntryCopyWith<$Res> {
  factory $NotificationLogEntryCopyWith(NotificationLogEntry value,
          $Res Function(NotificationLogEntry) then) =
      _$NotificationLogEntryCopyWithImpl<$Res, NotificationLogEntry>;
  @useResult
  $Res call(
      {String channel, String status, String? sentAt, String? errorMessage});
}

/// @nodoc
class _$NotificationLogEntryCopyWithImpl<$Res,
        $Val extends NotificationLogEntry>
    implements $NotificationLogEntryCopyWith<$Res> {
  _$NotificationLogEntryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? channel = null,
    Object? status = null,
    Object? sentAt = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_value.copyWith(
      channel: null == channel
          ? _value.channel
          : channel // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      sentAt: freezed == sentAt
          ? _value.sentAt
          : sentAt // ignore: cast_nullable_to_non_nullable
              as String?,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NotificationLogEntryImplCopyWith<$Res>
    implements $NotificationLogEntryCopyWith<$Res> {
  factory _$$NotificationLogEntryImplCopyWith(_$NotificationLogEntryImpl value,
          $Res Function(_$NotificationLogEntryImpl) then) =
      __$$NotificationLogEntryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String channel, String status, String? sentAt, String? errorMessage});
}

/// @nodoc
class __$$NotificationLogEntryImplCopyWithImpl<$Res>
    extends _$NotificationLogEntryCopyWithImpl<$Res, _$NotificationLogEntryImpl>
    implements _$$NotificationLogEntryImplCopyWith<$Res> {
  __$$NotificationLogEntryImplCopyWithImpl(_$NotificationLogEntryImpl _value,
      $Res Function(_$NotificationLogEntryImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? channel = null,
    Object? status = null,
    Object? sentAt = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_$NotificationLogEntryImpl(
      channel: null == channel
          ? _value.channel
          : channel // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      sentAt: freezed == sentAt
          ? _value.sentAt
          : sentAt // ignore: cast_nullable_to_non_nullable
              as String?,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$NotificationLogEntryImpl implements _NotificationLogEntry {
  const _$NotificationLogEntryImpl(
      {required this.channel,
      required this.status,
      this.sentAt,
      this.errorMessage});

  factory _$NotificationLogEntryImpl.fromJson(Map<String, dynamic> json) =>
      _$$NotificationLogEntryImplFromJson(json);

  @override
  final String channel;
  @override
  final String status;
  @override
  final String? sentAt;
  @override
  final String? errorMessage;

  @override
  String toString() {
    return 'NotificationLogEntry(channel: $channel, status: $status, sentAt: $sentAt, errorMessage: $errorMessage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationLogEntryImpl &&
            (identical(other.channel, channel) || other.channel == channel) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.sentAt, sentAt) || other.sentAt == sentAt) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode =>
      Object.hash(runtimeType, channel, status, sentAt, errorMessage);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationLogEntryImplCopyWith<_$NotificationLogEntryImpl>
      get copyWith =>
          __$$NotificationLogEntryImplCopyWithImpl<_$NotificationLogEntryImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NotificationLogEntryImplToJson(
      this,
    );
  }
}

abstract class _NotificationLogEntry implements NotificationLogEntry {
  const factory _NotificationLogEntry(
      {required final String channel,
      required final String status,
      final String? sentAt,
      final String? errorMessage}) = _$NotificationLogEntryImpl;

  factory _NotificationLogEntry.fromJson(Map<String, dynamic> json) =
      _$NotificationLogEntryImpl.fromJson;

  @override
  String get channel;
  @override
  String get status;
  @override
  String? get sentAt;
  @override
  String? get errorMessage;
  @override
  @JsonKey(ignore: true)
  _$$NotificationLogEntryImplCopyWith<_$NotificationLogEntryImpl>
      get copyWith => throw _privateConstructorUsedError;
}

NotificationResponse _$NotificationResponseFromJson(Map<String, dynamic> json) {
  return _NotificationResponse.fromJson(json);
}

/// @nodoc
mixin _$NotificationResponse {
  bool get success => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  int get workOrderId => throw _privateConstructorUsedError;
  List<String> get channels => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $NotificationResponseCopyWith<NotificationResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationResponseCopyWith<$Res> {
  factory $NotificationResponseCopyWith(NotificationResponse value,
          $Res Function(NotificationResponse) then) =
      _$NotificationResponseCopyWithImpl<$Res, NotificationResponse>;
  @useResult
  $Res call(
      {bool success, String message, int workOrderId, List<String> channels});
}

/// @nodoc
class _$NotificationResponseCopyWithImpl<$Res,
        $Val extends NotificationResponse>
    implements $NotificationResponseCopyWith<$Res> {
  _$NotificationResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? workOrderId = null,
    Object? channels = null,
  }) {
    return _then(_value.copyWith(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      channels: null == channels
          ? _value.channels
          : channels // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NotificationResponseImplCopyWith<$Res>
    implements $NotificationResponseCopyWith<$Res> {
  factory _$$NotificationResponseImplCopyWith(_$NotificationResponseImpl value,
          $Res Function(_$NotificationResponseImpl) then) =
      __$$NotificationResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool success, String message, int workOrderId, List<String> channels});
}

/// @nodoc
class __$$NotificationResponseImplCopyWithImpl<$Res>
    extends _$NotificationResponseCopyWithImpl<$Res, _$NotificationResponseImpl>
    implements _$$NotificationResponseImplCopyWith<$Res> {
  __$$NotificationResponseImplCopyWithImpl(_$NotificationResponseImpl _value,
      $Res Function(_$NotificationResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? success = null,
    Object? message = null,
    Object? workOrderId = null,
    Object? channels = null,
  }) {
    return _then(_$NotificationResponseImpl(
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      workOrderId: null == workOrderId
          ? _value.workOrderId
          : workOrderId // ignore: cast_nullable_to_non_nullable
              as int,
      channels: null == channels
          ? _value._channels
          : channels // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$NotificationResponseImpl implements _NotificationResponse {
  const _$NotificationResponseImpl(
      {required this.success,
      required this.message,
      required this.workOrderId,
      final List<String> channels = const []})
      : _channels = channels;

  factory _$NotificationResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$NotificationResponseImplFromJson(json);

  @override
  final bool success;
  @override
  final String message;
  @override
  final int workOrderId;
  final List<String> _channels;
  @override
  @JsonKey()
  List<String> get channels {
    if (_channels is EqualUnmodifiableListView) return _channels;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_channels);
  }

  @override
  String toString() {
    return 'NotificationResponse(success: $success, message: $message, workOrderId: $workOrderId, channels: $channels)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationResponseImpl &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.workOrderId, workOrderId) ||
                other.workOrderId == workOrderId) &&
            const DeepCollectionEquality().equals(other._channels, _channels));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, success, message, workOrderId,
      const DeepCollectionEquality().hash(_channels));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationResponseImplCopyWith<_$NotificationResponseImpl>
      get copyWith =>
          __$$NotificationResponseImplCopyWithImpl<_$NotificationResponseImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NotificationResponseImplToJson(
      this,
    );
  }
}

abstract class _NotificationResponse implements NotificationResponse {
  const factory _NotificationResponse(
      {required final bool success,
      required final String message,
      required final int workOrderId,
      final List<String> channels}) = _$NotificationResponseImpl;

  factory _NotificationResponse.fromJson(Map<String, dynamic> json) =
      _$NotificationResponseImpl.fromJson;

  @override
  bool get success;
  @override
  String get message;
  @override
  int get workOrderId;
  @override
  List<String> get channels;
  @override
  @JsonKey(ignore: true)
  _$$NotificationResponseImplCopyWith<_$NotificationResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}
