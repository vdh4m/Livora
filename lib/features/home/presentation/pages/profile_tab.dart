import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:livora/features/home/presentation/bloc/home_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../injection/injection_container.dart';
import '../../../auth/data/datasources/auth_local_data_source.dart';
import '../../../cart/presentation/bloc/cart_state.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../pro/presentation/bloc/pro_bloc.dart';
import '../../../pro/presentation/bloc/pro_event.dart';
import '../../../pro/presentation/bloc/pro_state.dart';
import '../../../pro/presentation/pages/workspaces_page.dart';
import '../../../../core/services/supabase_storage_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileTab extends StatefulWidget {
  final String? userName;
  final String? userEmail;
  final ValueChanged<String>? onNameChanged;

  const ProfileTab({
    super.key,
    this.userName,
    this.userEmail,
    this.onNameChanged,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late String _displayName;
  bool _isEditingName = false;
  late final TextEditingController _nameCtrl;
  final int _avatarColorIndex = 0;
  String? _avatarImagePath;
  bool _isUploadingAvatar = false;

  // Pro Mode — true = designer, false = regular user
  bool _isDesigner = false;
  bool _isLoadingRole = true;
  String? _avatarUrl; // persisted URL from Firestore

  final List<List<Color>> _avatarColors = [
    [AppColors.bronze, AppColors.bronzeDark],
    [AppColors.inkMid, AppColors.bronze],
    [const Color(0xFF6B4226), const Color(0xFF8B6340)],
    [const Color(0xFF2C3E50), const Color(0xFF3498DB)],
  ];

  @override
  void initState() {
    super.initState();
    _displayName = widget.userName ?? 'Livora User';
    _nameCtrl = TextEditingController(text: _displayName);
    _fetchUserRole();
    _loadAvatarUrl();
  }

  Future<void> _loadAvatarUrl() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users').doc(user.uid).get();
        final url = doc.data()?['avatar_url'] as String?;
        if (url != null && mounted) {
          setState(() => _avatarUrl = url);
        }
      }
    } catch (_) {}
  }

  Future<void> _fetchUserRole() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists && mounted) {
          setState(() {
            _isDesigner = doc.data()?['role'] == 'designer';
            _isLoadingRole = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingRole = false);
    }
  }

  @override
  void didUpdateWidget(ProfileTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userName != oldWidget.userName && widget.userName != null) {
      _displayName = widget.userName!;
      _nameCtrl.text = _displayName;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _saveName() {
    final newName = _nameCtrl.text.trim();
    if (newName.isNotEmpty) {
      setState(() {
        _displayName = newName;
        _isEditingName = false;
      });
      widget.onNameChanged?.call(newName);
    }
  }

  /// Generates an avatar with initials from the display name
  Widget _buildAvatar() {
    final initials = _displayName.trim().split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    if (_avatarUrl != null || _avatarImagePath != null) {
      final src = _avatarUrl ?? _avatarImagePath!;
      final isNetwork = src.startsWith('http');
      return Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: DecorationImage(
            image: isNetwork
                ? NetworkImage(src) as ImageProvider
                : FileImage(File(src)),
            fit: BoxFit.cover,
          ),
          border: Border.all(color: AppColors.bronze.withOpacity(0.4), width: 2),
        ),
      );
    }

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _avatarColors[_avatarColorIndex],
        ),
        shape: BoxShape.circle,
        border: Border.all(
            color: _avatarColors[_avatarColorIndex][0].withOpacity(0.4), width: 2),
      ),
      child: Center(
        child: Text(
          initials.isEmpty ? '?' : initials,
          style: AppTextStyles.displayMd.copyWith(
            fontSize: 26,
            color: AppColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) {
        final wishlistCount = cartState.wishlistItems.length;
        final cartCount = cartState.cartItems.length;

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Avatar + Name ──────────────────────────────────────
                    Row(
                      children: [
                        // Avatar with edit button overlay
                        Stack(
                          children: [
                            _buildAvatar(),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _isUploadingAvatar ? null : () async {
                                  final ImagePicker picker = ImagePicker();
                                  final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                                  if (image != null) {
                                    setState(() {
                                      _isUploadingAvatar = true;
                                    });
                                    try {
                                      final storage = sl<SupabaseStorageService>();
                                      final user = FirebaseAuth.instance.currentUser;
                                      final url = await storage.uploadAvatar(
                                        userId: user?.uid ?? 'unknown',
                                        imageFile: File(image.path),
                                      );
                                      // Save URL to Firestore so it persists
                                      if (user != null) {
                                        await FirebaseFirestore.instance
                                            .collection('users').doc(user.uid)
                                            .update({'avatar_url': url});
                                      }
                                      setState(() {
                                        _avatarUrl = url;
                                        _avatarImagePath = null;
                                      });
                                      if (mounted) {
                                        // ignore: use_build_context_synchronously
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Avatar uploaded successfully!')),
                                        );
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        // ignore: use_build_context_synchronously
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Upload failed: $e')),
                                        );
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() {
                                          _isUploadingAvatar = false;
                                        });
                                      }
                                    }
                                  }
                                },
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: AppColors.bronze,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: AppColors.ink, width: 1.5),
                                  ),
                                  child: _isUploadingAvatar 
                                    ? const Padding(
                                        padding: EdgeInsets.all(4.0),
                                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.ink),
                                      )
                                    : const Icon(
                                        Icons.edit_rounded,
                                        size: 11,
                                        color: AppColors.ink,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Name (editable)
                              if (_isEditingName) ...[
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _nameCtrl,
                                        autofocus: true,
                                        style: AppTextStyles.displayMd
                                            .copyWith(fontSize: 20),
                                        cursorColor: AppColors.bronze,
                                        decoration: const InputDecoration(
                                          hintText: 'Your name',
                                          hintStyle: AppTextStyles.bodyMd,
                                          border: UnderlineInputBorder(
                                            borderSide: BorderSide(
                                                color: AppColors.bronze),
                                          ),
                                          focusedBorder:
                                              UnderlineInputBorder(
                                            borderSide: BorderSide(
                                                color: AppColors.bronze,
                                                width: 2),
                                          ),
                                          enabledBorder:
                                              UnderlineInputBorder(
                                            borderSide: BorderSide(
                                                color: AppColors.surfaceBorder),
                                          ),
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                        onSubmitted: (_) => _saveName(),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: _saveName,
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: AppColors.bronze,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.check_rounded,
                                            size: 16, color: AppColors.ink),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    GestureDetector(
                                      onTap: () => setState(
                                          () => _isEditingName = false),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceElevated,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: AppColors.surfaceBorder),
                                        ),
                                        child: const Icon(Icons.close_rounded,
                                            size: 16,
                                            color: AppColors.textSecondary),
                                      ),
                                    ),
                                  ],
                                ),
                              ] else
                                GestureDetector(
                                  onTap: () =>
                                      setState(() => _isEditingName = true),
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          _displayName,
                                          style: AppTextStyles.displayMd
                                              .copyWith(fontSize: 20),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(Icons.edit_rounded,
                                          size: 14,
                                          color: AppColors.textHint),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 4),
                              Text(
                                widget.userEmail ?? '',
                                style: AppTextStyles.bodyMd,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // ── Stats row ──────────────────────────────────────────
                    Row(
                      children: [
                        _Stat(
                            label: 'Saved',
                            value: '$wishlistCount'),
                        const SizedBox(width: 12),
                        const _Stat(label: 'Designs', value: '0'),
                        const SizedBox(width: 12),
                        _Stat(
                            label: 'In Cart',
                            value: '$cartCount'),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // ── Pro Designer Section ────────────────────────────────
                    if (!_isLoadingRole && _isDesigner)
                      _ProSection(
                        isDesigner: _isDesigner,
                        userId: FirebaseAuth.instance.currentUser?.uid ?? 'unknown',
                        onToggleRole: () {}, // Toggle removed for production
                      ),

                    const SizedBox(height: 24),

                    Text('Account',
                        style: AppTextStyles.labelSm
                            .copyWith(letterSpacing: 1.5)),
                    const SizedBox(height: 12),

                    // ── Settings list ──────────────────────────────────────
                    ...[
                      _SettingTile(
                        icon: Icons.favorite_outline_rounded,
                        label: 'Wishlist',
                        badge: wishlistCount > 0 ? '$wishlistCount' : null,
                        onTap: () => context.pushNamed(AppRoutes.cart),
                      ),
                      _SettingTile(
                        icon: Icons.shopping_bag_outlined,
                        label: 'My Cart',
                        badge: cartCount > 0 ? '$cartCount' : null,
                        onTap: () => context.pushNamed(AppRoutes.cart),
                      ),
                      _SettingTile(
                        icon: Icons.history_rounded,
                        label: 'Order History',
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const _MockOrderHistoryPage()));
                        },
                      ),
                      _SettingTile(
                        icon: Icons.settings_outlined,
                        label: 'Settings',
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const _MockSettingsPage()));
                        },
                      ),
                      _SettingTile(
                        icon: Icons.logout_rounded,
                        label: 'Sign Out',
                        isDestructive: true,
                        onTap: () async {
                          await sl<AuthLocalDataSource>().clearCache();
                          if (context.mounted) {
                            context.goNamed(AppRoutes.login);
                          }
                        },
                      ),
                    ],

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Pro Section ────────────────────────────────────────────────────────────────
class _ProSection extends StatelessWidget {
  final bool isDesigner;
  final String userId;
  final VoidCallback onToggleRole;
  const _ProSection({
    required this.isDesigner,
    required this.userId,
    required this.onToggleRole,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('PRO DESIGNER',
                style: AppTextStyles.labelSm.copyWith(
                    letterSpacing: 1.5, color: AppColors.bronzeLight)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.bronze,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('PRO',
                  style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.ink, fontSize: 8, letterSpacing: 1.2)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (isDesigner) ...[
          // ── Designer is unlocked ────────────────────────────────────
          _SettingTile(
            icon: Icons.folder_open_rounded,
            label: 'My Workspaces',
            onTap: () {
              final proBloc = context.read<ProBloc>();
              if (proBloc.state.status == ProStatus.initial) {
                proBloc.add(ProStarted(userId));
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider.value(value: proBloc),
                      BlocProvider.value(value: context.read<HomeBloc>()),
                    ],
                    child: WorkspacesPage(userId: userId),
                  ),
                ),
              );
            },
          ),
          _SettingTile(
            icon: Icons.present_to_all_rounded,
            label: 'Live Pitching Mode',
            onTap: () {
              final proBloc = context.read<ProBloc>();
              if (proBloc.state.projects.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'Create a project first to launch Pitch Mode.')),
                );
                return;
              }
              // Open the most recent project in pitch mode
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: proBloc,
                    child: WorkspacesPage(userId: userId),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceBorder, width: 1),
        ),
        child: Column(
          children: [
            Text(value,
                style: AppTextStyles.displayMd.copyWith(fontSize: 22)),
            const SizedBox(height: 4),
            Text(label, style: AppTextStyles.bodySm),
          ],
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  final String? badge;

  const _SettingTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceBorder, width: 1),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isDestructive
                  ? AppColors.error
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.labelLg.copyWith(
                  color: isDestructive
                      ? AppColors.error
                      : AppColors.textPrimary,
                  fontSize: 14,
                ),
              ),
            ),
            if (badge != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.bronze,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge!,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.ink,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            if (!isDestructive)
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 13, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

// ── Mock Order History Page ───────────────────────────────────────────────────
class _MockOrderHistoryPage extends StatelessWidget {
  const _MockOrderHistoryPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textSecondary, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Order History', style: AppTextStyles.displayMd.copyWith(fontSize: 18)),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history_rounded, size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text('No past orders', style: AppTextStyles.displayMd.copyWith(fontSize: 20)),
            const SizedBox(height: 8),
            const Text('Your previous purchases will appear here.', style: AppTextStyles.bodyMd),
          ],
        ),
      ),
    );
  }
}

// ── Mock Settings Page ────────────────────────────────────────────────────────
class _MockSettingsPage extends StatelessWidget {
  const _MockSettingsPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textSecondary, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Settings', style: AppTextStyles.displayMd.copyWith(fontSize: 18)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSettingsSection('Preferences', [
            _buildSettingRow('Push Notifications', true),
            _buildSettingRow('Dark Mode', true),
            _buildSettingRow('Location Services', false),
          ]),
          const SizedBox(height: 24),
          _buildSettingsSection('About', [
            _buildSettingRow('Privacy Policy', null),
            _buildSettingRow('Terms of Service', null),
            _buildSettingRow('App Version 1.0.0', null),
          ]),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: AppTextStyles.labelSm.copyWith(letterSpacing: 1.2)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingRow(String label, bool? toggleValue) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.labelLg.copyWith(fontSize: 14)),
          if (toggleValue != null)
            Switch(
              value: toggleValue,
              onChanged: (_) {},
              activeThumbColor: AppColors.bronze,
            )
          else if (label != 'App Version 1.0.0')
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textHint),
        ],
      ),
    );
  }
}
