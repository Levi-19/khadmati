class ClientProfile {
  const ClientProfile({
    required this.userId,
    this.defaultGovernorate,
    this.defaultCity,
    this.defaultAddress,
    required this.createdAt,
    required this.updatedAt,
  });

  final String userId;
  final String? defaultGovernorate;
  final String? defaultCity;
  final String? defaultAddress;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'defaultGovernorate': defaultGovernorate,
      'defaultCity': defaultCity,
      'defaultAddress': defaultAddress,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ClientProfile.fromMap(Map<String, dynamic> map) {
    return ClientProfile(
      userId: (map['userId'] ?? '').toString(),
      defaultGovernorate: map['defaultGovernorate']?.toString(),
      defaultCity: map['defaultCity']?.toString(),
      defaultAddress: map['defaultAddress']?.toString(),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse((map['updatedAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
