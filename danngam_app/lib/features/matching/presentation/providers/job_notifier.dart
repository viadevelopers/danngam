import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/matching_remote_datasource.dart';
import '../../domain/entities/job_entity.dart';

class JobState {
  final List<JobEntity> jobs;
  final JobEntity? selectedJob;
  final bool isLoading;
  final String? error;

  const JobState({
    this.jobs = const [],
    this.selectedJob,
    this.isLoading = false,
    this.error,
  });

  JobState copyWith({
    List<JobEntity>? jobs,
    JobEntity? selectedJob,
    bool? isLoading,
    String? error,
  }) {
    return JobState(
      jobs: jobs ?? this.jobs,
      selectedJob: selectedJob ?? this.selectedJob,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class JobNotifier extends StateNotifier<JobState> {
  final MatchingRemoteDataSource _dataSource;
  JobNotifier(this._dataSource) : super(const JobState());

  Future<void> loadJobs() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _dataSource.getJobs();
      state = state.copyWith(
        isLoading: false,
        jobs: list.map((e) => _fromJson(e as Map<String, dynamic>)).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMyJobs() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _dataSource.getJobs(mine: true);
      state = state.copyWith(
        isLoading: false,
        jobs: list.map((e) => _fromJson(e as Map<String, dynamic>)).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadNearbyJobs({
    required double lat,
    required double lng,
    double radiusKm = 30.0,
    String? category,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _dataSource.getNearbyJobs(
        lat: lat,
        lng: lng,
        radiusKm: radiusKm,
        category: category,
      );
      state = state.copyWith(
        isLoading: false,
        jobs: list.map((e) => _fromJson(e as Map<String, dynamic>)).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadJob(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _dataSource.getJob(id);
      state = state.copyWith(
        isLoading: false,
        selectedJob: _fromJson(data),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createJob({
    required String category,
    String? subcategory,
    required String title,
    String? description,
    required double lat,
    required double lng,
    String? address,
    int? budget,
    String? scheduledDate,
    String? scheduledTime,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.createJob({
        'category': category,
        if (subcategory != null) 'subcategory': subcategory,
        'title': title,
        if (description != null) 'description': description,
        'lat': lat,
        'lng': lng,
        if (address != null) 'address': address,
        if (budget != null) 'budget': budget,
        if (scheduledDate != null) 'scheduled_date': scheduledDate,
        if (scheduledTime != null) 'scheduled_time': scheduledTime,
      });
      await loadJobs();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateJob(String id, Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.updateJob(id, data);
      await loadJobs();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteJob(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _dataSource.deleteJob(id);
      state = state.copyWith(
        isLoading: false,
        jobs: state.jobs.where((j) => j.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  JobEntity _fromJson(Map<String, dynamic> json) {
    return JobEntity(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      category: json['category'] as String,
      subcategory: json['subcategory'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      address: json['address'] as String?,
      budget: json['budget'] as int?,
      status: json['status'] as String? ?? 'OPEN',
      scheduledDate: json['scheduled_date'] as String?,
      scheduledTime: json['scheduled_time'] as String?,
      matchedPartnerId: json['matched_partner_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

final jobNotifierProvider = StateNotifierProvider<JobNotifier, JobState>((ref) {
  final dio = ref.read(dioProvider);
  return JobNotifier(MatchingRemoteDataSource(dio));
});
