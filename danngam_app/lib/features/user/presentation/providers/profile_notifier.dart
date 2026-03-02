import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/user_remote_datasource.dart';
import '../../domain/entities/user_profile_entity.dart';

class ProfileState {
  final UserProfileEntity? profile;
  final bool isLoading;
  final String? error;

  const ProfileState({this.profile, this.isLoading = false, this.error});

  ProfileState copyWith({UserProfileEntity? profile, bool? isLoading, String? error}) {
    return ProfileState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final UserRemoteDataSource _dataSource;
  ProfileNotifier(this._dataSource) : super(const ProfileState());

  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _dataSource.getProfile();
      state = state.copyWith(isLoading: false, profile: _fromJson(data));
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateProfile({String? name, String? bio, String? address}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (bio != null) body['bio'] = bio;
      if (address != null) body['address'] = address;
      final data = await _dataSource.updateProfile(body);
      state = state.copyWith(isLoading: false, profile: _fromJson(data));
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  UserProfileEntity _fromJson(Map<String, dynamic> json) {
    return UserProfileEntity(
      id: json['id'] as String,
      phone: json['phone'] as String,
      name: json['name'] as String,
      bio: json['bio'] as String?,
      address: json['address'] as String?,
      profileImageUrl: json['profile_image_url'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] as int? ?? 0,
      role: json['role'] as String? ?? 'FARMER',
      farmlandCount: json['farmland_count'] as int? ?? 0,
      equipmentCount: json['equipment_count'] as int? ?? 0,
    );
  }
}

final profileNotifierProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  final dio = ref.read(dioProvider);
  return ProfileNotifier(UserRemoteDataSource(dio));
});
