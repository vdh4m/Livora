import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/client_project.dart';

/// Full-screen client-facing presentation — no prices, clean UI.
class PitchModePage extends StatefulWidget {
  final ClientProject project;
  const PitchModePage({super.key, required this.project});

  @override
  State<PitchModePage> createState() => _PitchModePageState();
}

class _PitchModePageState extends State<PitchModePage> {
  final _pageCtrl = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    // Hide status bar for immersive feel
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _pageCtrl.dispose();
    super.dispose();
  }

  List<String> get _slides => widget.project.savedDesignConcepts;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Slide content ───────────────────────────────────────
          if (_slides.isEmpty)
            _EmptyPitch(clientName: widget.project.clientName)
          else
            PageView.builder(
              controller: _pageCtrl,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (_, i) => _DesignSlide(
                imageUrl: _slides[i],
                clientName: widget.project.clientName,
                roomStyle: widget.project.roomStyle,
                slideIndex: i,
                totalSlides: _slides.length,
              ),
            ),

          // ── Top bar ─────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Livora branding (client-facing)
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.bronze,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.home_work_outlined,
                            size: 15, color: AppColors.ink),
                      ),
                      const SizedBox(width: 8),
                      Text('LIVORA',
                          style: AppTextStyles.displayMd.copyWith(
                              fontSize: 16,
                              color: Colors.white,
                              letterSpacing: 1.5)),
                    ],
                  ),
                  // Close
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded,
                          size: 18, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Page indicator dots ─────────────────────────────────
          if (_slides.length > 1)
            Positioned(
              bottom: 48,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _currentPage ? 24 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: i == _currentPage
                          ? AppColors.bronze
                          : Colors.white.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),

          // ── Swipe hint (first view only) ─────────────────────────
          if (_slides.length > 1 && _currentPage == 0)
            Positioned(
              bottom: 80,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.swipe_rounded,
                      size: 14, color: Colors.white54),
                  const SizedBox(width: 6),
                  Text('Swipe to explore designs',
                      style: AppTextStyles.bodySm
                          .copyWith(color: Colors.white54, fontSize: 11)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ── Design Slide ──────────────────────────────────────────────────────────────
class _DesignSlide extends StatelessWidget {
  final String imageUrl;
  final String clientName;
  final String roomStyle;
  final int slideIndex;
  final int totalSlides;

  const _DesignSlide({
    required this.imageUrl,
    required this.clientName,
    required this.roomStyle,
    required this.slideIndex,
    required this.totalSlides,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Full-screen image
        Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFF1A1410),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.image_not_supported_outlined,
                      color: AppColors.textHint, size: 48),
                  const SizedBox(height: 12),
                  Text('Design ${slideIndex + 1}',
                      style: AppTextStyles.bodyMd),
                ],
              ),
            ),
          ),
        ),
        // Gradient overlay at bottom
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.7),
                ],
                stops: const [0.55, 1.0],
              ),
            ),
          ),
        ),
        // Bottom caption — NO prices
        Positioned(
          left: 24,
          right: 24,
          bottom: 90,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$roomStyle Design for $clientName',
                style: AppTextStyles.displayMd.copyWith(
                    fontSize: 22, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                '${slideIndex + 1} of $totalSlides',
                style: AppTextStyles.bodySm
                    .copyWith(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Empty Pitch State ─────────────────────────────────────────────────────────
class _EmptyPitch extends StatelessWidget {
  final String clientName;
  const _EmptyPitch({required this.clientName});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.collections_outlined,
                size: 64, color: AppColors.textHint),
            const SizedBox(height: 20),
            Text('No Designs to Present',
                style: AppTextStyles.displayMd.copyWith(
                    fontSize: 22, color: Colors.white)),
            const SizedBox(height: 10),
            Text(
              'Add saved design concepts to\n$clientName\'s project first.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd
                  .copyWith(color: Colors.white60),
            ),
          ],
        ),
      ),
    );
  }
}
