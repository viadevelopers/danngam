import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/dryer_entity.dart';
import '../providers/dryer_notifier.dart';

const _dryerTypeOptions = [
  {'value': 'HOT_AIR', 'label': '열풍 건조'},
  {'value': 'NATURAL', 'label': '자연 건조'},
  {'value': 'LOW_TEMP', 'label': '저온 건조'},
];

class DryerFormScreen extends ConsumerStatefulWidget {
  final DryerEntity? dryer;
  const DryerFormScreen({super.key, this.dryer});

  @override
  ConsumerState<DryerFormScreen> createState() => _DryerFormScreenState();
}

class _DryerFormScreenState extends ConsumerState<DryerFormScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  late final TextEditingController _capacityCtrl;
  late final TextEditingController _priceCtrl;
  late String? _selectedType;

  bool get _isEdit => widget.dryer != null;

  @override
  void initState() {
    super.initState();
    final d = widget.dryer;
    _nameCtrl = TextEditingController(text: d?.name ?? '');
    _descCtrl = TextEditingController(text: d?.description ?? '');
    _addressCtrl = TextEditingController(text: d?.address ?? '');
    _latCtrl = TextEditingController(text: d?.lat?.toString() ?? '');
    _lngCtrl = TextEditingController(text: d?.lng?.toString() ?? '');
    _capacityCtrl = TextEditingController(text: d?.capacityKg.toString() ?? '');
    _priceCtrl = TextEditingController(text: d?.pricePerKg.toString() ?? '');
    _selectedType = d?.dryerType;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _capacityCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('시설명을 입력해주세요')),
      );
      return;
    }
    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('건조 방식을 선택해주세요')),
      );
      return;
    }
    if (_latCtrl.text.isEmpty || _lngCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('위도와 경도를 입력해주세요')),
      );
      return;
    }

    final notifier = ref.read(dryerNotifierProvider.notifier);

    if (_isEdit) {
      await notifier.updateDryer(widget.dryer!.id, {
        'name': _nameCtrl.text,
        if (_descCtrl.text.isNotEmpty) 'description': _descCtrl.text,
        if (_latCtrl.text.isNotEmpty) 'lat': double.tryParse(_latCtrl.text),
        if (_lngCtrl.text.isNotEmpty) 'lng': double.tryParse(_lngCtrl.text),
        if (_addressCtrl.text.isNotEmpty) 'address': _addressCtrl.text,
        'capacity_kg': int.tryParse(_capacityCtrl.text) ?? 0,
        'price_per_kg': int.tryParse(_priceCtrl.text) ?? 0,
        'dryer_type': _selectedType,
      });
    } else {
      await notifier.createDryer(
        name: _nameCtrl.text,
        description: _descCtrl.text.isEmpty ? null : _descCtrl.text,
        lat: double.tryParse(_latCtrl.text) ?? 0,
        lng: double.tryParse(_lngCtrl.text) ?? 0,
        address: _addressCtrl.text.isEmpty ? null : _addressCtrl.text,
        capacityKg: int.tryParse(_capacityCtrl.text) ?? 0,
        pricePerKg: int.tryParse(_priceCtrl.text) ?? 0,
        dryerType: _selectedType!,
      );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dryerNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? '건조시설 수정' : '건조시설 등록')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: '시설명', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: '설명 (선택)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(labelText: '건조 방식', border: OutlineInputBorder()),
              items: _dryerTypeOptions
                  .map((t) => DropdownMenuItem(
                        value: t['value'] as String,
                        child: Text(t['label'] as String),
                      ))
                  .toList(),
              onChanged: (val) => setState(() => _selectedType = val),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _capacityCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '처리 용량 (kg)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '가격 (원/kg)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressCtrl,
              decoration: const InputDecoration(
                labelText: '주소 (선택)',
                hintText: '예: 전남 나주시 금천면',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _latCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: '위도', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _lngCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: '경도', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: state.isLoading ? null : _submit,
                child: state.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEdit ? '수정' : '등록'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
