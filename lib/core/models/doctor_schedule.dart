class DoctorSchedule {
  final int scheduleId;
  final int doctorId;
  final String doctorName;
  final String? doctorPhoto;
  final String? specialization;

  final int clinicId;
  final String clinicName;

  final int dayOfWeek;
  final String dayName;
  final String startTime;
  final String endTime;
  final int maxBooking;
  final int totalBooking;
  final int remainingQuota;
  final String status;

  DoctorSchedule({
    required this.scheduleId,
    required this.doctorId,
    required this.doctorName,
    this.doctorPhoto,
    this.specialization,
    required this.clinicId,
    required this.clinicName,
    required this.dayOfWeek,
    required this.dayName,
    required this.startTime,
    required this.endTime,
    required this.maxBooking,
    required this.totalBooking,
    required this.remainingQuota,
    required this.status,
  });

  factory DoctorSchedule.fromJson(Map<String, dynamic> json) {
    return DoctorSchedule(
      scheduleId: json['schedule_id'],
      doctorId: json['doctor_id'],
      doctorName: json['doctor_name'],
      doctorPhoto: json['doctor_photo'],
      specialization: json['specialization'],
      clinicId: json['clinic_id'],
      clinicName: json['clinic_name'],
      dayOfWeek: json['day_of_week'],
      dayName: json['day_name'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      maxBooking: json['max_booking'],
      totalBooking: json['total_booking'],
      remainingQuota: json['remaining_quota'],
      status: json['status'],
    );
  }
}
