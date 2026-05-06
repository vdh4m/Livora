import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Livora wordmark + chair icon mark
class LivoraLogo extends StatelessWidget {
  final double size;
  final bool showTagline;

  const LivoraLogo({
    super.key,
    this.size = 1.0,
    this.showTagline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(40 * size, 40 * size),
          painter: _LogoMarkPainter(),
        ),
        SizedBox(height: 12 * size),
        Text(
          'LIVORA',
          style: TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontSize: 26 * size,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: 6.0,
          ),
        ),
        if (showTagline) ...[
          SizedBox(height: 6 * size),
          Text(
            'DESIGN YOUR SPACE',
            style: AppTextStyles.labelSm.copyWith(
              letterSpacing: 3.0,
              fontSize: 9 * size,
              color: AppColors.bronzeLight,
            ),
          ),
        ],
      ],
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final creamPaint = Paint()
      ..color = AppColors.cream
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final bronzePaint = Paint()
      ..color = AppColors.bronze
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Chair back (vertical)
    canvas.drawLine(Offset(w * .25, h * .08), Offset(w * .25, h * .72), creamPaint);
    // Chair seat (horizontal)
    canvas.drawLine(Offset(w * .25, h * .72), Offset(w * .82, h * .72), creamPaint);
    // Chair front leg
    canvas.drawLine(Offset(w * .72, h * .72), Offset(w * .72, h * .92), creamPaint);
    // Bronze cap — top of chair back
    canvas.drawLine(Offset(w * .14, h * .08), Offset(w * .36, h * .08), bronzePaint);
    // Bronze accent — armrest hint
    canvas.drawLine(
      Offset(w * .25, h * .56),
      Offset(w * .72, h * .56),
      bronzePaint..color = AppColors.bronze.withOpacity(0.45)..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
