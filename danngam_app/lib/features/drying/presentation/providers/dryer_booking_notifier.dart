import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/drying_remote_datasource.dart';
import '../../domain/entities/dryer_booking_entity.dart';

class DryerBookingState {
  final List<DryerBookingEntity> bookings;
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const DryerBookingState({
    this.bookings = const [],
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  DryerBookingState copyWith({
    List<DryerBookingEntity>? bookings,
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return DryerBookingState(
      bookings: bookings ?? this.bookings,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

class DryerBookingNotifier extends StateNotifier<DryerBookingState> {
  final DryingRemoteDataSource _dataSource;
  DryerBookingNotifier(this._dataSource) : super(const DryerBookingState());

  Future<void> loadBookings() async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      final list = await _dataSource.getMyBookings();
      state = state.copyWith(
        isLoading: false,
        bookings: list.map((e) => _fromJson(e as Map<String, dynamic>)).toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> bookDryer(String dryerId, {required int quantityKg, required String scheduledDate}) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      await _dataSource.bookDryer(dryerId, {
        'quantity_kg': quantityKg,
        'scheduled_date': scheduledDate,
      });
      state = state.copyWith(isLoading: false, successMessage: '예약이 완료되었습니다');
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> updateBookingStatus(String bookingId, String newStatus) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      await _dataSource.updateBooking(bookingId, {'status': newStatus});
      state = state.copyWith(isLoading: false, successMessage: '상태가 변경되었습니다');
      await loadBookings();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  DryerBookingEntity _fromJson(Map<String, dynamic> json) {
    return DryerBookingEntity(
      id: json['id'] as String,
      dryerId: json['dryer_id'] as String,
      farmerId: json['farmer_id'] as String,
      quantityKg: json['quantity_kg'] as int,
      scheduledDate: json['scheduled_date'] as String,
      status: json['status'] as String? ?? 'PENDING',
      inputKg: json['input_kg'] as int?,
      outputKg: json['output_kg'] as int?,
      moistureBefore: (json['moisture_before'] as num?)?.toDouble(),
      moistureAfter: (json['moisture_after'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

final dryerBookingNotifierProvider = StateNotifierProvider<DryerBookingNotifier, DryerBookingState>((ref) {
  final dio = ref.read(dioProvider);
  return DryerBookingNotifier(DryingRemoteDataSource(dio));
});
