class Clinic {
  final int clinicId;
  final String? name;
  final String? address;
  final String? phone;
  final double? latitude;
  final double? longitude;

  Clinic({
    required this.clinicId,
    this.name,
    this.address,
    this.phone,
    this.latitude,
    this.longitude,
  });

  factory Clinic.fromJson(Map<String, dynamic> json) {
    try {
      // Handle clinic_id dengan berbagai kemungkinan nama field
      int? id;
      if (json.containsKey('clinic_id')) {
        id = json['clinic_id'] is int
            ? json['clinic_id']
            : int.tryParse(json['clinic_id'].toString());
      } else if (json.containsKey('id')) {
        id = json['id'] is int
            ? json['id']
            : int.tryParse(json['id'].toString());
      }

      if (id == null) {
        throw Exception(
          'clinic_id atau id tidak ditemukan atau tidak valid. Keys: ${json.keys.toList()}',
        );
      }

      // Handle name dengan berbagai kemungkinan
      String? nama;
      if (json.containsKey('name')) {
        nama = json['name']?.toString();
      } else if (json.containsKey('nama')) {
        nama = json['nama']?.toString();
      } else if (json.containsKey('clinic_name')) {
        nama = json['clinic_name']?.toString();
      }

      if (nama == null || nama.isEmpty) {
        nama = 'Klinik'; // Default value
      }

      // Handle address
      String? alamat;
      if (json.containsKey('address')) {
        alamat = json['address']?.toString();
      } else if (json.containsKey('alamat')) {
        alamat = json['alamat']?.toString();
      }

      // Handle phone
      String? phone;
      if (json.containsKey('phone')) {
        phone = json['phone']?.toString();
      } else if (json.containsKey('phone_number')) {
        phone = json['phone_number']?.toString();
      } else if (json.containsKey('no_telepon')) {
        phone = json['no_telepon']?.toString();
      } else if (json.containsKey('telepon')) {
        phone = json['telepon']?.toString();
      }

      // Handle latitude
      double? lat;
      if (json.containsKey('latitude') && json['latitude'] != null) {
        if (json['latitude'] is num) {
          lat = (json['latitude'] as num).toDouble();
        } else if (json['latitude'] is String) {
          lat = double.tryParse(json['latitude']);
        }
      }

      // Handle longitude
      double? lng;
      if (json.containsKey('longitude') && json['longitude'] != null) {
        if (json['longitude'] is num) {
          lng = (json['longitude'] as num).toDouble();
        } else if (json['longitude'] is String) {
          lng = double.tryParse(json['longitude']);
        }
      }

      return Clinic(
        clinicId: id,
        name: nama,
        address: alamat,
        phone: phone,
        latitude: lat,
        longitude: lng,
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'clinic_id': clinicId,
      'name': name,
      'address': address,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
