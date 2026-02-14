import 'dart:math';
import 'package:flutter/material.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/dashboard/domain/models/glucose_reading.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class GlucoseDial extends StatelessWidget {
  final GlucoseReading reading;

  const GlucoseDial({super.key, required this.reading});

  @override
  Widget build(BuildContext context) {
    return NeumorphicCard(
      width: 250,
      height: 250,
      padding: const EdgeInsets.all(20),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(200, 200),
            painter: _DialPainter(
              value: reading.value,
              isDark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'GLUCOSE',
                style: TextStyle(
                  color: AppColors.getTextSecondary(
                    Theme.of(context).brightness == Brightness.dark,
                  ),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                reading.value.toStringAsFixed(0),
                style: TextStyle(
                  color: AppColors.getTextPrimary(
                    Theme.of(context).brightness == Brightness.dark,
                  ),
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'mg/dL',
                style: TextStyle(
                  color: AppColors.getTextSecondary(
                    Theme.of(context).brightness == Brightness.dark,
                  ),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  final double value;
  final bool isDark;

  _DialPainter({required this.value, this.isDark = false});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background Arc
    final bgPaint = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.1)
          : Colors.grey.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      135 * pi / 180,
      270 * pi / 180,
      false,
      bgPaint,
    );

    // Value Arc
    final normalizedValue = ((value - 40) / (300 - 40)).clamp(0.0, 1.0);
    final sweepAngle = 270 * pi / 180 * normalizedValue;

    final valuePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;

    if (isDark) {
      // Neon Gradient for Dark Mode
      final rect = Rect.fromCircle(center: center, radius: radius);
      valuePaint.shader = const SweepGradient(
        startAngle: 135 * pi / 180,
        endAngle: (135 + 270) * pi / 180,
        colors: [AppColors.neonCyan, AppColors.primaryAccent],
        transform: GradientRotation(0), // Align if needed
      ).createShader(rect);

      // Outer Glow (Simulated by drawing simplified shadow first or using MaskFilter on a separate layer)
      // Note: MaskFilter.blur works on the paint itself.
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15
        ..strokeCap = StrokeCap.round
        ..shader = valuePaint.shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        135 * pi / 180,
        sweepAngle,
        false,
        glowPaint,
      );
    } else {
      // Standard Logic for Light Mode
      Color arcColor = AppColors.success;
      if (value < 70 || value > 140) arcColor = AppColors.warning;
      if (value < 50 || value > 250) arcColor = AppColors.danger;
      valuePaint.color = arcColor;
    }

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      135 * pi / 180,
      sweepAngle,
      false,
      valuePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
