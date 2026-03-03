import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/app_exception.dart';

class MatchingRemoteDataSource {
  final Dio _dio;
  MatchingRemoteDataSource(this._dio);

  // ── Jobs ───────────────────────────────────────────────

  Future<List<dynamic>> getJobs({bool mine = false, int skip = 0, int limit = 20}) async {
    try {
      final response = await _dio.get(
        ApiConstants.kJobs,
        queryParameters: {
          if (mine) 'mine': true,
          'skip': skip,
          'limit': limit,
        },
      );
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<List<dynamic>> getNearbyJobs({
    required double lat,
    required double lng,
    double radiusKm = 30.0,
    String? category,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.kJobsNearby,
        queryParameters: {
          'lat': lat,
          'lng': lng,
          'radius_km': radiusKm,
          if (category != null) 'category': category,
        },
      );
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> getJob(String id) async {
    try {
      final response = await _dio.get('${ApiConstants.kJobs}/$id');
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> createJob(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiConstants.kJobs, data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> updateJob(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('${ApiConstants.kJobs}/$id', data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<void> deleteJob(String id) async {
    try {
      await _dio.delete('${ApiConstants.kJobs}/$id');
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  // ── Applies ────────────────────────────────────────────

  Future<Map<String, dynamic>> applyToJob(String jobId, Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('${ApiConstants.kJobs}/$jobId/apply', data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<List<dynamic>> getJobApplies(String jobId) async {
    try {
      final response = await _dio.get('${ApiConstants.kJobs}/$jobId/applies');
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> acceptApply(String applyId) async {
    try {
      final response = await _dio.post('${ApiConstants.kJobsApplies}/$applyId/accept');
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> rejectApply(String applyId) async {
    try {
      final response = await _dio.post('${ApiConstants.kJobsApplies}/$applyId/reject');
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }
}
