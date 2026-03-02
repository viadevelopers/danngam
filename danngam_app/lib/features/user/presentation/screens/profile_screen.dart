import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/profile_notifier.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(profileNotifierProvider.notifier).loadProfile());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileNotifierProvider);
    if (state.isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (state.error != null) return Scaffold(body: Center(child: Text('오류: ${state.error}')));
    final profile = state.profile;
    if (profile == null) return const Scaffold(body: Center(child: Text('프로필 정보 없음')));

    return Scaffold(
      appBar: AppBar(title: const Text('내 프로필'), actions: [
        IconButton(icon: const Icon(Icons.edit), onPressed: () => _showEditDialog(context, profile.name, profile.bio, profile.address)),
      ]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(radius: 48, backgroundImage: profile.profileImageUrl != null ? NetworkImage(profile.profileImageUrl!) : null, child: profile.profileImageUrl == null ? const Icon(Icons.person, size: 48) : null),
            const SizedBox(height: 16),
            Text(profile.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            Text(profile.phone, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Chip(label: Text(profile.role)),
            const SizedBox(height: 16),
            if (profile.bio != null) Text(profile.bio!, textAlign: TextAlign.center),
            if (profile.address != null) ...[
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                Text(profile.address!, style: const TextStyle(color: Colors.grey)),
              ]),
            ],
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _statCard(context, '농지', profile.farmlandCount.toString()),
              _statCard(context, '장비', profile.equipmentCount.toString()),
              _statCard(context, '평점', profile.rating.toStringAsFixed(1)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _statCard(BuildContext context, String label, String value) {
    return Column(children: [
      Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ]);
  }

  void _showEditDialog(BuildContext context, String name, String? bio, String? address) {
    final nameCtrl = TextEditingController(text: name);
    final bioCtrl = TextEditingController(text: bio);
    final addressCtrl = TextEditingController(text: address);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('프로필 수정'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: '이름')),
          TextField(controller: bioCtrl, decoration: const InputDecoration(labelText: '자기소개')),
          TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: '주소')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
          ElevatedButton(
            onPressed: () {
              ref.read(profileNotifierProvider.notifier).updateProfile(
                name: nameCtrl.text,
                bio: bioCtrl.text,
                address: addressCtrl.text,
              );
              Navigator.pop(ctx);
            },
            child: const Text('저장'),
          ),
        ],
      ),
    );
  }
}
