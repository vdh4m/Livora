import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livora/features/home/presentation/bloc/home_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/client_project.dart';
import '../bloc/pro_bloc.dart';
import '../bloc/pro_event.dart';
import '../bloc/pro_state.dart';
import 'pitch_mode_page.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/domain/entities/product.dart';

class ProjectDetailPage extends StatefulWidget {
  final ClientProject project;
  final String userId;
  const ProjectDetailPage(
      {super.key, required this.project, required this.userId});

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  late TextEditingController _notesCtrl;
  late ClientProject _project;

  @override
  void initState() {
    super.initState();
    // Always start with the freshest snapshot from ProBloc state
    // (catches updates made while this page wasn't visible, e.g. from AR viewer)
    final proState = context.read<ProBloc>().state;
    final latest = proState.projects
        .where((p) => p.id == widget.project.id)
        .firstOrNull;
    _project = latest ?? widget.project;
    _notesCtrl = TextEditingController(text: _project.notes);
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  String _fmt(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProBloc, ProState>(
      listener: (context, state) {
        // Sync if updated from outside
        final updated = state.projects
            .where((p) => p.id == _project.id)
            .firstOrNull;
        if (updated != null && updated != _project) {
          setState(() => _project = updated);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.ink,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.textSecondary, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(_project.clientName,
              style: AppTextStyles.displayMd.copyWith(fontSize: 18)),
          centerTitle: true,
          actions: [
            // ── Launch Pitch Mode ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PitchModePage(project: _project),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.bronze,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.present_to_all_rounded,
                          size: 14, color: AppColors.ink),
                      const SizedBox(width: 4),
                      Text('Pitch',
                          style: AppTextStyles.labelSm
                              .copyWith(color: AppColors.ink, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          children: [
            // ── Style badge ─────────────────────────────────────────
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.bronze.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.bronze.withOpacity(0.3)),
                ),
                child: Text(_project.roomStyle,
                    style: AppTextStyles.labelMd
                        .copyWith(color: AppColors.bronzeLight)),
              ),
            ),
            const SizedBox(height: 24),

            // ── Budget tracking ──────────────────────────────────────
            const _SectionTitle(title: 'Budget Tracking'),
            const SizedBox(height: 12),
            _BudgetCard(project: _project, fmt: _fmt),
            const SizedBox(height: 28),

            // ── Saved designs ────────────────────────────────────────
            _SectionTitle(
              title: 'Saved Designs',
              badge: _project.savedDesignConcepts.length,
            ),
            const SizedBox(height: 12),
            if (_project.savedDesignConcepts.isEmpty)
              const _EmptySection(label: 'No design concepts saved yet')
            else
              SizedBox(
                height: 140,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _project.savedDesignConcepts.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _project.savedDesignConcepts[i],
                      width: 180,
                      height: 140,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 180,
                        height: 140,
                        color: AppColors.inkMid,
                        child: const Icon(Icons.broken_image_outlined,
                            color: AppColors.textHint),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 28),

            // ── Product list ─────────────────────────────────────────
            _SectionTitle(
              title: 'Product List',
              badge: _project.productIds.length,
            ),
            const SizedBox(height: 12),
            if (_project.productIds.isEmpty)
              const _EmptySection(label: 'No products linked yet')
            else
              // Look up product names — rebuilds automatically when HomeBloc loads
              BlocBuilder<HomeBloc, HomeState>(
                buildWhen: (prev, next) =>
                    prev.products.length != next.products.length ||
                    prev.status != next.status,
                builder: (ctx, homeState) {
                  final Map<String, Product> productMap = {
                    for (final p in homeState.products) p.id: p,
                  };
                  return Column(
                    children: List.generate(
                      _project.productIds.length,
                      (i) {
                        final id = _project.productIds[i];
                        final product = productMap[id];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.surfaceBorder),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: product?.imageUrl != null
                                      ? Image.network(
                                          product!.imageUrl,
                                          width: 36,
                                          height: 36,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(Icons.chair_outlined,
                                                  size: 18,
                                                  color: AppColors.bronze),
                                        )
                                      : const Icon(Icons.chair_outlined,
                                          size: 18, color: AppColors.bronze),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product?.name ?? id,
                                        style: AppTextStyles.labelMd
                                            .copyWith(fontSize: 12),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (product != null)
                                        Text(
                                          '${product.price.toStringAsFixed(0)} EGP',
                                          style: AppTextStyles.bodySm.copyWith(
                                            color: AppColors.bronze,
                                            fontSize: 10,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            const SizedBox(height: 28),

            // ── Notes ────────────────────────────────────────────────
            const _SectionTitle(title: 'Client Notes'),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              maxLines: 5,
              style: AppTextStyles.bodyMd,
              cursorColor: AppColors.bronze,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surfaceElevated,
                hintText: 'Write notes about client preferences...',
                hintStyle:
                    AppTextStyles.bodyMd.copyWith(color: AppColors.textHint),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.surfaceBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.surfaceBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.bronze, width: 1.5),
                ),
              ),
              onChanged: (v) {
                final updated = _project.copyWith(notes: v);
                context.read<ProBloc>().add(ProProjectUpdated(updated));
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Budget Card ───────────────────────────────────────────────────────────────
class _BudgetCard extends StatelessWidget {
  final ClientProject project;
  final String Function(double) fmt;
  const _BudgetCard({required this.project, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final pct = project.budgetUsedPercent;
    final remaining = project.budget - project.spentBudget;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _BudgetStat(
                  label: 'Total', value: '${fmt(project.budget)} EGP'),
              _BudgetStat(
                  label: 'Spent',
                  value: '${fmt(project.spentBudget)} EGP',
                  color: AppColors.error),
              _BudgetStat(
                  label: 'Remaining',
                  value: '${fmt(remaining)} EGP',
                  color: AppColors.bronzeLight),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 8,
              backgroundColor: AppColors.inkMid,
              color: pct > 0.9
                  ? AppColors.error
                  : pct > 0.7
                      ? AppColors.bronze
                      : AppColors.bronzeLight,
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text('${(pct * 100).toStringAsFixed(0)}% used',
                style: AppTextStyles.bodySm
                    .copyWith(color: AppColors.textSecondary, fontSize: 10)),
          ),
        ],
      ),
    );
  }
}

class _BudgetStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _BudgetStat({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: AppTextStyles.labelLg.copyWith(
                fontSize: 13, color: color ?? AppColors.textPrimary)),
        const SizedBox(height: 2),
        Text(label,
            style: AppTextStyles.bodySm
                .copyWith(color: AppColors.textHint, fontSize: 10)),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final int? badge;
  const _SectionTitle({required this.title, this.badge});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title,
            style: AppTextStyles.labelSm.copyWith(letterSpacing: 1.2)),
        if (badge != null && badge! > 0) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.bronze,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('$badge',
                style: AppTextStyles.labelSm
                    .copyWith(color: AppColors.ink, fontSize: 9)),
          ),
        ],
      ],
    );
  }
}

class _EmptySection extends StatelessWidget {
  final String label;
  const _EmptySection({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Center(
        child: Text(label,
            style: AppTextStyles.bodySm
                .copyWith(color: AppColors.textHint)),
      ),
    );
  }
}
