class Schedule {
  final String time; // Contoh: "14:00 - 16:00"
  final String clinic; // Contoh: "Klinik Revan"
  final String day; // Contoh: "Senin", "Selasa", dll

  Schedule({
    required this.time,
    required this.clinic,
    this.day = '',
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      time: json['time'] ?? json['schedule_time'] ?? json['jam_praktek'] ?? '${json['start_time']} - ${json['end_time']}', // Handle different possible time formats
      clinic: json['clinic'] ?? json['clinic_name'] ?? json['nama_klinik'] ?? json['clinic_name'] ?? '',
      day: json['day'] ?? json['day_name'] ?? json['hari'] ?? json['day_of_week'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'clinic': clinic,
      'day': day,
    };
  }
}