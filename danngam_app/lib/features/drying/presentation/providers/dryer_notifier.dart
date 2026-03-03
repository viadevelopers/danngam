import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/drying_remote_datasource.dart';
import '../../domain/entities/dryer_entity.dart';

class DryerState {
  final List<DryerEntity> dryers;
  final DryerEntity? selectedDryer;
  final bool isLoading;
  final String? error;

  const DryerState({
    this.dryers = const [],
    this.selectedDryer,
    this.isLoading = false,
    this.error,
  });

  DryerState copyWith({
    List<DryerEntity>? dryers,
    DryerEntity? selectedDryer,
    bool? isLoading,
    String? error,
  }) {
    return DryerState(
      dryers: dryers ?? this.dryers,
      selectedDryer: selectedDryer ?? this.selectedDryer,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class DryerNotifier extends StateNotifier<DryerState> {
  final DryingRemoteDataSource _dataSource;
  DryerNotifier(this._dataSource) : super(const DryerState());

  Future<void> loadDryers() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _dataSource.getDryers();
      final items = data['items'] as List<dynamic>;
      state = state.copyWith(
        isLoading: false,
        dryers: items.map((e) => _fromJson(e as Map<String, dynamic>)).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadNearbyDryers({
    required double lat,
    required double lng,
    double radiusKm = 30.0,
    String? dryerType,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _dataSource.getNearbyDryers(
        lat: lat,
        lng: lng,
        radiusKm: radiusKm,
        dryerType: dryerType,
      );
      state = state.copyWith(
        isLoading: false,
        dryers: list.map((e) => _fromJson(e as Map<String, dynamic>)).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadDryer(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _dataSource.getDryer(id);
      state = state.copyWith(
        isLoading: false,
        selectedDryer: _fromJson(data),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createDryer({
    required String name,
    String? description,
    required double lat,
    required double lng,
    String? address,
    required int capacityKg,
    required int pricePerKg,
    required String dryerType,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.createDryer({
        'name': name,
        if (description != null) 'description': description,
        'lat': lat,
        'lng': lng,
        if (address != null) 'address': address,
        'capacity_kg': capacityKg,
        'price_per_kg': pricePerKg,
        'dryer_type': dryerType,
      });
      await loadDryers();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateDryer(String id, Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.updateDryer(id, data);
      await loadDryers();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteDryer(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.deleteDryer(id);
      state = state.copyWith(
        isLoading: false,
        dryers: state.dryers.where((d) => d.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  DryerEntity _fromJson(Map<String, dynamic> json) {
    return DryerEntity(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      address: json['address'] as String?,
      capacityKg: json['capacity_kg'] as int,
      pricePerKg: json['price_per_kg'] as int,
      dryerType: json['dryer_type'] as String,
      status: json['status'] as String? ?? 'AVAILABLE',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

final dryerNotifierProvider = StateNotifierProvider<DryerNotifier, DryerState>((ref) {
  final dio = ref.read(dioProvider);
  return DryerNotifier(DryingRemoteDataSource(dio));
});
