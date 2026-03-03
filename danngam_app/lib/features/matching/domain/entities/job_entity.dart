class JobEntity {
  final String id;
  final String userId;
  final String category;
  final String? subcategory;
  final String title;
  final String? description;
  final double? lat;
  final double? lng;
  final String? address;
  final int? budget;
  final String status;
  final String? scheduledDate;
  final String? scheduledTime;
  final String? matchedPartnerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const JobEntity({
    required this.id,
    required this.userId,
    required this.category,
    this.subcategory,
    required this.title,
    this.description,
    this.lat,
    this.lng,
    this.address,
    this.budget,
    required this.status,
    this.scheduledDate,
    this.scheduledTime,
    this.matchedPartnerId,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 카테고리 한글 레이블
  String get categoryLabel {
    switch (category) {
      case 'TILLAGE':
        return '경운/정지';
      case 'HARVESTING':
        return '수확';
      case 'SPRAYING':
        return '방제';
      case 'DRYING':
        return '건조';
      case 'TRANSPORTATION':
        return '운반';
      case 'CROP_MANAGEMENT':
        return '작물관리';
      default:
        return category;
    }
  }

  /// 상태 한글 레이블
  String get statusLabel {
    switch (status) {
      case 'OPEN':
        return '모집중';
      case 'MATCHED':
        return '매칭완료';
      case 'IN_PROGRESS':
        return '진행중';
      case 'DONE':
        return '완료';
      case 'CANCELLED':
        return '취소';
      default:
        return status;
    }
  }
}
