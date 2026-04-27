class WorkerService {
  const WorkerService({
    required this.id,
    required this.workerUserId,
    required this.serviceId,
    required this.createdAt,
  });

  final String id;
  final String workerUserId;
  final String serviceId;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'workerUserId': workerUserId,
      'serviceId': serviceId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WorkerService.fromMap(Map<String, dynamic> map) {
    return WorkerService(
      id: (map['id'] ?? '').toString(),
      workerUserId: (map['workerUserId'] ?? '').toString(),
      serviceId: (map['serviceId'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
