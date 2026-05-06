import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../injection/injection_container.dart';
import '../../../auth/data/datasources/auth_local_data_source.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../../cart/presentation/bloc/cart_state.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../widgets/livora_bottom_nav.dart';
import 'explore_tab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';
import '../../../pro/presentation/bloc/pro_bloc.dart';
import '../../../pro/presentation/bloc/pro_event.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/product_detail_sheet.dart' show warmDesignerRoleCache;

CartBloc getOrCreateCartBloc() {
  final bloc = sl<CartBloc>();
  if (bloc.state.status == CartStatus.initial) {
    bloc.add(const CartStarted());
  }
  return bloc;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const HomeScreen());

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final CartBloc _cartBloc;
  String? _userName;
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _cartBloc = getOrCreateCartBloc();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final cached = await sl<AuthLocalDataSource>().getCachedUser();
      if (mounted) {
        setState(() {
          _userName = cached?.name;
          _userEmail = cached?.email;
        });
      }
    } catch (_) {}
    // Pre-warm designer role cache & load Pro projects at app start
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && mounted) {
        warmDesignerRoleCache();
        sl<ProBloc>().add(ProStarted(user.uid));
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Use .value so the singleton isn't closed when HomeScreen disposes
        BlocProvider.value(
          value: sl<HomeBloc>()..add(const HomeStarted()),
        ),
        // Reuse the same CartBloc instance — shared with CartPage
        BlocProvider.value(value: _cartBloc),
        // ProBloc singleton — shared across Profile + Workspaces
        BlocProvider.value(value: sl<ProBloc>()),
      ],
      child: BlocBuilder<CartBloc, CartState>(
        builder: (context, cartState) {
          return Scaffold(
            backgroundColor: AppColors.ink,
            extendBody: false,
            body: SafeArea(
              top: true,
              bottom: false,
              child: IndexedStack(
                index: _currentIndex,
                sizing: StackFit.expand,
                children: [
                  HomeTab(
                    userName: _userName,
                    onNavigateToExplore: () => setState(() => _currentIndex = 1),
                  ),
                  const ExploreTab(),
                  const _ARPlaceholder(),
                  const _CartPlaceholder(),
                  ProfileTab(
                    userName: _userName,
                    userEmail: _userEmail,
                    onNameChanged: (name) => setState(() => _userName = name),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: LivoraBottomNav(
              currentIndex: _currentIndex,
              cartBadgeCount: cartState.itemCount,
              onTap: (i) {
                if (i == 2) {
                  context.pushNamed(AppRoutes.roomScan);
                  return;
                }
                if (i == 3) {
                  // Navigate to cart — passing the shared CartBloc
                  context.pushNamed(AppRoutes.cart);
                  return;
                }
                if (i == 4) {
                  setState(() => _currentIndex = 4);
                  return;
                }
                setState(() => _currentIndex = i);
              },
            ),
          );
        },
      ),
    );
  }
}

// ── AR Placeholder ─────────────────────────────────────────────────────────────
class _ARPlaceholder extends StatelessWidget {
  const _ARPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppColors.bronze.withOpacity(0.3), width: 1),
              ),
              child: const Icon(Icons.view_in_ar_rounded,
                  size: 36, color: AppColors.bronze),
            ),
            const SizedBox(height: 20),
            Text('AR Studio',
                style: AppTextStyles.displayMd.copyWith(fontSize: 22)),
            const SizedBox(height: 8),
            const Text(
              'Tap the AR button to place\nfurniture in your room.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd,
            ),
          ],
        ),
      ),
    );
  }
}

// Cart placeholder (never shown — nav taps go to CartPage directly)
class _CartPlaceholder extends StatelessWidget {
  const _CartPlaceholder();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
