import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';
import '../network/dio_client.dart';

final secureStorageProvider = Provider<SecureStorage>((ref) {
  return SecureStorage();
});

final dioClientProvider = Provider<DioClient>((ref) {
  final secureStorage = ref.read(secureStorageProvider);
  return DioClient.create(secureStorage);
});

final dioProvider = Provider<Dio>((ref) {
  return ref.read(dioClientProvider).dio;
});
