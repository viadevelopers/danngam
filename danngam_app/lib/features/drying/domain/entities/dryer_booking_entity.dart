class DryerBookingEntity {
  final String id;
  final String dryerId;
  final String farmerId;
  final int quantityKg;
  final String scheduledDate;
  final String status;
  final int? inputKg;
  final int? outputKg;
  final double? moistureBefore;
  final double? moistureAfter;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DryerBookingEntity({
    required this.id,
    required this.dryerId,
    required this.farmerId,
    required this.quantityKg,
    required this.scheduledDate,
    required this.status,
    this.inputKg,
    this.outputKg,
    this.moistureBefore,
    this.moistureAfter,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 상태 한글 레이블
  String get statusLabel {
    switch (status) {
      case 'PENDING':
        return '대기중';
      case 'CONFIRMED':
        return '확인됨';
      case 'DRYING':
        return '건조중';
      case 'COMPLETED':
        return '완료';
      case 'CANCELLED':
        return '취소';
      default:
        return status;
    }
  }
}
