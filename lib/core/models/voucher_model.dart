import 'dart:convert';

class Voucher {
  final int voucherId;           // Sesuai dengan struktur database
  final String type;             // enum: ['discount', 'cashback']
  final String title;            // string
  final String valueFormat;      // enum: ['fixed', 'percentage']
  final int value;               // unsigned integer
  final int pointsRequired;      // sesuai dengan database
  final int? expirationDays;     // jumlah hari, nullable
  final bool isActive;           // boolean
  final String? description;     // properti tambahan untuk UI, bisa null
  final String? backgroundColorHex; // properti tambahan untuk UI, bisa null
  final String? code;

  Voucher({
    required this.voucherId,
    required this.type,
    required this.title,
    required this.valueFormat,
    required this.value,
    required this.pointsRequired,
    this.expirationDays,
    required this.isActive,
    this.description,
    this.backgroundColorHex,
    this.code,
  });

  factory Voucher.fromJson(Map<String, dynamic> json) {
    return Voucher(
      voucherId: json['voucher_id'] ?? json['id'] ?? 0,
      type: json['type'] ?? '',                         // discount, cashback
      title: json['title'] ?? '',                       // nama voucher
      valueFormat: json['value_format'] ?? '',           // fixed, percentage
      value: json['value']?.toInt() ?? 0,                // nominal
      pointsRequired: json['points_required']?.toInt() ?? 0, // jumlah poin yang dibutuhkan
      expirationDays: json['expiration_days']?.toInt(), // jumlah hari kadaluarsa
      isActive: json['is_active'] ?? json['isActive'] ?? true, // status aktif
      description: json['description'],                 // bisa null
      backgroundColorHex: json['background_color_hex'] ?? json['backgroundColorHex'], // bisa null
      code: json['code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'voucher_id': voucherId,
      'type': type,
      'title': title,
      'value_format': valueFormat,
      'value': value,
      'points_required': pointsRequired,
      'expiration_days': expirationDays,
      'is_active': isActive,
      'description': description,
      'background_color_hex': backgroundColorHex,
    };
  }

  // Konversi ke String
  @override
  String toString() {
    return jsonEncode(toJson());
  }

  // Copy with
  Voucher copyWith({
    int? voucherId,
    String? type,
    String? title,
    String? valueFormat,
    int? value,
    int? pointsRequired,
    int? expirationDays,
    bool? isActive,
    String? description,
    String? backgroundColorHex,
  }) {
    return Voucher(
      voucherId: voucherId ?? this.voucherId,
      type: type ?? this.type,
      title: title ?? this.title,
      valueFormat: valueFormat ?? this.valueFormat,
      value: value ?? this.value,
      pointsRequired: pointsRequired ?? this.pointsRequired,
      expirationDays: expirationDays ?? this.expirationDays,
      isActive: isActive ?? this.isActive,
      description: description ?? this.description,
      backgroundColorHex: backgroundColorHex ?? this.backgroundColorHex,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Voucher &&
        other.voucherId == voucherId &&
        other.type == type &&
        other.title == title &&
        other.valueFormat == valueFormat &&
        other.value == value &&
        other.pointsRequired == pointsRequired &&
        other.expirationDays == expirationDays &&
        other.isActive == isActive &&
        other.description == description &&
        other.backgroundColorHex == backgroundColorHex;
  }

  @override
  int get hashCode {
    return Object.hash(
      voucherId,
      type,
      title,
      valueFormat,
      value,
      pointsRequired,
      expirationDays,
      isActive,
      description,
      backgroundColorHex,
    );
  }
}