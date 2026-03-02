import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/utils/validators.dart';
import '../providers/auth_notifier.dart';

class PhoneOtpScreen extends ConsumerStatefulWidget {
  final String phone;
  const PhoneOtpScreen({super.key, required this.phone});

  @override
  ConsumerState<PhoneOtpScreen> createState() => _PhoneOtpScreenState();
}

class _PhoneOtpScreenState extends ConsumerState<PhoneOtpScreen> {
  final _otpController = TextEditingController();
  String? _otpError;
  Timer? _timer;
  int _secondsLeft = 180;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 180);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 0) {
        t.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  String get _timerText {
    final m = _secondsLeft ~/ 60;
    final s = _secondsLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _verifyOtp() async {
    setState(() => _otpError = Validators.validateOtp(_otpController.text));
    if (_otpError != null) return;

    await ref.read(authNotifierProvider.notifier).verifyOtp(widget.phone, _otpController.text);

    final authState = ref.read(authNotifierProvider);
    if (!mounted) return;
    if (authState.error != null) {
      setState(() => _otpError = authState.error);
    } else {
      context.go('/register', extra: widget.phone);
    }
  }

  Future<void> _resendOtp() async {
    await ref.read(authNotifierProvider.notifier).sendOtp(widget.phone);
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('OTP 인증')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '인증번호 입력',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.phone}로 전송된 6자리 코드를 입력하세요',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: 'OTP 코드',
                hintText: '000000',
                errorText: _otpError,
                border: const OutlineInputBorder(),
                counterText: '',
                suffixText: _timerText,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: authState.isLoading ? null : _verifyOtp,
                child: authState.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('확인'),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: _secondsLeft > 0 ? null : _resendOtp,
                child: Text(_secondsLeft > 0 ? '재전송 ($_timerText)' : 'OTP 재전송'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
