class JobApplyEntity {
  final String id;
  final String jobId;
  final String partnerId;
  final String? message;
  final int? proposedPrice;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const JobApplyEntity({
    required this.id,
    required this.jobId,
    required this.partnerId,
    this.message,
    this.proposedPrice,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 상태 한글 레이블
  String get statusLabel {
    switch (status) {
      case 'PENDING':
        return '대기중';
      case 'ACCEPTED':
        return '수락';
      case 'REJECTED':
        return '거절';
      default:
        return status;
    }
  }
}
