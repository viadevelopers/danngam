import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/dryer_notifier.dart';

class DryerDetailScreen extends ConsumerStatefulWidget {
  final String dryerId;
  const DryerDetailScreen({super.key, required this.dryerId});

  @override
  ConsumerState<DryerDetailScreen> createState() => _DryerDetailScreenState();
}

class _DryerDetailScreenState extends ConsumerState<DryerDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(dryerNotifierProvider.notifier).loadDryer(widget.dryerId));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dryerNotifierProvider);
    final dryer = state.selectedDryer;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('건조시설 상세'),
        actions: dryer != null
            ? [
                PopupMenuButton<String>(
                  onSelected: (val) async {
                    if (val == 'edit') {
                      context.push('/dryer/form', extra: dryer);
                    } else if (val == 'delete') {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('삭제 확인'),
                          content: const Text('이 건조시설을 삭제하시겠습니까?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
                            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('삭제')),
                          ],
                        ),
                      );
                      if (confirm == true && mounted) {
                        await ref.read(dryerNotifierProvider.notifier).deleteDryer(dryer.id);
                        if (mounted) context.pop();
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('수정')),
                    const PopupMenuItem(value: 'delete', child: Text('삭제')),
                  ],
                ),
              ]
            : null,
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : dryer == null
              ? const Center(child: Text('건조시설을 찾을 수 없습니다'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Type + status
                      Row(
                        children: [
                          Chip(label: Text(dryer.dryerTypeLabel)),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(dryer.statusLabel),
                            backgroundColor: _statusColor(dryer.status).withValues(alpha: 0.15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Name
                      Text(
                        dryer.name,
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      // Info rows
                      _infoRow(Icons.storage, '용량', '${dryer.capacityKg}kg'),
                      _infoRow(Icons.monetization_on, '가격', '${dryer.pricePerKg}원/kg'),
                      if (dryer.address != null) _infoRow(Icons.location_on, '위치', dryer.address!),
                      if (dryer.description != null) ...[
                        const Divider(height: 32),
                        Text('상세 설명', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(dryer.description!),
                      ],
                      const SizedBox(height: 24),
                      // Book button
                      if (dryer.status == 'AVAILABLE')
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => context.push('/dryers/${dryer.id}/book'),
                            icon: const Icon(Icons.calendar_month),
                            label: const Text('예약하기'),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'AVAILABLE':
        return Colors.green;
      case 'FULLY_BOOKED':
        return Colors.orange;
      case 'MAINTENANCE':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
