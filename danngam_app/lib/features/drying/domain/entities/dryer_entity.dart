class DryerEntity {
  final String id;
  final String ownerId;
  final String name;
  final String? description;
  final double? lat;
  final double? lng;
  final String? address;
  final int capacityKg;
  final int pricePerKg;
  final String dryerType;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DryerEntity({
    required this.id,
    required this.ownerId,
    required this.name,
    this.description,
    this.lat,
    this.lng,
    this.address,
    required this.capacityKg,
    required this.pricePerKg,
    required this.dryerType,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 건조 방식 한글 레이블
  String get dryerTypeLabel {
    switch (dryerType) {
      case 'HOT_AIR':
        return '열풍 건조';
      case 'NATURAL':
        return '자연 건조';
      case 'LOW_TEMP':
        return '저온 건조';
      default:
        return dryerType;
    }
  }

  /// 상태 한글 레이블
  String get statusLabel {
    switch (status) {
      case 'AVAILABLE':
        return '이용가능';
      case 'FULLY_BOOKED':
        return '예약마감';
      case 'MAINTENANCE':
        return '정비중';
      default:
        return status;
    }
  }
}
