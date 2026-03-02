class EquipmentEntity {
  final String id;
  final String supplierId;
  final String name;
  final String category;
  final String? description;
  final double pricePerHour;
  final double? lat;
  final double? lng;
  final double operatingRadiusKm;
  final String status;
  final double averageRating;
  final int reviewCount;
  final List<String> imageUrls;
  final DateTime createdAt;

  const EquipmentEntity({
    required this.id,
    required this.supplierId,
    required this.name,
    required this.category,
    this.description,
    required this.pricePerHour,
    this.lat,
    this.lng,
    required this.operatingRadiusKm,
    required this.status,
    required this.averageRating,
    required this.reviewCount,
    required this.imageUrls,
    required this.createdAt,
  });
}
