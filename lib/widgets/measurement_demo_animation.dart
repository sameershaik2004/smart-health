import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class MeasurementDemoAnimation extends StatefulWidget {
  const MeasurementDemoAnimation({super.key});

  @override
  State<MeasurementDemoAnimation> createState() =>
      _MeasurementDemoAnimationState();
}

class _MeasurementDemoAnimationState extends State<MeasurementDemoAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final isWaist = _controller.value < 0.5;

        return Container(
          height: 300,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _MeasuringFigurePainter(
                    isWaist: isWaist,
                    pulse: _controller.value,
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 14,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      isWaist ? 'WAIST DEMO' : 'NECK DEMO',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Text(
                  isWaist
                      ? 'Keep the tape level around your waist.'
                      : 'Wrap the tape gently around your neck.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MeasuringFigurePainter extends CustomPainter {
  const _MeasuringFigurePainter({
    required this.isWaist,
    required this.pulse,
  });

  final bool isWaist;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    const designSize = Size(320, 280);

    final scale = math.min(
      size.width / designSize.width,
      size.height / designSize.height,
    );

    canvas.save();
    canvas.translate(
      (size.width - designSize.width * scale) / 2,
      (size.height - designSize.height * scale) / 2,
    );
    canvas.scale(scale);

    const skinColor = Color(0xFFDDA47F);
    const skinShadeColor = Color(0xFFC88762);

    final skinPaint = Paint()..color = skinColor;
    final skinShadePaint = Paint()..color = skinShadeColor;

    final outlinePaint = Paint()
      ..color = const Color(0xFF8C563F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final tapeColor = AppColors.accent.withValues(
      alpha: 0.8 + (math.sin(pulse * math.pi * 2) * 0.2),
    );

    final tapePaint = Paint()
      ..color = tapeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;

    final tapeY = isWaist ? 158.0 : 68.0;
    final tapeWidth = isWaist ? 126.0 : 72.0;

    // Back of the measuring tape.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(160, tapeY),
        width: tapeWidth,
        height: 22,
      ),
      tapePaint,
    );

    // Legs.
    final limbPaint = Paint()
      ..color = skinColor
      ..strokeWidth = 31
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      const Offset(143, 168),
      const Offset(134, 242),
      limbPaint,
    );
    canvas.drawLine(
      const Offset(177, 168),
      const Offset(186, 242),
      limbPaint,
    );

    // Bent arms and upper-arm muscles.
    limbPaint.strokeWidth = 25;
    canvas.drawLine(
      const Offset(122, 91),
      const Offset(91, 108),
      limbPaint,
    );
    canvas.drawLine(
      const Offset(91, 108),
      const Offset(105, 129),
      limbPaint,
    );
    canvas.drawLine(
      const Offset(198, 91),
      const Offset(229, 108),
      limbPaint,
    );
    canvas.drawLine(
      const Offset(229, 108),
      const Offset(215, 129),
      limbPaint,
    );

    canvas.drawOval(
      const Rect.fromLTWH(79, 98, 25, 33),
      skinShadePaint,
    );
    canvas.drawOval(
      const Rect.fromLTWH(216, 98, 25, 33),
      skinShadePaint,
    );

    // Torso.
    final torsoPath = Path()
      ..moveTo(126, 70)
      ..cubicTo(111, 73, 104, 86, 107, 103)
      ..lineTo(114, 143)
      ..cubicTo(116, 153, 126, 159, 139, 163)
      ..lineTo(143, 192)
      ..lineTo(177, 192)
      ..lineTo(181, 163)
      ..cubicTo(194, 159, 204, 153, 206, 143)
      ..lineTo(213, 103)
      ..cubicTo(216, 86, 209, 73, 194, 70)
      ..cubicTo(183, 67, 174, 72, 160, 72)
      ..cubicTo(146, 72, 137, 67, 126, 70)
      ..close();

    canvas.drawPath(torsoPath, skinPaint);
    canvas.drawPath(torsoPath, outlinePaint);

    // Neck and head.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(145, 53, 30, 31),
        const Radius.circular(9),
      ),
      skinShadePaint,
    );
    canvas.drawCircle(const Offset(160, 37), 24, skinPaint);
    canvas.drawCircle(const Offset(160, 37), 24, outlinePaint);

    // Simple chest and abdominal definition.
    final detailPaint = Paint()
      ..color = skinShadeColor
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      const Offset(160, 101),
      const Offset(160, 150),
      detailPaint,
    );
    canvas.drawLine(
      const Offset(137, 127),
      const Offset(183, 127),
      detailPaint,
    );
    canvas.drawLine(
      const Offset(145, 139),
      const Offset(175, 139),
      detailPaint,
    );
    canvas.drawLine(
      const Offset(147, 149),
      const Offset(173, 149),
      detailPaint,
    );

    // Front of the tape appears over the body.
    final frontWidth = isWaist ? 43.0 : 20.0;
    tapePaint.strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(160 - frontWidth, tapeY),
      Offset(160 + frontWidth, tapeY),
      tapePaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MeasuringFigurePainter oldDelegate) {
    return oldDelegate.isWaist != isWaist || oldDelegate.pulse != pulse;
  }
}