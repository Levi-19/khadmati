class WorkerArea {
  const WorkerArea({
    required this.id,
    required this.workerUserId,
    required this.governorate,
    this.city,
    required this.createdAt,
  });

  final String id;
  final String workerUserId;
  final String governorate;
  final String? city;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'workerUserId': workerUserId,
      'governorate': governorate,
      'city': city,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WorkerArea.fromMap(Map<String, dynamic> map) {
    return WorkerArea(
      id: (map['id'] ?? '').toString(),
      workerUserId: (map['workerUserId'] ?? '').toString(),
      governorate: (map['governorate'] ?? '').toString(),
      city: map['city']?.toString(),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
