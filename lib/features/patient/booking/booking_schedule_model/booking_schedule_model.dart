enum BookingStatus { terjadwal, selesai, dibatalkan }

class Booking {
  final int id;
  final String clinicName;
  final String clinicAddress;
  final String imageUrl;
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

  factory Booking.fromJson(Map<String, dynamic> json) {
    BookingStatus mapStatus(String? status) {
      switch (status) {
        case 'cancelled':
          return BookingStatus.dibatalkan;
        case 'completed':
          return BookingStatus.selesai;
        default:
          return BookingStatus.terjadwal;
      }
    }

    final clinic = json['clinic'] ?? {};
    final doctor = json['doctor'] ?? {};
    final schedule = json['schedule'] ?? {};

    return Booking(
      id: json['booking_id'] ?? 0,
      clinicName: clinic['name'] ?? 'Klinik Gigi',
      clinicAddress: clinic['address'] ?? 'Alamat tidak tersedia',
      imageUrl: 'assets/images/Rectangle_64.png',
      date: json['booking_date'] ?? '-',
      time: schedule['start_time'] != null
          ? schedule['start_time'].toString().substring(0, 5)
          : '00:00',
      status: mapStatus(json['status']),
      doctorName: doctor['name'] ?? 'Dokter',
      treatmentPlan: 'Konsultasi Dokter Gigi',
      complaint: json['complaint'] ?? '-',
    );
  }
}