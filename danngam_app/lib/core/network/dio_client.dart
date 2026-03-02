import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage.dart';
import 'auth_interceptor.dart';

class DioClient {
  late final Dio _dio;

  DioClient._(Dio dio) : _dio = dio;

  factory DioClient.create(SecureStorage secureStorage) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // We'll add the auth interceptor after creating the client
    // to avoid circular dependency
    final client = DioClient._(dio);
    dio.interceptors.add(AuthInterceptor(secureStorage, dio));
    return client;
  }

  Dio get dio => _dio;
}
