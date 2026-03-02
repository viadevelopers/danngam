import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/onboarding_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/phone_otp_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/role_select_screen.dart';
import '../features/main/screens/main_screen.dart';
import '../features/user/presentation/screens/profile_screen.dart';
import '../features/user/presentation/screens/farmland_list_screen.dart';
import '../features/user/presentation/screens/farmland_form_screen.dart';
import '../features/user/presentation/screens/equipment_list_screen.dart';
import '../features/user/presentation/screens/equipment_form_screen.dart';
import '../features/user/domain/entities/farmland_entity.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (ctx, state) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (ctx, state) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (ctx, state) => const LoginScreen()),
      GoRoute(
        path: '/otp',
        builder: (ctx, state) {
          final phone = state.extra as String? ?? '';
          return PhoneOtpScreen(phone: phone);
        },
      ),
      GoRoute(
        path: '/register',
        builder: (ctx, state) {
          final phone = state.extra as String? ?? '';
          return RegisterScreen(phone: phone);
        },
      ),
      GoRoute(
        path: '/role-select',
        builder: (ctx, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return RoleSelectScreen(
            phone: extra['phone'] as String? ?? '',
            name: extra['name'] as String? ?? '',
          );
        },
      ),
      GoRoute(path: '/main', builder: (ctx, state) => const MainScreen()),
      GoRoute(path: '/profile', builder: (ctx, state) => const ProfileScreen()),
      GoRoute(path: '/farmlands', builder: (ctx, state) => const FarmlandListScreen()),
      GoRoute(
        path: '/farmland/form',
        builder: (ctx, state) {
          final farmland = state.extra as FarmlandEntity?;
          return FarmlandFormScreen(farmland: farmland);
        },
      ),
      GoRoute(path: '/equipment-list', builder: (ctx, state) => const EquipmentListScreen()),
      GoRoute(path: '/equipment/form', builder: (ctx, state) => const EquipmentFormScreen()),
    ],
    errorBuilder: (ctx, state) => Scaffold(
      body: Center(child: Text('페이지를 찾을 수 없습니다: ${state.matchedLocation}')),
    ),
  );
});
