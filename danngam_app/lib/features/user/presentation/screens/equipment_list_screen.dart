import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/equipment_notifier.dart';

class EquipmentListScreen extends ConsumerStatefulWidget {
  const EquipmentListScreen({super.key});

  @override
  ConsumerState<EquipmentListScreen> createState() => _EquipmentListScreenState();
}

class _EquipmentListScreenState extends ConsumerState<EquipmentListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(equipmentNotifierProvider.notifier).loadEquipment());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(equipmentNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('내 장비')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/equipment/form'),
        child: const Icon(Icons.add),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.equipments.isEmpty
              ? const Center(child: Text('등록된 장비가 없습니다.\n+ 버튼으로 추가하세요.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.equipments.length,
                  itemBuilder: (ctx, i) {
                    final e = state.equipments[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(Icons.agriculture, size: 36),
                        title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${e.category} · ${e.pricePerHour.toStringAsFixed(0)}원/시간\n${e.status}'),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (val) {
                            if (val == 'edit') context.push('/equipment/form', extra: e);
                            if (val == 'delete') ref.read(equipmentNotifierProvider.notifier).deleteEquipment(e.id);
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: 'edit', child: Text('수정')),
                            const PopupMenuItem(value: 'delete', child: Text('삭제')),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
