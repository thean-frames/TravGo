/// Saved traveler / passenger identity stored locally in Hive.
class PassengerModel {
  final String id;
  final String title; // Tn., Ny., Nn.
  final String fullName;
  final String idNumber; // NIK / No. Paspor
  final String birthDate; // YYYY-MM-DD or readable string
  final String nationality;
  final String passengerType; // Dewasa, Anak, Bayi

  const PassengerModel({
    required this.id,
    required this.title,
    required this.fullName,
    required this.idNumber,
    required this.birthDate,
    this.nationality = 'Indonesia',
    this.passengerType = 'Dewasa',
  });

  factory PassengerModel.fromJson(Map<String, dynamic> json) {
    return PassengerModel(
      id: json['id'] as String,
      title: json['title'] as String,
      fullName: json['fullName'] as String,
      idNumber: json['idNumber'] as String,
      birthDate: json['birthDate'] as String,
      nationality: (json['nationality'] as String?) ?? 'Indonesia',
      passengerType: (json['passengerType'] as String?) ?? 'Dewasa',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'fullName': fullName,
        'idNumber': idNumber,
        'birthDate': birthDate,
        'nationality': nationality,
        'passengerType': passengerType,
      };

  PassengerModel copyWith({
    String? id,
    String? title,
    String? fullName,
    String? idNumber,
    String? birthDate,
    String? nationality,
    String? passengerType,
  }) {
    return PassengerModel(
      id: id ?? this.id,
      title: title ?? this.title,
      fullName: fullName ?? this.fullName,
      idNumber: idNumber ?? this.idNumber,
      birthDate: birthDate ?? this.birthDate,
      nationality: nationality ?? this.nationality,
      passengerType: passengerType ?? this.passengerType,
    );
  }

  String get displayName => '$title $fullName';
}

/// Contact person details for a booking.
class ContactInfo {
  final String fullName;
  final String email;
  final String phone;

  const ContactInfo({
    required this.fullName,
    required this.email,
    required this.phone,
  });

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
      };
}

/// Local user profile persisted on device.
class UserProfileModel {
  final String fullName;
  final String email;
  final String phone;
  final String memberTier;
  final bool isDarkMode;

  const UserProfileModel({
    required this.fullName,
    required this.email,
    required this.phone,
    this.memberTier = 'TravGo Priority',
    this.isDarkMode = false,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      fullName: (json['fullName'] as String?) ?? 'Raka Pratama',
      email: (json['email'] as String?) ?? 'raka.pratama@travgo.id',
      phone: (json['phone'] as String?) ?? '081234567890',
      memberTier: (json['memberTier'] as String?) ?? 'TravGo Priority',
      isDarkMode: (json['isDarkMode'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'memberTier': memberTier,
        'isDarkMode': isDarkMode,
      };

  UserProfileModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? memberTier,
    bool? isDarkMode,
  }) {
    return UserProfileModel(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      memberTier: memberTier ?? this.memberTier,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}
