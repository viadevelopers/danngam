import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<String?> sendOtp(String phone);
  Future<void> verifyOtp(String phone, String code);
  Future<UserEntity> register({
    required String phone,
    required String name,
    required UserRole role,
    String? password,
  });
  Future<UserEntity> login({required String phone, required String password});
  Future<String> refreshToken(String refreshToken);
  Future<void> logout();
  Future<void> changeRole(UserRole role);
}
