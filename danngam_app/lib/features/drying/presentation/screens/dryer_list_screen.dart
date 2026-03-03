import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/dryer_entity.dart';
import '../providers/dryer_notifier.dart';

const _typeFilters = [
  {'value': null, 'label': '전체'},
  {'value': 'HOT_AIR', 'label': '열풍 건조'},
  {'value': 'NATURAL', 'label': '자연 건조'},
  {'value': 'LOW_TEMP', 'label': '저온 건조'},
];

class DryerListScreen extends ConsumerStatefulWidget {
  const DryerListScreen({super.key});

  @override
  ConsumerState<DryerListScreen> createState() => _DryerListScreenState();
}

class _DryerListScreenState extends ConsumerState<DryerListScreen> {
  String? _selectedType;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(dryerNotifierProvider.notifier).loadDryers());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dryerNotifierProvider);

    final filtered = _selectedType == null
        ? state.dryers
        : state.dryers.where((d) => d.dryerType == _selectedType).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('건조시설')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/dryer/form'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Type filter chips
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _typeFilters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final filter = _typeFilters[i];
                final isSelected = _selectedType == filter['value'];
                return FilterChip(
                  label: Text(filter['label'] as String),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _selectedType = filter['value'] as String?);
                  },
                );
              },
            ),
          ),
          const Divider(height: 1),
          // Dryer list
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(child: Text('등록된 건조시설이 없습니다'))
                    : RefreshIndicator(
                        onRefresh: () => ref.read(dryerNotifierProvider.notifier).loadDryers(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          itemBuilder: (ctx, i) => _DryerCard(dryer: filtered[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _DryerCard extends StatelessWidget {
  final DryerEntity dryer;
  const _DryerCard({required this.dryer});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/dryers/${dryer.id}'),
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
                      dryer.dryerTypeLabel,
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
                      color: _statusColor(dryer.status).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      dryer.statusLabel,
                      style: TextStyle(fontSize: 12, color: _statusColor(dryer.status)),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${dryer.pricePerKg}원/kg',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                dryer.name,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.storage, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '용량: ${dryer.capacityKg}kg',
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
              if (dryer.address != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          dryer.address!,
                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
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
