import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/app_exception.dart';
import '../models/auth_models.dart';

class AuthRemoteDataSource {
  final Dio _dio;
  AuthRemoteDataSource(this._dio);

  Future<String?> sendOtp(String phone) async {
    try {
      final res = await _dio.post(ApiConstants.kAuthSendOtp, data: {'phone': phone});
      final data = res.data['data'] as Map<String, dynamic>?;
      return data?['otp_id'] as String?;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return 'DEV_OFFLINE';
      }
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<void> verifyOtp(String phone, String code) async {
    try {
      await _dio.post(ApiConstants.kAuthVerifyOtp, data: {
        'phone': phone,
        'otp_code': code,
      });
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> register({
    required String phone,
    required String name,
    required String role,
    String? password,
  }) async {
    try {
      final response = await _dio.post(ApiConstants.kAuthRegister, data: {
        'phone': phone,
        'name': name,
        'role': role,
        if (password != null) 'password': password,
      });
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _dio.post(ApiConstants.kAuthLogin, data: {
        'phone': phone,
        'password': password,
      });
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<String> refreshToken(String refreshToken) async {
    try {
      final response = await _dio.post(ApiConstants.kAuthRefresh, data: {
        'refresh_token': refreshToken,
      });
      return response.data['data']['access_token'] as String;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiConstants.kAuthLogout);
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<void> changeRole(String role) async {
    try {
      await _dio.patch(ApiConstants.kAuthRole, data: {'role': role});
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }
}
