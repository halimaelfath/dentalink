class ClinicInfo {
  final String id;
  final String name;
  final String address;
  final String phone;
  final String? logo;
  final String? image;

  ClinicInfo({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    this.logo,
    this.image,
  });

  factory ClinicInfo.fromJson(Map<String, dynamic> json) {
    return ClinicInfo(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? json['clinic_name'] ?? 'Klinik Gigi DentaLink',
      address: json['address'] ?? json['clinic_address'] ?? 'Alamat Klinik Tidak Tersedia',
      phone: json['phone'] ?? json['clinic_phone'] ?? json['telephone'] ?? 'Nomor Telepon Tidak Tersedia',
      logo: json['logo']?.toString(),
      image: json['image']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'logo': logo,
      'image': image,
    };
  }
}