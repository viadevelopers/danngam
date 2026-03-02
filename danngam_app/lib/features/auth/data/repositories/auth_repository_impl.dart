import '../../../../core/storage/secure_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_models.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _dataSource;
  final SecureStorage _secureStorage;

  AuthRepositoryImpl(this._dataSource, this._secureStorage);

  @override
  Future<String?> sendOtp(String phone) => _dataSource.sendOtp(phone);

  @override
  Future<void> verifyOtp(String phone, String code) =>
      _dataSource.verifyOtp(phone, code);

  @override
  Future<UserEntity> register({
    required String phone,
    required String name,
    required UserRole role,
    String? password,
  }) async {
    final data = await _dataSource.register(
      phone: phone,
      name: name,
      role: role.name.toUpperCase(),
      password: password,
    );
    final tokenPair = TokenPairModel.fromJson(data['tokens'] as Map<String, dynamic>);
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    await _secureStorage.saveTokens(
      accessToken: tokenPair.accessToken,
      refreshToken: tokenPair.refreshToken,
    );
    await _secureStorage.saveUserId(user.id);
    await _secureStorage.saveUserRole(user.role);
    return _toEntity(user);
  }

  @override
  Future<UserEntity> login({required String phone, required String password}) async {
    final data = await _dataSource.login(phone: phone, password: password);
    final tokenPair = TokenPairModel.fromJson(data['tokens'] as Map<String, dynamic>);
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    await _secureStorage.saveTokens(
      accessToken: tokenPair.accessToken,
      refreshToken: tokenPair.refreshToken,
    );
    await _secureStorage.saveUserId(user.id);
    await _secureStorage.saveUserRole(user.role);
    return _toEntity(user);
  }

  @override
  Future<String> refreshToken(String refreshToken) =>
      _dataSource.refreshToken(refreshToken);

  @override
  Future<void> logout() async {
    await _dataSource.logout();
    await _secureStorage.clearAll();
  }

  @override
  Future<void> changeRole(UserRole role) =>
      _dataSource.changeRole(role.name.toUpperCase());

  UserEntity _toEntity(UserModel model) {
    return UserEntity(
      id: model.id,
      phone: model.phone,
      name: model.name,
      role: _parseRole(model.role),
      profileImageUrl: model.profileImageUrl,
      rating: model.rating,
      bio: model.bio,
      address: model.address,
    );
  }

  UserRole _parseRole(String role) {
    switch (role.toUpperCase()) {
      case 'PARTNER':
        return UserRole.partner;
      case 'BOTH':
        return UserRole.both;
      default:
        return UserRole.farmer;
    }
  }
}
