import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/farmland_notifier.dart';

class FarmlandListScreen extends ConsumerStatefulWidget {
  const FarmlandListScreen({super.key});

  @override
  ConsumerState<FarmlandListScreen> createState() => _FarmlandListScreenState();
}

class _FarmlandListScreenState extends ConsumerState<FarmlandListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(farmlandNotifierProvider.notifier).loadFarmlands());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(farmlandNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('내 농지')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/farmland/form'),
        child: const Icon(Icons.add),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.farmlands.isEmpty
              ? const Center(child: Text('등록된 농지가 없습니다.\n+ 버튼으로 추가하세요.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.farmlands.length,
                  itemBuilder: (ctx, i) {
                    final f = state.farmlands[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(Icons.grass, size: 36),
                        title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${f.address}\n${f.areaPyeong.toStringAsFixed(0)}평 · ${f.cropType}'),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (val) {
                            if (val == 'edit') context.push('/farmland/form', extra: f);
                            if (val == 'delete') ref.read(farmlandNotifierProvider.notifier).deleteFarmland(f.id);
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
