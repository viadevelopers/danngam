import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/job_apply_notifier.dart';

class ApplyListScreen extends ConsumerStatefulWidget {
  final String jobId;
  const ApplyListScreen({super.key, required this.jobId});

  @override
  ConsumerState<ApplyListScreen> createState() => _ApplyListScreenState();
}

class _ApplyListScreenState extends ConsumerState<ApplyListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(jobApplyNotifierProvider.notifier).loadApplies(widget.jobId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobApplyNotifierProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('지원자 목록')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.applies.isEmpty
              ? const Center(child: Text('아직 지원자가 없습니다'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.applies.length,
                  itemBuilder: (ctx, i) {
                    final apply = state.applies[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.person, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  '파트너 ${apply.partnerId.substring(0, 8)}...',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _applyStatusColor(apply.status).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    apply.statusLabel,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _applyStatusColor(apply.status),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (apply.proposedPrice != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                '제안 가격: ${apply.proposedPrice}원',
                                style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
                              ),
                            ],
                            if (apply.message != null) ...[
                              const SizedBox(height: 8),
                              Text(apply.message!, style: const TextStyle(color: Colors.grey)),
                            ],
                            if (apply.status == 'PENDING') ...[
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () {
                                        ref
                                            .read(jobApplyNotifierProvider.notifier)
                                            .rejectApply(apply.id, widget.jobId);
                                      },
                                      child: const Text('거절'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: () {
                                        ref
                                            .read(jobApplyNotifierProvider.notifier)
                                            .acceptApply(apply.id, widget.jobId);
                                      },
                                      child: const Text('수락'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Color _applyStatusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'ACCEPTED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
