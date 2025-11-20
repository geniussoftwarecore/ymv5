import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  final int? id;
  final String? uuid;
  final String name;
  final String? email;
  final String? phone;
  final String? address;
  final String? city;
  final String? country;
  final String? zipCode;
  final String? idNumber;
  final String? idType;
  final String? companyName;
  final String? companyTaxId;
  final String? website;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Customer({
    this.id,
    this.uuid,
    required this.name,
    this.email,
    this.phone,
    this.address,
    this.city,
    this.country,
    this.zipCode,
    this.idNumber,
    this.idType,
    this.companyName,
    this.companyTaxId,
    this.website,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  Customer copyWith({
    int? id,
    String? uuid,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? city,
    String? country,
    String? zipCode,
    String? idNumber,
    String? idType,
    String? companyName,
    String? companyTaxId,
    String? website,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Customer(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      zipCode: zipCode ?? this.zipCode,
      idNumber: idNumber ?? this.idNumber,
      idType: idType ?? this.idType,
      companyName: companyName ?? this.companyName,
      companyTaxId: companyTaxId ?? this.companyTaxId,
      website: website ?? this.website,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uuid': uuid,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'country': country,
      'zip_code': zipCode,
      'id_number': idNumber,
      'id_type': idType,
      'company_name': companyName,
      'company_tax_id': companyTaxId,
      'website': website,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as int?,
      uuid: json['uuid'] as String?,
      name: json['name'] as String? ?? 'Unknown',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      zipCode: json['zip_code'] as String?,
      idNumber: json['id_number'] as String?,
      idType: json['id_type'] as String?,
      companyName: json['company_name'] as String?,
      companyTaxId: json['company_tax_id'] as String?,
      website: json['website'] as String?,
      status: json['status'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    name,
    email,
    phone,
    address,
    city,
    country,
    zipCode,
    idNumber,
    idType,
    companyName,
    companyTaxId,
    website,
    status,
    createdAt,
    updatedAt,
  ];

  @override
  String toString() =>
      'Customer(id: $id, name: $name, email: $email, phone: $phone)';
}
