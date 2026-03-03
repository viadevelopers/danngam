import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/matching_remote_datasource.dart';
import '../../domain/entities/job_apply_entity.dart';

class JobApplyState {
  final List<JobApplyEntity> applies;
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const JobApplyState({
    this.applies = const [],
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  JobApplyState copyWith({
    List<JobApplyEntity>? applies,
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return JobApplyState(
      applies: applies ?? this.applies,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

class JobApplyNotifier extends StateNotifier<JobApplyState> {
  final MatchingRemoteDataSource _dataSource;
  JobApplyNotifier(this._dataSource) : super(const JobApplyState());

  Future<void> loadApplies(String jobId) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      final list = await _dataSource.getJobApplies(jobId);
      state = state.copyWith(
        isLoading: false,
        applies: list.map((e) => _fromJson(e as Map<String, dynamic>)).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> applyToJob(String jobId, {String? message, int? proposedPrice}) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      await _dataSource.applyToJob(jobId, {
        if (message != null) 'message': message,
        if (proposedPrice != null) 'proposed_price': proposedPrice,
      });
      state = state.copyWith(isLoading: false, successMessage: '지원이 완료되었습니다');
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> acceptApply(String applyId, String jobId) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      await _dataSource.acceptApply(applyId);
      state = state.copyWith(isLoading: false, successMessage: '수락되었습니다');
      await loadApplies(jobId);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> rejectApply(String applyId, String jobId) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      await _dataSource.rejectApply(applyId);
      state = state.copyWith(isLoading: false, successMessage: '거절되었습니다');
      await loadApplies(jobId);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  JobApplyEntity _fromJson(Map<String, dynamic> json) {
    return JobApplyEntity(
      id: json['id'] as String,
      jobId: json['job_id'] as String,
      partnerId: json['partner_id'] as String,
      message: json['message'] as String?,
      proposedPrice: json['proposed_price'] as int?,
      status: json['status'] as String? ?? 'PENDING',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

final jobApplyNotifierProvider = StateNotifierProvider<JobApplyNotifier, JobApplyState>((ref) {
  final dio = ref.read(dioProvider);
  return JobApplyNotifier(MatchingRemoteDataSource(dio));
});
