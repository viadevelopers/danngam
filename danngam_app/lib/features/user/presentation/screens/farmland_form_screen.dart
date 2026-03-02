import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/farmland_entity.dart';
import '../providers/farmland_notifier.dart';

class FarmlandFormScreen extends ConsumerStatefulWidget {
  final FarmlandEntity? farmland;
  const FarmlandFormScreen({super.key, this.farmland});

  @override
  ConsumerState<FarmlandFormScreen> createState() => _FarmlandFormScreenState();
}

class _FarmlandFormScreenState extends ConsumerState<FarmlandFormScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  late final TextEditingController _memoCtrl;
  String _cropType = 'OTHER';

  @override
  void initState() {
    super.initState();
    final f = widget.farmland;
    _nameCtrl = TextEditingController(text: f?.name ?? '');
    _addressCtrl = TextEditingController(text: f?.address ?? '');
    _areaCtrl = TextEditingController(text: f?.areaPyeong.toString() ?? '');
    _latCtrl = TextEditingController(text: f?.lat?.toString() ?? '');
    _lngCtrl = TextEditingController(text: f?.lng?.toString() ?? '');
    _memoCtrl = TextEditingController(text: f?.memo ?? '');
    _cropType = f?.cropType ?? 'OTHER';
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _addressCtrl.dispose(); _areaCtrl.dispose();
    _latCtrl.dispose(); _lngCtrl.dispose(); _memoCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final notifier = ref.read(farmlandNotifierProvider.notifier);
    if (widget.farmland != null) {
      await notifier.updateFarmland(widget.farmland!.id, {
        'name': _nameCtrl.text,
        'address': _addressCtrl.text,
        if (_latCtrl.text.isNotEmpty) 'lat': double.tryParse(_latCtrl.text),
        if (_lngCtrl.text.isNotEmpty) 'lng': double.tryParse(_lngCtrl.text),
        'area_pyeong': double.tryParse(_areaCtrl.text) ?? 0,
        'crop_type': _cropType,
        'memo': _memoCtrl.text,
      });
    } else {
      await notifier.createFarmland(
        name: _nameCtrl.text,
        address: _addressCtrl.text,
        lat: double.tryParse(_latCtrl.text) ?? 0,
        lng: double.tryParse(_lngCtrl.text) ?? 0,
        areaPyeong: double.tryParse(_areaCtrl.text) ?? 0,
        cropType: _cropType,
        memo: _memoCtrl.text.isEmpty ? null : _memoCtrl.text,
      );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(farmlandNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: Text(widget.farmland == null ? '농지 등록' : '농지 수정')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: '농지명', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _addressCtrl, decoration: const InputDecoration(labelText: '주소', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: _latCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '위도', border: OutlineInputBorder()))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: _lngCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '경도', border: OutlineInputBorder()))),
          ]),
          const SizedBox(height: 12),
          TextField(controller: _areaCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: '면적(평)', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _cropType,
            decoration: const InputDecoration(labelText: '작물 종류', border: OutlineInputBorder()),
            items: ['RICE', 'WHEAT', 'SOYBEAN', 'CORN', 'VEGETABLE', 'FRUIT', 'OTHER']
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _cropType = v ?? 'OTHER'),
          ),
          const SizedBox(height: 12),
          TextField(controller: _memoCtrl, maxLines: 3, decoration: const InputDecoration(labelText: '메모 (선택)', border: OutlineInputBorder())),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: state.isLoading ? null : _submit,
              child: state.isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(widget.farmland == null ? '등록' : '수정'),
            ),
          ),
        ]),
      ),
    );
  }
}
