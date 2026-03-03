import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/equipment_entity.dart';
import '../providers/equipment_notifier.dart';

class EquipmentFormScreen extends ConsumerStatefulWidget {
  final EquipmentEntity? equipment;
  const EquipmentFormScreen({super.key, this.equipment});

  @override
  ConsumerState<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends ConsumerState<EquipmentFormScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _categoryCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  late final TextEditingController _radiusCtrl;

  @override
  void initState() {
    super.initState();
    final e = widget.equipment;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _categoryCtrl = TextEditingController(text: e?.category ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _priceCtrl = TextEditingController(text: e?.pricePerHour.toStringAsFixed(0) ?? '');
    _latCtrl = TextEditingController(text: e?.lat?.toString() ?? '');
    _lngCtrl = TextEditingController(text: e?.lng?.toString() ?? '');
    _radiusCtrl = TextEditingController(text: e?.operatingRadiusKm.toString() ?? '30');
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _categoryCtrl.dispose(); _descCtrl.dispose();
    _priceCtrl.dispose(); _latCtrl.dispose(); _lngCtrl.dispose(); _radiusCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final notifier = ref.read(equipmentNotifierProvider.notifier);
    if (widget.equipment != null) {
      await notifier.updateEquipment(widget.equipment!.id, {
        'name': _nameCtrl.text,
        'category': _categoryCtrl.text,
        if (_descCtrl.text.isNotEmpty) 'description': _descCtrl.text,
        'price_per_hour': double.tryParse(_priceCtrl.text) ?? 0,
        if (_latCtrl.text.isNotEmpty) 'lat': double.tryParse(_latCtrl.text),
        if (_lngCtrl.text.isNotEmpty) 'lng': double.tryParse(_lngCtrl.text),
        'operating_radius_km': double.tryParse(_radiusCtrl.text) ?? 30,
      });
    } else {
      await notifier.createEquipment(
        name: _nameCtrl.text,
        category: _categoryCtrl.text,
        description: _descCtrl.text.isEmpty ? null : _descCtrl.text,
        pricePerHour: double.tryParse(_priceCtrl.text) ?? 0,
        lat: double.tryParse(_latCtrl.text) ?? 0,
        lng: double.tryParse(_lngCtrl.text) ?? 0,
        operatingRadiusKm: double.tryParse(_radiusCtrl.text) ?? 30,
      );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(equipmentNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: Text(widget.equipment == null ? '장비 등록' : '장비 수정')),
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
                  : Text(widget.equipment == null ? '등록' : '수정'),
            ),
          ),
        ]),
      ),
    );
  }
}
