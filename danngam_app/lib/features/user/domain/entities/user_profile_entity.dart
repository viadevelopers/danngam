class UserProfileEntity {
  final String id;
  final String phone;
  final String name;
  final String? bio;
  final String? address;
  final String? profileImageUrl;
  final double rating;
  final int reviewCount;
  final String role;
  final int farmlandCount;
  final int equipmentCount;

  const UserProfileEntity({
    required this.id,
    required this.phone,
    required this.name,
    this.bio,
    this.address,
    this.profileImageUrl,
    required this.rating,
    required this.reviewCount,
    required this.role,
    required this.farmlandCount,
    required this.equipmentCount,
  });
}
