class UserProfileData {
  final String fullName;
  final String email;
  final String dateOfBirth;
  final String gender;
  final String phoneNumber;
  final String? profileImageUrl;

  UserProfileData({
    required this.fullName,
    required this.email,
    required this.dateOfBirth,
    required this.gender,
    required this.phoneNumber,
    this.profileImageUrl,
  });

  // Metode untuk membuat salinan data (membantu saat edit)
  UserProfileData copyWith({
    String? fullName,
    String? email,
    String? dateOfBirth,
    String? gender,
    String? phoneNumber,
    String? profileImageUrl,
  }) {
    return UserProfileData(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }
}
