import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/job_notifier.dart';

class MyJobsScreen extends ConsumerStatefulWidget {
  const MyJobsScreen({super.key});

  @override
  ConsumerState<MyJobsScreen> createState() => _MyJobsScreenState();
}

class _MyJobsScreenState extends ConsumerState<MyJobsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(jobNotifierProvider.notifier).loadMyJobs());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobNotifierProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('내 작업 의뢰')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/job/form'),
        child: const Icon(Icons.add),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.jobs.isEmpty
              ? const Center(child: Text('등록한 작업 의뢰가 없습니다.\n+ 버튼으로 추가하세요.'))
              : RefreshIndicator(
                  onRefresh: () => ref.read(jobNotifierProvider.notifier).loadMyJobs(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.jobs.length,
                    itemBuilder: (ctx, i) {
                      final job = state.jobs[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Icon(
                            _categoryIcon(job.category),
                            size: 36,
                            color: theme.colorScheme.primary,
                          ),
                          title: Text(
                            job.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${job.categoryLabel} · ${job.statusLabel}'
                            '${job.budget != null ? ' · ${job.budget}원' : ''}',
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (val) {
                              if (val == 'detail') context.push('/jobs/${job.id}');
                              if (val == 'edit') context.push('/job/form', extra: job);
                              if (val == 'applies') context.push('/jobs/${job.id}/applies');
                              if (val == 'delete') {
                                ref.read(jobNotifierProvider.notifier).deleteJob(job.id);
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(value: 'detail', child: Text('상세 보기')),
                              const PopupMenuItem(value: 'edit', child: Text('수정')),
                              const PopupMenuItem(value: 'applies', child: Text('지원자 보기')),
                              const PopupMenuItem(value: 'delete', child: Text('삭제')),
                            ],
                          ),
                          onTap: () => context.push('/jobs/${job.id}'),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'TILLAGE':
        return Icons.landscape;
      case 'HARVESTING':
        return Icons.grass;
      case 'SPRAYING':
        return Icons.water_drop;
      case 'DRYING':
        return Icons.wb_sunny;
      case 'TRANSPORTATION':
        return Icons.local_shipping;
      case 'CROP_MANAGEMENT':
        return Icons.eco;
      default:
        return Icons.work;
    }
  }
}
