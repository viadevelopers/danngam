import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/user_remote_datasource.dart';
import '../../domain/entities/equipment_entity.dart';

class EquipmentState {
  final List<EquipmentEntity> equipments;
  final bool isLoading;
  final String? error;

  const EquipmentState({this.equipments = const [], this.isLoading = false, this.error});

  EquipmentState copyWith({List<EquipmentEntity>? equipments, bool? isLoading, String? error}) {
    return EquipmentState(
      equipments: equipments ?? this.equipments,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class EquipmentNotifier extends StateNotifier<EquipmentState> {
  final UserRemoteDataSource _dataSource;
  EquipmentNotifier(this._dataSource) : super(const EquipmentState());

  Future<void> loadEquipment() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _dataSource.getEquipment();
      state = state.copyWith(isLoading: false, equipments: list.map((e) => _fromJson(e as Map<String, dynamic>)).toList());
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createEquipment({
    required String name,
    required String category,
    String? description,
    required double pricePerHour,
    required double lat,
    required double lng,
    double operatingRadiusKm = 30.0,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.createEquipment({
        'name': name,
        'category': category,
        if (description != null) 'description': description,
        'price_per_hour': pricePerHour,
        'lat': lat,
        'lng': lng,
        'operating_radius_km': operatingRadiusKm,
      });
      await loadEquipment();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateEquipment(String id, Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.updateEquipment(id, data);
      await loadEquipment();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteEquipment(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.deleteEquipment(id);
      state = state.copyWith(
        isLoading: false,
        equipments: state.equipments.where((e) => e.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  EquipmentEntity _fromJson(Map<String, dynamic> json) {
    final imageList = (json['images'] as List<dynamic>?)
        ?.map((img) => (img as Map<String, dynamic>)['image_url'] as String)
        .toList() ?? [];
    return EquipmentEntity(
      id: json['id'] as String,
      supplierId: json['supplier_id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      description: json['description'] as String?,
      pricePerHour: (json['price_per_hour'] as num).toDouble(),
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      operatingRadiusKm: (json['operating_radius_km'] as num?)?.toDouble() ?? 30.0,
      status: json['status'] as String? ?? 'AVAILABLE',
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] as int? ?? 0,
      imageUrls: imageList,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

final equipmentNotifierProvider = StateNotifierProvider<EquipmentNotifier, EquipmentState>((ref) {
  final dio = ref.read(dioProvider);
  return EquipmentNotifier(UserRemoteDataSource(dio));
});
