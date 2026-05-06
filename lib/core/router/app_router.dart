import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_screen.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/register/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/ai_design/presentation/pages/room_scan_page.dart';
import '../../features/ar_viewer/presentation/pages/ar_viewer_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../injection/injection_container.dart';
import '../../features/cart/presentation/bloc/cart_bloc.dart';
import '../../features/cart/presentation/bloc/cart_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/ai_design/presentation/bloc/design_generator_bloc.dart';
// ignore: unused_import
import '../../features/ai_design/domain/usecases/generate_design_usecase.dart';
import '../../features/pro/presentation/bloc/pro_bloc.dart';

// ── Route names ───────────────────────────────────────────────────────────────
abstract class AppRoutes {
  static const splash      = 'splash';
  static const onboarding  = 'onboarding';
  static const login       = 'login';
  static const register    = 'register';
  static const home        = 'home';
  static const roomScan    = 'roomScan';
  static const arViewer    = 'arViewer';
  static const cart        = 'cart';
}

// ── Route paths ───────────────────────────────────────────────────────────────
abstract class AppPaths {
  static const splash      = '/';
  static const onboarding  = '/onboarding';
  static const login       = '/login';
  static const register    = '/register';
  static const home        = '/home';
  static const roomScan    = '/room-scan';
  static const arViewer    = '/ar-viewer';
  static const cart        = '/cart';
}

// ── Router ────────────────────────────────────────────────────────────────────
final appRouter = GoRouter(
  initialLocation: AppPaths.splash,
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: AppPaths.splash,
      name: AppRoutes.splash,
      pageBuilder: (context, state) => _buildFadePage(
        state: state,
        child: const SplashPage(),
      ),
    ),
    GoRoute(
      path: AppPaths.onboarding,
      name: AppRoutes.onboarding,
      pageBuilder: (context, state) => _buildSlidePage(
        state: state,
        child: const OnboardingScreen(),
      ),
    ),
    GoRoute(
      path: AppPaths.login,
      name: AppRoutes.login,
      pageBuilder: (context, state) => _buildSlidePage(
        state: state,
        child: const LoginPage(),
      ),
    ),
    GoRoute(
      path: AppPaths.register,
      name: AppRoutes.register,
      pageBuilder: (context, state) => _buildSlidePage(
        state: state,
        child: const RegisterPage(),
      ),
    ),
    GoRoute(
      path: AppPaths.home,
      name: AppRoutes.home,
      pageBuilder: (context, state) => _buildSlidePage(
        state: state,
        child: const HomeScreen(),
      ),
    ),
    GoRoute(
      path: AppPaths.roomScan,
      name: AppRoutes.roomScan,
      pageBuilder: (context, state) => _buildSlidePage(
        state: state,
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => sl<DesignGeneratorBloc>()),
            BlocProvider(create: (_) => sl<CartBloc>()..add(const CartStarted())),
          ],
          child: const RoomScanPage(),
        ),
      ),
    ),
    GoRoute(
      path: AppPaths.arViewer,
      name: AppRoutes.arViewer,
      pageBuilder: (context, state) {
        final params = state.extra as Map<String, dynamic>? ?? {};
        return _buildSlidePage(
          state: state,
          child: BlocProvider.value(
            value: sl<ProBloc>(),
            child: ARViewerPage(
              productId: params['productId'] as String? ?? 'unknown',
              productName: params['productName'] as String? ?? 'Furniture',
              category: params['category'] as String? ?? 'Sofas',
              initialColor: params['color'] as Color?,
              imageUrl: params['imageUrl'] as String?,
            ),
          ),
        );
      },
    ),
    GoRoute(
      path: AppPaths.cart,
      name: AppRoutes.cart,
      pageBuilder: (context, state) {
        // Import the shared CartBloc from home_screen so cart reflects
        // immediate updates from HomeScreen without needing a page refresh.
        return _buildSlidePage(
          state: state,
          child: const CartPage(),
        );
      },
    ),
  ],

  // Global error page
  errorPageBuilder: (context, state) => MaterialPage(
    child: Scaffold(
      backgroundColor: const Color(0xFF0E0C0A),
      body: Center(
        child: Text(
          'Page not found: ${state.uri}',
          style: const TextStyle(color: Color(0xFFF5EDD8)),
        ),
      ),
    ),
  ),
);

// ── Page transition helpers ───────────────────────────────────────────────────

/// Simple fade — used for splash
CustomTransitionPage<void> _buildFadePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 400),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      );
    },
  );
}

/// Slide up from bottom — used for all auth / onboarding pages
CustomTransitionPage<void> _buildSlidePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 480),
    reverseTransitionDuration: const Duration(milliseconds: 360),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final slide = Tween<Offset>(
        begin: const Offset(0, 0.04),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

      final fade = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      );

      return FadeTransition(
        opacity: fade,
        child: SlideTransition(position: slide, child: child),
      );
    },
  );
}
