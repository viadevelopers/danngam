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
import '../features/user/domain/entities/equipment_entity.dart';
import '../features/matching/domain/entities/job_entity.dart';
import '../features/matching/presentation/screens/job_list_screen.dart';
import '../features/matching/presentation/screens/job_detail_screen.dart';
import '../features/matching/presentation/screens/job_form_screen.dart';
import '../features/matching/presentation/screens/my_jobs_screen.dart';
import '../features/matching/presentation/screens/apply_list_screen.dart';
import '../features/drying/domain/entities/dryer_entity.dart';
import '../features/drying/presentation/screens/dryer_list_screen.dart';
import '../features/drying/presentation/screens/dryer_detail_screen.dart';
import '../features/drying/presentation/screens/dryer_form_screen.dart';
import '../features/drying/presentation/screens/dryer_booking_form_screen.dart';
import '../features/drying/presentation/screens/dryer_booking_list_screen.dart';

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
      GoRoute(
        path: '/equipment/form',
        builder: (ctx, state) {
          final equipment = state.extra as EquipmentEntity?;
          return EquipmentFormScreen(equipment: equipment);
        },
      ),
      // Matching (Jobs)
      GoRoute(path: '/jobs', builder: (ctx, state) => const JobListScreen()),
      GoRoute(
        path: '/jobs/:id',
        builder: (ctx, state) {
          final id = state.pathParameters['id']!;
          return JobDetailScreen(jobId: id);
        },
      ),
      GoRoute(
        path: '/job/form',
        builder: (ctx, state) {
          final job = state.extra as JobEntity?;
          return JobFormScreen(job: job);
        },
      ),
      GoRoute(path: '/my-jobs', builder: (ctx, state) => const MyJobsScreen()),
      GoRoute(
        path: '/jobs/:id/applies',
        builder: (ctx, state) {
          final id = state.pathParameters['id']!;
          return ApplyListScreen(jobId: id);
        },
      ),
      // Drying
      GoRoute(path: '/dryers', builder: (ctx, state) => const DryerListScreen()),
      GoRoute(
        path: '/dryers/:id',
        builder: (ctx, state) {
          final id = state.pathParameters['id']!;
          return DryerDetailScreen(dryerId: id);
        },
      ),
      GoRoute(
        path: '/dryer/form',
        builder: (ctx, state) {
          final dryer = state.extra as DryerEntity?;
          return DryerFormScreen(dryer: dryer);
        },
      ),
      GoRoute(
        path: '/dryers/:id/book',
        builder: (ctx, state) {
          final id = state.pathParameters['id']!;
          return DryerBookingFormScreen(dryerId: id);
        },
      ),
      GoRoute(path: '/dryer-bookings', builder: (ctx, state) => const DryerBookingListScreen()),
    ],
    errorBuilder: (ctx, state) => Scaffold(
      body: Center(child: Text('페이지를 찾을 수 없습니다: ${state.matchedLocation}')),
    ),
  );
});
