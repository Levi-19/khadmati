class WorkerPortfolioImage {
  const WorkerPortfolioImage({
    required this.id,
    required this.portfolioItemId,
    required this.imagePath,
    required this.sortOrder,
    required this.createdAt,
  });

  final String id;
  final String portfolioItemId;
  final String imagePath;
  final int sortOrder;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'portfolioItemId': portfolioItemId,
      'imagePath': imagePath,
      'sortOrder': sortOrder,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WorkerPortfolioImage.fromMap(Map<String, dynamic> map) {
    return WorkerPortfolioImage(
      id: (map['id'] ?? '').toString(),
      portfolioItemId: (map['portfolioItemId'] ?? '').toString(),
      imagePath: (map['imagePath'] ?? '').toString(),
      sortOrder:
          map['sortOrder'] is int
              ? map['sortOrder'] as int
              : int.tryParse((map['sortOrder'] ?? '').toString()) ?? 0,
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
