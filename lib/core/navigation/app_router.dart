import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:voicespend/features/catalog/presentation/pages/catalog_detail_screen.dart';
import 'package:voicespend/features/catalog/presentation/pages/catalog_list_screen.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/voice_input/presentation/pages/voice_input_page.dart';
import '../../features/expenses/presentation/pages/expense_list_page.dart';
import '../../features/expenses/presentation/pages/expense_detail_page.dart';
import '../../features/analytics/presentation/pages/analytics_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/family/presentation/pages/family_page.dart';
import '../../features/auth/presentation/pages/biometric_lock_screen.dart';
import 'main_navigation_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/biometric-lock',
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: '/biometric-lock',
      builder: (context, state) => const BiometricLockScreen(),
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => MainNavigationScreen(child: child),
      routes: [
        GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardPage()),
        GoRoute(
            path: '/expenses',
            builder: (context, state) => const ExpenseListPage()),
        GoRoute(
            path: '/analytics',
            builder: (context, state) => const AnalyticsPage()),
        GoRoute(
            path: '/catalogs',
            builder: (context, state) => const CatalogListScreen()),
        GoRoute(
            path: '/catalogs/:id',
            builder: (context, state) =>
                CatalogDetailScreen(catalogId: state.pathParameters['id']!)),
        GoRoute(
            path: '/family', builder: (context, state) => const FamilyPage()),
        GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage()),
      ],
    ),
    GoRoute(
      path: '/voice-input',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const VoiceInputPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          );
        },
      ),
    ),
    GoRoute(
      path: '/expense/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          ExpenseDetailPage(id: state.pathParameters['id']!),
    ),
  ],
);
