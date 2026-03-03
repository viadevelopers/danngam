import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/dryer_booking_entity.dart';
import '../providers/dryer_booking_notifier.dart';

class DryerBookingListScreen extends ConsumerStatefulWidget {
  const DryerBookingListScreen({super.key});

  @override
  ConsumerState<DryerBookingListScreen> createState() => _DryerBookingListScreenState();
}

class _DryerBookingListScreenState extends ConsumerState<DryerBookingListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(dryerBookingNotifierProvider.notifier).loadBookings());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dryerBookingNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('내 건조 예약')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.bookings.isEmpty
              ? const Center(child: Text('예약 내역이 없습니다'))
              : RefreshIndicator(
                  onRefresh: () => ref.read(dryerBookingNotifierProvider.notifier).loadBookings(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.bookings.length,
                    itemBuilder: (ctx, i) => _BookingCard(booking: state.bookings[i]),
                  ),
                ),
    );
  }
}

class _BookingCard extends ConsumerWidget {
  final DryerBookingEntity booking;
  const _BookingCard({required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(booking.status).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    booking.statusLabel,
                    style: TextStyle(fontSize: 12, color: _statusColor(booking.status)),
                  ),
                ),
                const Spacer(),
                Text(
                  '${booking.quantityKg}kg',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '예정일: ${booking.scheduledDate}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            // 건조 결과 표시 (완료 시)
            if (booking.status == 'COMPLETED' && booking.inputKg != null) ...[
              const Divider(height: 16),
              Text('건조 결과', style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text('투입: ${booking.inputKg}kg -> 산출: ${booking.outputKg}kg'),
              if (booking.moistureBefore != null && booking.moistureAfter != null)
                Text(
                  '수분: ${booking.moistureBefore!.toStringAsFixed(1)}% -> ${booking.moistureAfter!.toStringAsFixed(1)}%',
                ),
            ],
            const SizedBox(height: 8),
            // 상태 변경 버튼
            _buildActionButtons(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(dryerBookingNotifierProvider.notifier);

    switch (booking.status) {
      case 'PENDING':
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => notifier.updateBookingStatus(booking.id, 'CANCELLED'),
                child: const Text('취소'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: () => notifier.updateBookingStatus(booking.id, 'CONFIRMED'),
                child: const Text('확인'),
              ),
            ),
          ],
        );
      case 'CONFIRMED':
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => notifier.updateBookingStatus(booking.id, 'CANCELLED'),
                child: const Text('취소'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: () => notifier.updateBookingStatus(booking.id, 'DRYING'),
                child: const Text('건조 시작'),
              ),
            ),
          ],
        );
      case 'DRYING':
        return SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => notifier.updateBookingStatus(booking.id, 'COMPLETED'),
            child: const Text('건조 완료'),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'CONFIRMED':
        return Colors.blue;
      case 'DRYING':
        return Colors.deepPurple;
      case 'COMPLETED':
        return Colors.green;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
