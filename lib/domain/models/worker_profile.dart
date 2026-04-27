class WorkerProfile {
  const WorkerProfile({
    required this.userId,
    required this.bio,
    required this.governorate,
    required this.city,
    this.workGovernorate = '',
    this.workCity = '',
    required this.professions,
    required this.yearsExperience,
    required this.isAvailable,
    required this.isOnline,
    required this.avgRating,
    required this.completedOrdersCount,
    required this.activatedByAdmin,
    required this.createdAt,
    required this.updatedAt,
  });

  final String userId;
  final String bio;
  final String governorate;
  final String city;
  final String workGovernorate;
  final String workCity;
  final List<String> professions;
  final int yearsExperience;
  final bool isAvailable;
  final bool isOnline;
  final double avgRating;
  final int completedOrdersCount;
  final bool activatedByAdmin;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'bio': bio,
      'governorate': governorate,
      'city': city,
      'workGovernorate': workGovernorate,
      'workCity': workCity,
      'professions': professions,
      'yearsExperience': yearsExperience,
      'isAvailable': isAvailable,
      'isOnline': isOnline,
      'avgRating': avgRating,
      'completedOrdersCount': completedOrdersCount,
      'activatedByAdmin': activatedByAdmin,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory WorkerProfile.fromMap(Map<String, dynamic> map) {
    double asDouble(dynamic value) {
      if (value is double) return value;
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    int asInt(dynamic value) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '') ?? 0;
    }

    List<String> asStringList(dynamic value) {
      if (value is List) return value.map((e) => e.toString()).toList();
      return const <String>[];
    }

    return WorkerProfile(
      userId: (map['userId'] ?? '').toString(),
      bio: (map['bio'] ?? '').toString(),
      governorate: (map['governorate'] ?? '').toString(),
      city: (map['city'] ?? '').toString(),
      workGovernorate:
          (map['workGovernorate'] ?? map['governorate'] ?? '').toString(),
      workCity: (map['workCity'] ?? map['city'] ?? '').toString(),
      professions: asStringList(map['professions']),
      yearsExperience: asInt(map['yearsExperience']),
      isAvailable: map['isAvailable'] == true,
      isOnline: map['isOnline'] == true,
      avgRating: asDouble(map['avgRating']),
      completedOrdersCount: asInt(map['completedOrdersCount']),
      activatedByAdmin: map['activatedByAdmin'] == true,
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse((map['updatedAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  WorkerProfile copyWith({
    String? userId,
    String? bio,
    String? governorate,
    String? city,
    String? workGovernorate,
    String? workCity,
    List<String>? professions,
    int? yearsExperience,
    bool? isAvailable,
    bool? isOnline,
    double? avgRating,
    int? completedOrdersCount,
    bool? activatedByAdmin,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WorkerProfile(
      userId: userId ?? this.userId,
      bio: bio ?? this.bio,
      governorate: governorate ?? this.governorate,
      city: city ?? this.city,
      workGovernorate: workGovernorate ?? this.workGovernorate,
      workCity: workCity ?? this.workCity,
      professions: professions ?? this.professions,
      yearsExperience: yearsExperience ?? this.yearsExperience,
      isAvailable: isAvailable ?? this.isAvailable,
      isOnline: isOnline ?? this.isOnline,
      avgRating: avgRating ?? this.avgRating,
      completedOrdersCount: completedOrdersCount ?? this.completedOrdersCount,
      activatedByAdmin: activatedByAdmin ?? this.activatedByAdmin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
