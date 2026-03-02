import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_entity.freezed.dart';

enum UserRole { farmer, partner, both }

@freezed
class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String id,
    required String phone,
    required String name,
    @Default(UserRole.farmer) UserRole role,
    String? profileImageUrl,
    @Default(0.0) double rating,
    String? bio,
    String? address,
  }) = _UserEntity;
}
