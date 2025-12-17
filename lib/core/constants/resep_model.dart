class PrescriptionItem {
  final int itemId;
  final String medicationName;
  final String dosage;
  final String frequency;
  final String duration;

  PrescriptionItem({
    required this.itemId,
    required this.medicationName,
    required this.dosage,
    required this.frequency,
    required this.duration,
  });

  factory PrescriptionItem.fromJson(Map<String, dynamic> json) {
    return PrescriptionItem(
      itemId: json['item_id'] is int ? json['item_id'] : int.tryParse(json['item_id'].toString()) ?? 0,
      medicationName: json['medication_name'] ?? '',
      dosage: json['dosage'] ?? '',
      frequency: json['frequency'] ?? '',
      duration: json['duration'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'medication_name': medicationName,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
    };
  }
}

class Resep {
  final int id;
  final String namaDokter;
  final String? fotoDokter; // <--- BARU: Variabel Foto
  final String spesialisasi;
  final String judulResep;
  final String tanggal;
  final String isiResep;
  final String namaPasien;
  final String usiaPasien;
  final String alamatPasien;
  final String tandaTanganDokter;
  final String? notes;
  final List<PrescriptionItem> items;
  final String? namaKlinik; // <--- BARU: Nama klinik tempat dokter bekerja
  final String? alamatKlinik; // <--- BARU: Alamat klinik tempat dokter bekerja
  final String? teleponKlinik; // <--- BARU: Telepon klinik tempat dokter bekerja

  Resep({
    required this.id,
    required this.namaDokter,
    this.fotoDokter, // <--- BARU: Constructor
    required this.spesialisasi,
    required this.judulResep,
    required this.tanggal,
    required this.isiResep,
    required this.namaPasien,
    required this.usiaPasien,
    required this.alamatPasien,
    required this.tandaTanganDokter,
    this.notes,
    this.items = const [],
    this.namaKlinik, // <--- BARU: Constructor
    this.alamatKlinik, // <--- BARU: Constructor
    this.teleponKlinik, // <--- BARU: Constructor
  });

  factory Resep.fromJson(Map<String, dynamic> json) {
    bool hasItems = json.containsKey('items') && (json['items'] is List) && (json['items'] as List).isNotEmpty;

    List<PrescriptionItem> itemsList = [];
    if (hasItems) {
      var list = json['items'] as List;
      itemsList = list.map((i) => PrescriptionItem.fromJson(i)).toList();
    }

    String prescriptionContent = json['isi_resep']?.toString() ??
        json['notes']?.toString() ??
        '';

    int prescriptionId = json['id'] is int
        ? json['id']
        : int.tryParse(json['id'].toString()) ?? 0;

    String prescriptionDate = json['tanggal']?.toString() ??
        json['issued_at']?.toString() ??
        '';

    String doctorName = json['nama_dokter']?.toString() ??
        json['doctor_name']?.toString() ??
        'Dokter Tidak Diketahui';

    String patientName = json['nama_pasien']?.toString() ??
        json['patient_name']?.toString() ??
        'Pasien Tidak Diketahui';

    return Resep(
      id: prescriptionId,
      namaDokter: doctorName,
      // <--- BARU: Mapping dari JSON Laravel
      fotoDokter: json['foto_dokter']?.toString(),

      spesialisasi: json['spesialisasi']?.toString() ??
          json['specialization']?.toString() ??
          '-',
      judulResep: json['judul_resep']?.toString() ??
          json['title']?.toString() ??
          'Resep #' + prescriptionId.toString(),
      tanggal: prescriptionDate,
      isiResep: prescriptionContent,
      namaPasien: patientName,
      usiaPasien: json['usia_pasien']?.toString() ??
          json['patient_age']?.toString() ??
          '-',
      alamatPasien: json['alamat_pasien']?.toString() ??
          json['patient_address']?.toString() ??
          '-',
      tandaTanganDokter: json['tanda_tangan_dokter']?.toString() ??
          json['doctor_signature']?.toString() ??
          '',
      notes: json['notes']?.toString(),
      items: itemsList,
      // <--- BARU: Mapping data klinik dari JSON
      namaKlinik: json['clinic_name']?.toString() ??
          json['nama_klinik']?.toString() ??
          json['clinic']?['name']?.toString() ??
          json['clinic']?['nama']?.toString(),
      alamatKlinik: json['clinic_address']?.toString() ??
          json['alamat_klinik']?.toString() ??
          json['clinic']?['address']?.toString() ??
          json['clinic']?['alamat']?.toString(),
      teleponKlinik: json['clinic_phone']?.toString() ??
          json['telepon_klinik']?.toString() ??
          json['clinic']?['phone']?.toString() ??
          json['clinic']?['telepon']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_dokter': namaDokter,
      'foto_dokter': fotoDokter, // <--- BARU: Simpan balik ke JSON
      'spesialisasi': spesialisasi,
      'judul_resep': judulResep,
      'tanggal': tanggal,
      'isi_resep': isiResep,
      'nama_pasien': namaPasien,
      'usia_pasien': usiaPasien,
      'alamat_pasien': alamatPasien,
      'tanda_tangan_dokter': tandaTanganDokter,
      'prescription_id': id,
      'doctor_name': namaDokter,
      'patient_name': namaPasien,
      'issued_at': tanggal,
      'notes': notes,
      'items': items.map((item) => item.toJson()).toList(),
      // <--- BARU: Simpan data klinik ke JSON
      'clinic_name': namaKlinik,
      'clinic_address': alamatKlinik,
      'clinic_phone': teleponKlinik,
      'nama_klinik': namaKlinik,
      'alamat_klinik': alamatKlinik,
      'telepon_klinik': teleponKlinik,
    };
  }
}