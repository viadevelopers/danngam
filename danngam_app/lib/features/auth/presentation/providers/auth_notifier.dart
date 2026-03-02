import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/send_otp_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/login_usecase.dart';

part 'auth_notifier.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    UserEntity? user,
    @Default(false) bool isLoading,
    String? error,
    @Default(false) bool isAuthenticated,
    String? devOtp,
  }) = _AuthState;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final SendOtpUsecase _sendOtp;
  final VerifyOtpUsecase _verifyOtp;
  final RegisterUsecase _register;
  final LoginUsecase _login;

  AuthNotifier({
    required SendOtpUsecase sendOtp,
    required VerifyOtpUsecase verifyOtp,
    required RegisterUsecase register,
    required LoginUsecase login,
  })  : _sendOtp = sendOtp,
        _verifyOtp = verifyOtp,
        _register = register,
        _login = login,
        super(const AuthState());

  Future<void> sendOtp(String phone) async {
    state = state.copyWith(isLoading: true, error: null, devOtp: null);
    try {
      final otpId = await _sendOtp(phone);
      state = state.copyWith(isLoading: false, devOtp: otpId);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> verifyOtp(String phone, String code) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _verifyOtp(phone, code);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<UserEntity?> register({
    required String phone,
    required String name,
    required UserRole role,
    String? password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _register(phone: phone, name: name, role: role, password: password);
      state = state.copyWith(isLoading: false, user: user, isAuthenticated: true);
      return user;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  Future<UserEntity?> login({required String phone, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await _login(phone: phone, password: password);
      state = state.copyWith(isLoading: false, user: user, isAuthenticated: true);
      return user;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  void logout() {
    state = const AuthState();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Providers
final _authRepositoryProvider = Provider((ref) {
  final dio = ref.read(dioProvider);
  final secureStorage = ref.read(secureStorageProvider);
  final dataSource = AuthRemoteDataSource(dio);
  return AuthRepositoryImpl(dataSource, secureStorage);
});

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = ref.read(_authRepositoryProvider);
  return AuthNotifier(
    sendOtp: SendOtpUsecase(repo),
    verifyOtp: VerifyOtpUsecase(repo),
    register: RegisterUsecase(repo),
    login: LoginUsecase(repo),
  );
});
