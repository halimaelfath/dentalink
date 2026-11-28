class DoctorBooking {
  final int bookingId;
  final int queueNumber;
  final String bookingDate;
  final String? startTime;
  final String? status;


  // Patient info (for list view - simplified)
  final String? patientName;
  final String? patientPhoto;

  // Patient info (for detail view - full)
  final DoctorBookingPatient? patient;

  // Services (array of strings for list, objects for detail)
  final List<String>? services;
  final List<DoctorBookingService>? serviceObjects;

  // Complaint
  final String? complaint;

  final String? clinicName;
  final String? createdAt;

  DoctorBooking({
    required this.bookingId,
    required this.queueNumber,
    required this.bookingDate,
    this.startTime,
    this.status,
    this.patientName,
    this.patientPhoto,
    this.patient,
    this.services,
    this.serviceObjects,
    this.complaint,
    this.clinicName,
    this.createdAt,
  });

  // Factory for list response (simplified patient info)
  factory DoctorBooking.fromListJson(Map<String, dynamic> json) {
    DoctorBookingPatient? patient;
    if (json['patient'] != null) {
      final patientData = json['patient'];
      final userData = patientData['user'];

      if (userData != null) {
        patient = DoctorBookingPatient(
          user: DoctorBookingUser(
            fullName: userData['full_name'] ?? '',
            gender: patientData['gender'] ?? '',
            birthDate: patientData['birth_date'] ?? '',
            phone: userData['phone'] ?? '',
          ),
        );
      }
    }

    return DoctorBooking(
      bookingId: json['booking_id'],
      queueNumber: json['queue_number'],
      bookingDate: json['booking_date'],
      startTime: json['start_time'],
      status: json['status'],
      patientName: json['patient_name'],
      patientPhoto: json['patient_photo'],
      clinicName: json['clinic_name'] ?? 'Klinik Dentalink', 
      createdAt: json['created_at'],
      patient: patient,
      services: json['services'] != null
          ? List<String>.from(json['services'])
          : null,
      complaint: json['complaint'],
    );
  }

  // Factory for detail response (full patient info)
  factory DoctorBooking.fromDetailJson(Map<String, dynamic> json) {
    // Handle the Laravel model structure where patient info is split between patient and user
    DoctorBookingPatient? patient;
    if (json['patient'] != null) {
      final patientData = json['patient'];
      final userData = patientData['user'];

      if (userData != null) {
        patient = DoctorBookingPatient(
          user: DoctorBookingUser(
            fullName: userData['full_name'] ?? '',
            gender: patientData['gender'] ?? '',
            birthDate: patientData['birth_date'] ?? '',
            phone: userData['phone'] ?? '',
          ),
        );
      }
    }

    return DoctorBooking(
      bookingId: json['booking_id'] ?? 0,
      queueNumber: json['queue_number'] ?? 0,
      bookingDate: json['booking_date'] ?? '',
      startTime: json['start_time'],
      status: json['status'],
      complaint: json['complaint'],
      patient: patient,
      serviceObjects: json['services'] != null
          ? (json['services'] as List)
                .map((service) => DoctorBookingService.fromJson(service))
                .toList()
          : null,
    );
  }
}

class DoctorBookingPatient {
  final DoctorBookingUser user;

  DoctorBookingPatient({required this.user});

  factory DoctorBookingPatient.fromJson(Map<String, dynamic> json) {
    return DoctorBookingPatient(user: DoctorBookingUser.fromJson(json['user']));
  }
}

class DoctorBookingUser {
  final String fullName;
  final String gender;
  final String birthDate;
  final String phone;

  DoctorBookingUser({
    required this.fullName,
    required this.gender,
    required this.birthDate,
    required this.phone,
  });

  factory DoctorBookingUser.fromJson(Map<String, dynamic> json) {
    return DoctorBookingUser(
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      gender: json['gender'] ?? '',
      birthDate: json['birth_date'] ?? json['birthDate'] ?? '',
      phone: json['phone'] ?? '',
    );
  }

  // Calculate age from birth date
  int get age {
    final birthDateParsed = DateTime.parse(birthDate);
    final now = DateTime.now();
    int age = now.year - birthDateParsed.year;
    if (now.month < birthDateParsed.month ||
        (now.month == birthDateParsed.month && now.day < birthDateParsed.day)) {
      age--;
    }
    return age;
  }

  String get formattedBirthDate {
    final date = DateTime.parse(birthDate);
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class DoctorBookingService {
  final String name;

  DoctorBookingService({required this.name});

  factory DoctorBookingService.fromJson(Map<String, dynamic> json) {
    return DoctorBookingService(name: json['name'] ?? '');
  }
}
