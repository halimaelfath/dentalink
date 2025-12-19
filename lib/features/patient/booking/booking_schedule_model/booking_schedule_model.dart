enum BookingStatus { terjadwal, selesai, dibatalkan }

class Booking {
  final int id;
  final String clinicName;
  final String clinicAddress;
  final double clinicLatitude;
  final double clinicLongitude;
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
    required this.clinicLatitude,
    required this.clinicLongitude,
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
    final services = json['services'] ?? {};

    return Booking(
      id: json['booking_id'] ?? 0,
      clinicName: clinic['name'] ?? 'Klinik Gigi',
      clinicAddress: clinic['address'] ?? 'Alamat tidak tersedia',
      clinicLatitude: double.tryParse(clinic['latitude'] ?? '0.0') ?? 0.0,
      clinicLongitude: double.tryParse(clinic['longitude'] ?? '0.0') ?? 0.0,
      date: json['booking_date'] ?? '-',
      time: schedule['start_time'] != null
          ? schedule['start_time'].toString().substring(0, 5)
          : '00:00',
      status: mapStatus(json['status']),
      doctorName: doctor['name'] ?? 'Dokter',
      treatmentPlan: services[0]['name'] ?? 'Layanan tidak tersedia',
      complaint: json['complaint'] ?? '-',
    );
  }
}
