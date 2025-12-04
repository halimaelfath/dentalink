class Booking {
  final int bookingId;
  final int queueNumber;
  final String status;

  final String bookingDate;

  final int doctorId;
  final int clinicId;
  final int scheduleId;

  Booking({
    required this.bookingId,
    required this.queueNumber,
    required this.status,
    required this.bookingDate,
    required this.doctorId,
    required this.clinicId,
    required this.scheduleId,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      bookingId: json['booking_id'],
      queueNumber: json['queue_number'],
      status: json['status'],
      bookingDate: json['booking_date'] ?? '',
      doctorId: json['doctor_id'],
      clinicId: json['clinic_id'],
      scheduleId: json['schedule_id'],
    );
  }
}
