enum BookingStatus { terjadwal, selesai, dibatalkan }

class Booking {
  final int id;
  final String clinicName;
  final String clinicAddress;
  final String imageUrl; // Foto klinik/dokter
  final String date;
  final String time;
  final BookingStatus status;
  final String doctorName;
  final String treatmentPlan;
  final String complaint;

  Booking({
    required this.id,
    required this.clinicName,
    required this.clinicAddress,
    required this.imageUrl,
    required this.date,
    required this.time,
    required this.status,
    required this.doctorName,
    required this.treatmentPlan,
    required this.complaint,
  });

  // Factory untuk convert JSON dari Backend ke Object Flutter
  factory Booking.fromJson(Map<String, dynamic> json) {
    // 1. Helper mapping status DB -> Enum Flutter
    BookingStatus mapStatus(String? status) {
      switch (status) {
        case 'cancelled':
          return BookingStatus.dibatalkan;
        case 'completed':
          return BookingStatus.selesai;
        default:
          return BookingStatus.terjadwal; // 'booked' & 'on_service'
      }
    }

    // 2. Ambil data Relasi (Pastikan Backend kirim data ini)
    final clinic = json['clinic'] ?? {};
    final doctor = json['doctor'] ?? {};
    final schedule = json['schedule'] ?? {}; // Sesuaikan key dgn backend

    return Booking(
      id: json['booking_id'] ?? 0,
      clinicName: clinic['name'] ?? 'Klinik Gigi',
      clinicAddress: clinic['address'] ?? 'Alamat tidak tersedia',
      imageUrl: 'assets/images/Rectangle_64.png', // Nanti ganti network image
      date: json['booking_date'] ?? '-',
      time: schedule['start_time'] != null
          ? schedule['start_time'].toString().substring(0, 5) // Ambil 09:00
          : '00:00',
      status: mapStatus(json['status']),
      doctorName: doctor['name'] ?? 'Dokter',
      treatmentPlan: 'Konsultasi Dokter Gigi', // Default (krn blm ada di DB)
      complaint: json['complaint'] ?? '-',
    );
  }
}