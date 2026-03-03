import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/job_notifier.dart';
import '../providers/job_apply_notifier.dart';

class JobDetailScreen extends ConsumerStatefulWidget {
  final String jobId;
  const JobDetailScreen({super.key, required this.jobId});

  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(jobNotifierProvider.notifier).loadJob(widget.jobId));
  }

  void _showApplyDialog() {
    final messageCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('지원하기'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: messageCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '메시지 (선택)',
                hintText: '자기소개나 작업 가능 여부를 적어주세요',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '제안 가격 (선택, 원)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final notifier = ref.read(jobApplyNotifierProvider.notifier);
              final success = await notifier.applyToJob(
                widget.jobId,
                message: messageCtrl.text.isEmpty ? null : messageCtrl.text,
                proposedPrice: int.tryParse(priceCtrl.text),
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(success ? '지원이 완료되었습니다' : '지원에 실패했습니다')),
                );
              }
            },
            child: const Text('지원'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobNotifierProvider);
    final job = state.selectedJob;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('의뢰 상세')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : job == null
              ? const Center(child: Text('의뢰를 찾을 수 없습니다'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category + status
                      Row(
                        children: [
                          Chip(label: Text(job.categoryLabel)),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(job.statusLabel),
                            backgroundColor: _statusColor(job.status).withValues(alpha: 0.15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Title
                      Text(
                        job.title,
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (job.subcategory != null) ...[
                        const SizedBox(height: 4),
                        Text(job.subcategory!, style: const TextStyle(color: Colors.grey)),
                      ],
                      const SizedBox(height: 16),
                      // Info rows
                      if (job.budget != null) _infoRow(Icons.monetization_on, '예산', '${job.budget}원'),
                      if (job.address != null) _infoRow(Icons.location_on, '위치', job.address!),
                      if (job.scheduledDate != null)
                        _infoRow(
                          Icons.calendar_today,
                          '예정일',
                          '${job.scheduledDate}${job.scheduledTime != null ? ' ${job.scheduledTime}' : ''}',
                        ),
                      if (job.description != null) ...[
                        const Divider(height: 32),
                        Text('상세 설명', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(job.description!),
                      ],
                      const SizedBox(height: 24),
                      // Action buttons
                      Row(
                        children: [
                          if (job.status == 'OPEN')
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _showApplyDialog,
                                icon: const Icon(Icons.send),
                                label: const Text('지원하기'),
                              ),
                            ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => context.push('/jobs/${job.id}/applies'),
                              icon: const Icon(Icons.people),
                              label: const Text('지원자 보기'),
                            ),
                          ),
                        ],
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
      case 'OPEN':
        return Colors.green;
      case 'MATCHED':
        return Colors.blue;
      case 'IN_PROGRESS':
        return Colors.orange;
      case 'DONE':
        return Colors.grey;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
