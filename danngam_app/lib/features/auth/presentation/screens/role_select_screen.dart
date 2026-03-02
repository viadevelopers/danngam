import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/app_colors.dart';
import '../providers/auth_notifier.dart';
import '../../domain/entities/user_entity.dart';

class RoleSelectScreen extends ConsumerStatefulWidget {
  final String phone;
  final String name;
  const RoleSelectScreen({super.key, required this.phone, required this.name});

  @override
  ConsumerState<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends ConsumerState<RoleSelectScreen> {
  UserRole? _selectedRole;

  Future<void> _register() async {
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('역할을 선택해주세요')),
      );
      return;
    }
    final user = await ref.read(authNotifierProvider.notifier).register(
      phone: widget.phone,
      name: widget.name,
      role: _selectedRole!,
    );
    if (!mounted) return;
    if (user != null) {
      context.go('/main');
    } else {
      final error = ref.read(authNotifierProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? '회원가입 실패')),
      );
    }
  }

  Widget _roleButton(UserRole role, String label, String desc, IconData icon) {
    final selected = _selectedRole == role;
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = role),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey[300]!,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: selected ? AppColors.primary.withOpacity(0.05) : Colors.white,
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? AppColors.primary : Colors.grey, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: selected ? AppColors.primary : Colors.black87,
                    ),
                  ),
                  Text(desc, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            if (selected) Icon(Icons.check_circle, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('역할 선택')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '어떻게 사용하실 건가요?',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '나중에 변경할 수 있습니다',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            _roleButton(
              UserRole.farmer,
              '농업인 (FARMER)',
              '농작업이 필요하거나 장비를 대여하고 싶어요',
              Icons.grass,
            ),
            _roleButton(
              UserRole.partner,
              '파트너 (PARTNER)',
              '장비나 노동력을 제공하고 싶어요',
              Icons.agriculture,
            ),
            _roleButton(
              UserRole.both,
              '둘 다 (BOTH)',
              '농업인이면서 파트너도 됩니다',
              Icons.swap_horiz,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: authState.isLoading ? null : _register,
                child: authState.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('시작하기'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
