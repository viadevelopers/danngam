import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/job_entity.dart';
import '../providers/job_notifier.dart';

const _categories = [
  {'value': null, 'label': '전체'},
  {'value': 'TILLAGE', 'label': '경운/정지'},
  {'value': 'HARVESTING', 'label': '수확'},
  {'value': 'SPRAYING', 'label': '방제'},
  {'value': 'DRYING', 'label': '건조'},
  {'value': 'TRANSPORTATION', 'label': '운반'},
  {'value': 'CROP_MANAGEMENT', 'label': '작물관리'},
];

class JobListScreen extends ConsumerStatefulWidget {
  const JobListScreen({super.key});

  @override
  ConsumerState<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends ConsumerState<JobListScreen> {
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(jobNotifierProvider.notifier).loadJobs());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobNotifierProvider);

    final filtered = _selectedCategory == null
        ? state.jobs
        : state.jobs.where((j) => j.category == _selectedCategory).toList();

    return Column(
      children: [
        // Category filter chips
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (ctx, i) {
              final cat = _categories[i];
              final isSelected = _selectedCategory == cat['value'];
              return FilterChip(
                label: Text(cat['label'] as String),
                selected: isSelected,
                onSelected: (_) {
                  setState(() => _selectedCategory = cat['value'] as String?);
                },
              );
            },
          ),
        ),
        const Divider(height: 1),
        // Job list
        Expanded(
          child: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
                  ? const Center(child: Text('등록된 작업 의뢰가 없습니다'))
                  : RefreshIndicator(
                      onRefresh: () => ref.read(jobNotifierProvider.notifier).loadJobs(),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (ctx, i) => _JobCard(job: filtered[i]),
                      ),
                    ),
        ),
      ],
    );
  }
}

class _JobCard extends StatelessWidget {
  final JobEntity job;
  const _JobCard({required this.job});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/jobs/${job.id}'),
        borderRadius: BorderRadius.circular(12),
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
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      job.categoryLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusColor(job.status).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      job.statusLabel,
                      style: TextStyle(fontSize: 12, color: _statusColor(job.status)),
                    ),
                  ),
                  const Spacer(),
                  if (job.budget != null)
                    Text(
                      '${_formatBudget(job.budget!)}원',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                job.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              if (job.address != null)
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        job.address!,
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              if (job.scheduledDate != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${job.scheduledDate}${job.scheduledTime != null ? ' ${job.scheduledTime}' : ''}',
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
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

  String _formatBudget(int budget) {
    if (budget >= 10000) {
      final man = budget ~/ 10000;
      final remainder = budget % 10000;
      if (remainder == 0) return '${man}만';
      return '${man}만${remainder}';
    }
    return budget.toString();
  }
}
