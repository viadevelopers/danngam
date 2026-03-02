import '../repositories/auth_repository.dart';

class VerifyOtpUsecase {
  final AuthRepository _repository;
  VerifyOtpUsecase(this._repository);
  Future<void> call(String phone, String code) => _repository.verifyOtp(phone, code);
}
