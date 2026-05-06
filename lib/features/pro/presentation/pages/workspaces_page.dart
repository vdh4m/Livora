import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/client_project.dart';
import '../bloc/pro_bloc.dart';
import '../bloc/pro_event.dart';
import '../bloc/pro_state.dart';
import 'project_detail_page.dart';
import '../../../home/presentation/bloc/home_bloc.dart';

class WorkspacesPage extends StatelessWidget {
  final String userId;
  const WorkspacesPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textSecondary, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('My Workspaces',
            style: AppTextStyles.displayMd.copyWith(fontSize: 18)),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.bronze,
        onPressed: () => _showCreateDialog(context),
        icon: const Icon(Icons.add_rounded, color: AppColors.ink),
        label: Text('New Project',
            style: AppTextStyles.labelLg.copyWith(color: AppColors.ink)),
      ),
      body: BlocConsumer<ProBloc, ProState>(
        listener: (context, state) {
          if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == ProStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.bronze),
            );
          }
          if (state.projects.isEmpty) {
            return _EmptyWorkspaces(
                onTap: () => _showCreateDialog(context));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            itemCount: state.projects.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final p = state.projects[i];
              return _ProjectCard(
                project: p,
                onTap: () {
                  // Always read from latest state on tap to avoid stale snapshot
                  final projects = context.read<ProBloc>().state.projects;
                  final idx = projects.indexWhere((x) => x.id == p.id);
                  final latest = idx >= 0 ? projects[idx] : p;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MultiBlocProvider(
                        providers: [
                          BlocProvider.value(value: context.read<ProBloc>()),
                          BlocProvider.value(value: context.read<HomeBloc>()),
                        ],
                        child: ProjectDetailPage(project: latest, userId: userId),
                      ),
                    ),
                  );
                },
                onDelete: () => context
                    .read<ProBloc>()
                    .add(ProProjectDeleted(p.id, userId)),
              );
            },
          );
        },
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<ProBloc>(),
        child: _CreateProjectDialog(userId: userId),
      ),
    );
  }
}

// ── Project Card ─────────────────────────────────────────────────────────────
class _ProjectCard extends StatelessWidget {
  final ClientProject project;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const _ProjectCard(
      {required this.project, required this.onTap, required this.onDelete});

  String _fmt(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');

  @override
  Widget build(BuildContext context) {
    final pct = project.budgetUsedPercent;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.bronze.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.person_outline_rounded,
                      color: AppColors.bronze, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.clientName,
                          style:
                              AppTextStyles.labelLg.copyWith(fontSize: 15)),
                      Text(project.roomStyle,
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 18, color: AppColors.textHint),
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Budget bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Budget',
                    style: AppTextStyles.bodySm
                        .copyWith(color: AppColors.textSecondary)),
                Text(
                    '${_fmt(project.spentBudget)} / ${_fmt(project.budget)} EGP',
                    style: AppTextStyles.labelMd
                        .copyWith(color: AppColors.bronzeLight, fontSize: 11)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 5,
                backgroundColor: AppColors.inkMid,
                color: pct > 0.9
                    ? AppColors.error
                    : pct > 0.7
                        ? AppColors.bronze
                        : AppColors.bronzeLight,
              ),
            ),
            const SizedBox(height: 10),
            // Meta row
            Row(
              children: [
                _Tag(label: '${project.savedDesignConcepts.length} designs'),
                const SizedBox(width: 8),
                _Tag(label: '${project.productIds.length} items'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        title: Text('Delete Project',
            style: AppTextStyles.displayMd.copyWith(fontSize: 16)),
        content: Text('Remove ${project.clientName}\'s project?',
            style: AppTextStyles.bodyMd),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(_),
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.textSecondary))),
          TextButton(
            onPressed: () {
              Navigator.pop(_);
              onDelete();
            },
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.inkMid,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: AppTextStyles.labelSm.copyWith(
              color: AppColors.textSecondary, fontSize: 10)),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────
class _EmptyWorkspaces extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyWorkspaces({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppColors.bronze.withOpacity(0.3), width: 1),
              ),
              child: const Icon(Icons.folder_open_rounded,
                  size: 36, color: AppColors.bronze),
            ),
            const SizedBox(height: 20),
            Text('No Projects Yet',
                style: AppTextStyles.displayMd.copyWith(fontSize: 20)),
            const SizedBox(height: 8),
            const Text(
              'Create your first client workspace\nto start tracking designs & budgets.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.bronze,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Create Project',
                    style: AppTextStyles.labelLg
                        .copyWith(color: AppColors.ink)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Create Project Dialog ─────────────────────────────────────────────────────
class _CreateProjectDialog extends StatefulWidget {
  final String userId;
  const _CreateProjectDialog({required this.userId});
  @override
  State<_CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<_CreateProjectDialog> {
  final _clientCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  String _roomStyle = 'Modern';

  static const _styles = [
    'Modern', 'Classic', 'Minimalist', 'Bohemian',
    'Industrial', 'Scandinavian', 'Contemporary',
  ];

  @override
  void dispose() {
    _clientCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surfaceElevated,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New Project',
                style: AppTextStyles.displayMd.copyWith(fontSize: 18)),
            const SizedBox(height: 20),
            _Field(controller: _clientCtrl, label: 'Client Name'),
            const SizedBox(height: 12),
            _Field(
              controller: _budgetCtrl,
              label: 'Budget (EGP)',
              inputType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            // Room style picker
            Text('Room Style',
                style: AppTextStyles.labelMd
                    .copyWith(color: AppColors.textSecondary, fontSize: 11)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _styles.map((s) {
                final sel = s == _roomStyle;
                return GestureDetector(
                  onTap: () => setState(() => _roomStyle = s),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.bronze
                          : AppColors.inkMid,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: sel
                              ? AppColors.bronze
                              : AppColors.surfaceBorder),
                    ),
                    child: Text(s,
                        style: AppTextStyles.labelSm.copyWith(
                          color: sel ? AppColors.ink : AppColors.textSecondary,
                          fontSize: 11,
                        )),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.inkMid,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: Center(
                        child: Text('Cancel',
                            style: AppTextStyles.labelLg.copyWith(
                                color: AppColors.textSecondary)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: _submit,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.bronze,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text('Create',
                            style: AppTextStyles.labelLg
                                .copyWith(color: AppColors.ink)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    final name = _clientCtrl.text.trim();
    final budget = double.tryParse(_budgetCtrl.text.trim()) ?? 0;
    if (name.isEmpty) return;

    final project = ClientProject(
      id: '',
      clientName: name,
      roomStyle: _roomStyle,
      budget: budget,
      createdAt: DateTime.now(),
      ownerId: widget.userId,
    );
    context.read<ProBloc>().add(ProProjectCreated(project));
    Navigator.pop(context);
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType inputType;
  const _Field({
    required this.controller,
    required this.label,
    this.inputType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppTextStyles.labelMd
                .copyWith(color: AppColors.textSecondary, fontSize: 11)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: inputType,
          style: AppTextStyles.labelLg.copyWith(fontSize: 14),
          cursorColor: AppColors.bronze,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.inkMid,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.surfaceBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.surfaceBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.bronze, width: 1.5),
            ),
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }
}
