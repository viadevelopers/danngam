import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/app_exception.dart';

class DryingRemoteDataSource {
  final Dio _dio;
  DryingRemoteDataSource(this._dio);

  // -- Dryers --

  Future<Map<String, dynamic>> getDryers({int skip = 0, int limit = 20}) async {
    try {
      final response = await _dio.get(
        ApiConstants.kDryers,
        queryParameters: {'skip': skip, 'limit': limit},
      );
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<List<dynamic>> getNearbyDryers({
    required double lat,
    required double lng,
    double radiusKm = 30.0,
    String? dryerType,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.kDryersNearby,
        queryParameters: {
          'lat': lat,
          'lng': lng,
          'radius_km': radiusKm,
          if (dryerType != null) 'dryer_type': dryerType,
        },
      );
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> getDryer(String id) async {
    try {
      final response = await _dio.get('${ApiConstants.kDryers}/$id');
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> createDryer(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiConstants.kDryers, data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> updateDryer(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('${ApiConstants.kDryers}/$id', data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<void> deleteDryer(String id) async {
    try {
      await _dio.delete('${ApiConstants.kDryers}/$id');
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  // -- Dryer Bookings --

  Future<Map<String, dynamic>> bookDryer(String dryerId, Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('${ApiConstants.kDryers}/$dryerId/book', data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<List<dynamic>> getMyBookings({int skip = 0, int limit = 20}) async {
    try {
      final response = await _dio.get(
        ApiConstants.kDryerBookings,
        queryParameters: {'skip': skip, 'limit': limit},
      );
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> updateBooking(String bookingId, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('${ApiConstants.kDryerBookings}/$bookingId', data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }
}
