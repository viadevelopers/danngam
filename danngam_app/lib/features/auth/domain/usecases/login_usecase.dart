import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUsecase {
  final AuthRepository _repository;
  LoginUsecase(this._repository);
  Future<UserEntity> call({required String phone, required String password}) =>
      _repository.login(phone: phone, password: password);
}
