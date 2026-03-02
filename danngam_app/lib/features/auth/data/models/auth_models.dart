class TokenPairModel {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;

  const TokenPairModel({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
  });

  factory TokenPairModel.fromJson(Map<String, dynamic> json) {
    return TokenPairModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      tokenType: json['token_type'] as String? ?? 'bearer',
      expiresIn: json['expires_in'] as int? ?? 900,
    );
  }
}

class UserModel {
  final String id;
  final String phone;
  final String name;
  final String role;
  final String? profileImageUrl;
  final double rating;
  final String? bio;
  final String? address;

  const UserModel({
    required this.id,
    required this.phone,
    required this.name,
    required this.role,
    this.profileImageUrl,
    required this.rating,
    this.bio,
    this.address,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      phone: json['phone'] as String,
      name: json['name'] as String,
      role: json['role'] as String? ?? 'FARMER',
      profileImageUrl: json['profile_image_url'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      bio: json['bio'] as String?,
      address: json['address'] as String?,
    );
  }
}
