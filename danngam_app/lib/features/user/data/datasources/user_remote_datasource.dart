import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/app_exception.dart';

class UserRemoteDataSource {
  final Dio _dio;
  UserRemoteDataSource(this._dio);

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get(ApiConstants.kUsersMe);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch(ApiConstants.kUsersMe, data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  // Farmland
  Future<List<dynamic>> getFarmlands() async {
    try {
      final response = await _dio.get(ApiConstants.kFarmlands);
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> createFarmland(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiConstants.kFarmlands, data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> updateFarmland(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('${ApiConstants.kFarmlands}/$id', data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<void> deleteFarmland(String id) async {
    try {
      await _dio.delete('${ApiConstants.kFarmlands}/$id');
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  // Equipment
  Future<List<dynamic>> getEquipment() async {
    try {
      final response = await _dio.get(ApiConstants.kEquipment);
      return response.data['data'] as List<dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> createEquipment(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(ApiConstants.kEquipment, data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> updateEquipment(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('${ApiConstants.kEquipment}/$id', data: data);
      return response.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }

  Future<void> deleteEquipment(String id) async {
    try {
      await _dio.delete('${ApiConstants.kEquipment}/$id');
    } on DioException catch (e) {
      throw DioErrorMapper.fromDioError(e);
    }
  }
}
