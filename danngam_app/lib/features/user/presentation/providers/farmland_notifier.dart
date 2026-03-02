import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/user_remote_datasource.dart';
import '../../domain/entities/farmland_entity.dart';

class FarmlandState {
  final List<FarmlandEntity> farmlands;
  final bool isLoading;
  final String? error;

  const FarmlandState({this.farmlands = const [], this.isLoading = false, this.error});

  FarmlandState copyWith({List<FarmlandEntity>? farmlands, bool? isLoading, String? error}) {
    return FarmlandState(
      farmlands: farmlands ?? this.farmlands,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class FarmlandNotifier extends StateNotifier<FarmlandState> {
  final UserRemoteDataSource _dataSource;
  FarmlandNotifier(this._dataSource) : super(const FarmlandState());

  Future<void> loadFarmlands() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _dataSource.getFarmlands();
      state = state.copyWith(isLoading: false, farmlands: list.map((e) => _fromJson(e as Map<String, dynamic>)).toList());
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createFarmland({
    required String name,
    required String address,
    required double lat,
    required double lng,
    required double areaPyeong,
    required String cropType,
    String? memo,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.createFarmland({
        'name': name,
        'address': address,
        'lat': lat,
        'lng': lng,
        'area_pyeong': areaPyeong,
        'crop_type': cropType,
        if (memo != null) 'memo': memo,
      });
      await loadFarmlands();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateFarmland(String id, Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.updateFarmland(id, data);
      await loadFarmlands();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteFarmland(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.deleteFarmland(id);
      state = state.copyWith(
        isLoading: false,
        farmlands: state.farmlands.where((f) => f.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  FarmlandEntity _fromJson(Map<String, dynamic> json) {
    return FarmlandEntity(
      id: json['id'] as String,
      userId: json['user_id'] as String? ?? '',
      name: json['name'] as String,
      address: json['address'] as String,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      areaPyeong: (json['area_pyeong'] as num).toDouble(),
      cropType: json['crop_type'] as String,
      memo: json['memo'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

final farmlandNotifierProvider = StateNotifierProvider<FarmlandNotifier, FarmlandState>((ref) {
  final dio = ref.read(dioProvider);
  return FarmlandNotifier(UserRemoteDataSource(dio));
});
