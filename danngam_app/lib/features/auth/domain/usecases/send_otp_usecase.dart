import '../repositories/auth_repository.dart';

class SendOtpUsecase {
  final AuthRepository _repository;
  SendOtpUsecase(this._repository);
  Future<String?> call(String phone) => _repository.sendOtp(phone);
}
