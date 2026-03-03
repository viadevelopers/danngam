import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/job_entity.dart';
import '../providers/job_notifier.dart';

const _categoryOptions = [
  {'value': 'TILLAGE', 'label': '경운/정지'},
  {'value': 'HARVESTING', 'label': '수확'},
  {'value': 'SPRAYING', 'label': '방제'},
  {'value': 'DRYING', 'label': '건조'},
  {'value': 'TRANSPORTATION', 'label': '운반'},
  {'value': 'CROP_MANAGEMENT', 'label': '작물관리'},
];

class JobFormScreen extends ConsumerStatefulWidget {
  final JobEntity? job;
  const JobFormScreen({super.key, this.job});

  @override
  ConsumerState<JobFormScreen> createState() => _JobFormScreenState();
}

class _JobFormScreenState extends ConsumerState<JobFormScreen> {
  late String? _selectedCategory;
  late final TextEditingController _subcategoryCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _budgetCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _timeCtrl;

  bool get _isEdit => widget.job != null;

  @override
  void initState() {
    super.initState();
    final j = widget.job;
    _selectedCategory = j?.category;
    _subcategoryCtrl = TextEditingController(text: j?.subcategory ?? '');
    _titleCtrl = TextEditingController(text: j?.title ?? '');
    _descCtrl = TextEditingController(text: j?.description ?? '');
    _budgetCtrl = TextEditingController(text: j?.budget?.toString() ?? '');
    _latCtrl = TextEditingController(text: j?.lat?.toString() ?? '');
    _lngCtrl = TextEditingController(text: j?.lng?.toString() ?? '');
    _addressCtrl = TextEditingController(text: j?.address ?? '');
    _dateCtrl = TextEditingController(text: j?.scheduledDate ?? '');
    _timeCtrl = TextEditingController(text: j?.scheduledTime ?? '');
  }

  @override
  void dispose() {
    _subcategoryCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _budgetCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _addressCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      _dateCtrl.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _submit() async {
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('카테고리를 선택해주세요')),
      );
      return;
    }
    if (_titleCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('제목을 입력해주세요')),
      );
      return;
    }
    if (_latCtrl.text.isEmpty || _lngCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('위도와 경도를 입력해주세요')),
      );
      return;
    }

    // 건조 카테고리 선택 시 건조시설 화면으로 분기
    if (_selectedCategory == 'DRYING' && !_isEdit) {
      context.go('/dryers');
      return;
    }

    final notifier = ref.read(jobNotifierProvider.notifier);

    if (_isEdit) {
      await notifier.updateJob(widget.job!.id, {
        'category': _selectedCategory,
        if (_subcategoryCtrl.text.isNotEmpty) 'subcategory': _subcategoryCtrl.text,
        'title': _titleCtrl.text,
        if (_descCtrl.text.isNotEmpty) 'description': _descCtrl.text,
        'lat': double.tryParse(_latCtrl.text),
        'lng': double.tryParse(_lngCtrl.text),
        if (_addressCtrl.text.isNotEmpty) 'address': _addressCtrl.text,
        if (_budgetCtrl.text.isNotEmpty) 'budget': int.tryParse(_budgetCtrl.text),
        if (_dateCtrl.text.isNotEmpty) 'scheduled_date': _dateCtrl.text,
        if (_timeCtrl.text.isNotEmpty) 'scheduled_time': _timeCtrl.text,
      });
    } else {
      await notifier.createJob(
        category: _selectedCategory!,
        subcategory: _subcategoryCtrl.text.isEmpty ? null : _subcategoryCtrl.text,
        title: _titleCtrl.text,
        description: _descCtrl.text.isEmpty ? null : _descCtrl.text,
        lat: double.tryParse(_latCtrl.text) ?? 0,
        lng: double.tryParse(_lngCtrl.text) ?? 0,
        address: _addressCtrl.text.isEmpty ? null : _addressCtrl.text,
        budget: int.tryParse(_budgetCtrl.text),
        scheduledDate: _dateCtrl.text.isEmpty ? null : _dateCtrl.text,
        scheduledTime: _timeCtrl.text.isEmpty ? null : _timeCtrl.text,
      );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? '의뢰 수정' : '의뢰 등록')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category dropdown
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: '카테고리',
                border: OutlineInputBorder(),
              ),
              items: _categoryOptions
                  .map((c) => DropdownMenuItem(
                        value: c['value'] as String,
                        child: Text(c['label'] as String),
                      ))
                  .toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _subcategoryCtrl,
              decoration: const InputDecoration(
                labelText: '세부 항목 (선택)',
                hintText: '예: 벼 수확, 마늘 정지 등',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: '제목',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '설명 (선택)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _budgetCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '예산 (원, 선택)',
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
                    decoration: const InputDecoration(
                      labelText: '위도',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _lngCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '경도',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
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
            TextField(
              controller: _dateCtrl,
              readOnly: true,
              onTap: _selectDate,
              decoration: const InputDecoration(
                labelText: '예정일 (선택)',
                hintText: 'YYYY-MM-DD',
                suffixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _timeCtrl,
              decoration: const InputDecoration(
                labelText: '예정 시간 (선택)',
                hintText: '예: 오전 9시',
                border: OutlineInputBorder(),
              ),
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
