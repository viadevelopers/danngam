class FarmlandEntity {
  final String id;
  final String userId;
  final String name;
  final String address;
  final double? lat;
  final double? lng;
  final double areaPyeong;
  final String cropType;
  final String? memo;
  final DateTime createdAt;

  const FarmlandEntity({
    required this.id,
    required this.userId,
    required this.name,
    required this.address,
    this.lat,
    this.lng,
    required this.areaPyeong,
    required this.cropType,
    this.memo,
    required this.createdAt,
  });
}
