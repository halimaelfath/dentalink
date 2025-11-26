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

  // Factory method untuk mengubah JSON dari API menjadi Object Dart
  factory PrescriptionItem.fromJson(Map<String, dynamic> json) {
    return PrescriptionItem(
      // Menggunakan '??' untuk mencegah error jika data null
      itemId: json['item_id'] is int ? json['item_id'] : int.tryParse(json['item_id'].toString()) ?? 0,
      medicationName: json['medication_name'] ?? '',
      dosage: json['dosage'] ?? '',
      frequency: json['frequency'] ?? '',
      duration: json['duration'] ?? '',
    );
  }

  // Method untuk mengubah Object Dart kembali menjadi JSON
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
  final String spesialisasi;
  final String judulResep;
  final String tanggal;
  final String isiResep;
  final String namaPasien;
  final String usiaPasien;
  final String alamatPasien;
  final String tandaTanganDokter;
  final String notes;     // catatan dokter
  final List<PrescriptionItem> items; // list obat

  Resep({
    required this.id,
    required this.namaDokter,
    required this.spesialisasi,
    required this.judulResep,
    required this.tanggal,
    required this.isiResep,
    required this.namaPasien,
    required this.usiaPasien,
    required this.alamatPasien,
    required this.tandaTanganDokter,
    this.notes = '',
    this.items = const [],
  });

  // Factory method untuk mengubah JSON dari API menjadi Object Resep
  factory Resep.fromJson(Map<String, dynamic> json) {
    // Cek apakah data memiliki format dengan items atau tidak
    bool hasItems = json.containsKey('items') && (json['items'] is List) && (json['items'] as List).isNotEmpty;
    bool hasPrescriptionId = json.containsKey('prescription_id');

    List<PrescriptionItem> itemsList = [];
    if (hasItems) {
      var list = json['items'] as List;
      itemsList = list.map((i) => PrescriptionItem.fromJson(i)).toList();
    }

    // Siapkan isi resep - jika format dengan items, maka gabungkan itemnya
    String prescriptionContent = '';
    if (hasItems && itemsList.isNotEmpty) {
      prescriptionContent = itemsList.map((item) =>
        "${item.medicationName} - ${item.dosage} - ${item.frequency} - ${item.duration}"
      ).join('\n');
    } else {
      // Gunakan isi resep dari field yang tersedia
      prescriptionContent = json['notes']?.toString() ??
                           json['isi_resep']?.toString() ??
                           json['prescription_content']?.toString() ??
                           '';
    }

    // Ambil ID resep - coba beberapa kemungkinan nama field
    int prescriptionId = 0;
    if (hasPrescriptionId) {
      prescriptionId = json['prescription_id'] is int
          ? json['prescription_id']
          : int.tryParse(json['prescription_id'].toString()) ?? 0;
    } else {
      prescriptionId = json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0;
    }

    // Ambil tanggal - coba beberapa kemungkinan nama field
    String prescriptionDate = json['issued_at']?.toString() ??
                             json['tanggal']?.toString() ??
                             json['created_at']?.toString() ??
                             json['date']?.toString() ??
                             '';

    // Ambil nama dokter - coba beberapa kemungkinan nama field
    String doctorName = json['doctor_name']?.toString() ??
                       json['nama_dokter']?.toString() ??
                       'Dokter Tidak Dikenal';

    // Ambil nama pasien - coba beberapa kemungkinan nama field
    String patientName = json['patient_name']?.toString() ??
                        json['nama_pasien']?.toString() ??
                        'Pasien Tidak Dikenal';

    return Resep(
      id: prescriptionId,
      namaDokter: doctorName,
      spesialisasi: json['spesialisasi']?.toString() ??
                   json['specialization']?.toString() ??
                   'Dokter Gigi',
      judulResep: json['judul_resep']?.toString() ??
                 json['title']?.toString() ??
                 'Resep No: $prescriptionId',
      tanggal: prescriptionDate,
      isiResep: prescriptionContent,
      namaPasien: patientName,
      usiaPasien: json['usia_pasien']?.toString() ??
                 json['patient_age']?.toString() ??
                 'Tidak Tersedia',
      alamatPasien: json['alamat_pasien']?.toString() ??
                   json['patient_address']?.toString() ??
                   'Tidak Tersedia',
      tandaTanganDokter: json['tanda_tangan_dokter']?.toString() ??
                       json['doctor_signature']?.toString() ??
                       '',
      notes: json['notes']?.toString() ??
             json['isi_resep']?.toString() ??
             prescriptionContent,
      items: itemsList,
    );
  }

  // Method untuk mengubah Object Resep kembali menjadi JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_dokter': namaDokter,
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
      // Mengubah list object obat menjadi list JSON
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}