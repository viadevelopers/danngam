import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/dryer_booking_notifier.dart';

class DryerBookingFormScreen extends ConsumerStatefulWidget {
  final String dryerId;
  const DryerBookingFormScreen({super.key, required this.dryerId});

  @override
  ConsumerState<DryerBookingFormScreen> createState() => _DryerBookingFormScreenState();
}

class _DryerBookingFormScreenState extends ConsumerState<DryerBookingFormScreen> {
  final _quantityCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();

  @override
  void dispose() {
    _quantityCtrl.dispose();
    _dateCtrl.dispose();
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
    if (_quantityCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('수량을 입력해주세요')),
      );
      return;
    }
    if (_dateCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('예정일을 선택해주세요')),
      );
      return;
    }

    final notifier = ref.read(dryerBookingNotifierProvider.notifier);
    final success = await notifier.bookDryer(
      widget.dryerId,
      quantityKg: int.tryParse(_quantityCtrl.text) ?? 0,
      scheduledDate: _dateCtrl.text,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? '예약이 완료되었습니다' : '예약에 실패했습니다')),
      );
      if (success) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dryerBookingNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('건조시설 예약')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _quantityCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '수량 (kg)',
                hintText: '건조할 곡물 수량을 입력하세요',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _dateCtrl,
              readOnly: true,
              onTap: _selectDate,
              decoration: const InputDecoration(
                labelText: '예정일',
                hintText: 'YYYY-MM-DD',
                suffixIcon: Icon(Icons.calendar_today),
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
                    : const Text('예약 신청'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
