import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/equipment_notifier.dart';

class EquipmentFormScreen extends ConsumerStatefulWidget {
  const EquipmentFormScreen({super.key});

  @override
  ConsumerState<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends ConsumerState<EquipmentFormScreen> {
  final _nameCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  final _radiusCtrl = TextEditingController(text: '30');

  @override
  void dispose() {
    _nameCtrl.dispose(); _categoryCtrl.dispose(); _descCtrl.dispose();
    _priceCtrl.dispose(); _latCtrl.dispose(); _lngCtrl.dispose(); _radiusCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref.read(equipmentNotifierProvider.notifier).createEquipment(
      name: _nameCtrl.text,
      category: _categoryCtrl.text,
      description: _descCtrl.text.isEmpty ? null : _descCtrl.text,
      pricePerHour: double.tryParse(_priceCtrl.text) ?? 0,
      lat: double.tryParse(_latCtrl.text) ?? 0,
      lng: double.tryParse(_lngCtrl.text) ?? 0,
      operatingRadiusKm: double.tryParse(_radiusCtrl.text) ?? 30,
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(equipmentNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('장비 등록')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: '장비명', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _categoryCtrl, decoration: const InputDecoration(labelText: '카테고리', hintText: '예: 트랙터, 이앙기', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: '설명 (선택)', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '시간당 가격 (원)', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: _latCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '위도', border: OutlineInputBorder()))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: _lngCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '경도', border: OutlineInputBorder()))),
          ]),
          const SizedBox(height: 12),
          TextField(controller: _radiusCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '운영 반경 (km)', border: OutlineInputBorder())),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: state.isLoading ? null : _submit,
              child: state.isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('등록'),
            ),
          ),
        ]),
      ),
    );
  }
}
