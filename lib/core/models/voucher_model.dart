import 'dart:convert';
import 'package:intl/intl.dart';

class Voucher {
  final int voucherId;           // Sesuai dengan struktur database
  final String type;             // enum: ['discount', 'cashback']
  final String title;            // string
  final String valueFormat;      // enum: ['fixed', 'percentage']
  final int value;               // unsigned integer
  final int pointsRequired;      // sesuai dengan database
  final int? expirationDays;     // jumlah hari, nullable
  final String? expiresAt;           // tanggal kedaluarsa, nullable
  final bool isExpired;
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
    this.expiresAt,
    this.isExpired = false,
    required this.isActive,
    this.description,
    this.backgroundColorHex,
    this.code,
  });

  factory Voucher.fromJson(Map<String, dynamic> json) {
    bool isUserVoucher = json.containsKey('voucher') && json['voucher'] != null;
    final data = isUserVoucher ? json['voucher'] : json;

    return Voucher(
      voucherId: data['voucher_id'] ?? data['id'] ?? 0,
      type: data['type'] ?? '',
      title: data['title'] ?? '',
      valueFormat: data['value_format'] ?? '',
      value: data['value']?.toInt() ?? 0,
      pointsRequired: data['points_required']?.toInt() ?? 0,
      expirationDays: data['expiration_days']?.toInt(),
      // 1. Jika ini voucher milik user, 'expires_at' ada di root JSON (tabel patient_vouchers).
      // 2. Jika ini voucher marketplace, 'expires_at' biasanya null atau ada di root (tabel vouchers - walau jarang dipakai).
      expiresAt: isUserVoucher ? json['expires_at'] : data['expires_at'],
      isExpired: isUserVoucher ? (json['is_expired'] ?? false) : false,
      isActive: data['is_active'] ?? data['isActive'] ?? true,
      description: data['description'],
      backgroundColorHex: data['background_color_hex'] ?? data['backgroundColorHex'],
      code: isUserVoucher ? json['code'] : data['code'],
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
      'expires_at': expiresAt,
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
    String? expiresAt,
    bool? isExpired,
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
      expiresAt: expiresAt ?? this.expiresAt,
      isExpired: isExpired ?? this.isExpired,
      isActive: isActive ?? this.isActive,
      description: description ?? this.description,
      backgroundColorHex: backgroundColorHex ?? this.backgroundColorHex,
    );
  }

  String get formattedExpiryDate {
    if (expiresAt == null) return 'Selamanya';
    try {
      // Parse string ISO (contoh: 2025-12-20T10:00:00.000000Z)
      DateTime date = DateTime.parse(expiresAt!);
      // Format ke Indonesia (Butuh package intl)
      return DateFormat('d MMM yyyy', 'id_ID').format(date); 
    } catch (e) {
      return expiresAt!; // Kembalikan string asli jika gagal parse
    }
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
        other.expiresAt == expiresAt &&
        other.isExpired == isExpired &&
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
      expiresAt,
      isExpired,
      isActive,
      description,
      backgroundColorHex,
    );
  }
}