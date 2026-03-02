import 'package:dio/dio.dart';

class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException({required this.message, this.statusCode});

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException({super.message = '네트워크 오류가 발생했습니다', super.statusCode});
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({super.message = '인증이 필요합니다', super.statusCode = 401});
}

class NotFoundException extends AppException {
  const NotFoundException({super.message = '리소스를 찾을 수 없습니다', super.statusCode = 404});
}

class ServerException extends AppException {
  const ServerException({super.message = '서버 오류가 발생했습니다', super.statusCode = 500});
}

class ConflictException extends AppException {
  const ConflictException({super.message = '이미 존재하는 데이터입니다', super.statusCode = 409});
}

class DioErrorMapper {
  static AppException fromDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    final message = _extractMessage(error);

    switch (statusCode) {
      case 401:
        return UnauthorizedException(message: message);
      case 404:
        return NotFoundException(message: message);
      case 409:
        return ConflictException(message: message);
      case 422:
        return AppException(message: message, statusCode: 422);
      case 429:
        return AppException(message: message, statusCode: 429);
      default:
        if (statusCode != null && statusCode >= 500) {
          return ServerException(message: message, statusCode: statusCode);
        }
        if (error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.connectionError) {
          return const NetworkException();
        }
        return AppException(message: message, statusCode: statusCode);
    }
  }

  static String _extractMessage(DioException error) {
    try {
      final data = error.response?.data;
      if (data is Map) {
        return data['error']?.toString() ?? data['detail']?.toString() ?? '오류가 발생했습니다';
      }
    } catch (_) {}
    return error.message ?? '오류가 발생했습니다';
  }
}
