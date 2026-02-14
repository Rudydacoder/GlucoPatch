import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:glucopatch/features/scan/domain/models/scan_state.dart';

class AmpuleCrossSection extends StatefulWidget {
  final ScanState scanState;

  const AmpuleCrossSection({super.key, required this.scanState});

  @override
  State<AmpuleCrossSection> createState() => _AmpuleCrossSectionState();
}

class _AmpuleCrossSectionState extends State<AmpuleCrossSection>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _flowController;
  late AnimationController _reactionController;
  late AnimationController _rippleController;

  final List<_Particle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _flowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _reactionController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    // Initialize "Chemical Cloud" particles
    for (int i = 0; i < 40; i++) {
      _particles.add(_Particle());
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _flowController.dispose();
    _reactionController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(AmpuleCrossSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scanState.phase != oldWidget.scanState.phase) {
      if (widget.scanState.phase == ScanPhase.reaction) {
        _reactionController.forward(from: 0);
      } else {
        _reactionController.reset();
      }
    }
  }

  void _updateParticles() {
    if (widget.scanState.phase == ScanPhase.reaction) {
      for (var p in _particles) {
        p.update(_random);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1:1.5 Aspect Ratio Enforcement
    return AspectRatio(
      aspectRatio: 1 / 1.5,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _pulseController,
          _flowController,
          _reactionController,
          _rippleController,
        ]),
        builder: (context, child) {
          _updateParticles();
          return CustomPaint(
            painter: _MedicalTechAmpulePainter(
              scanState: widget.scanState,
              pulseValue: _pulseController.value,
              flowValue: _flowController.value,
              reactionValue: _reactionController.value,
              rippleValue: _rippleController.value,
              particles: _particles,
              isDark: Theme.of(context).brightness == Brightness.dark,
            ),
          );
        },
      ),
    );
  }
}

class _Particle {
  double x = 0;
  double y = 0;
  double size = 0;
  double speed = 0;
  double opacity = 0;

  _Particle() {
    reset();
  }

  void reset() {
    final random = math.Random();
    x = random.nextDouble(); // 0.0 to 1.0 (relative width)
    y = 1.0 + random.nextDouble() * 0.2; // Start slightly below bottom
    size = 2 + random.nextDouble() * 3;
    speed = 0.005 + random.nextDouble() * 0.01; // Slower, cloud-like rise
    opacity = 0;
  }

  void update(math.Random random) {
    y -= speed;
    x += (math.sin(y * 10) * 0.01); // Gentle drift

    // Fade in then out
    if (y > 0.8) {
      opacity = (1.0 - y) * 5;
      if (opacity > 1) opacity = 1;
    } else if (y < 0.2) {
      opacity = y * 5;
    } else {
      opacity = 1.0;
    }

    if (y < 0) reset();
  }
}

class _MedicalTechAmpulePainter extends CustomPainter {
  final ScanState scanState;
  final double pulseValue;
  final double flowValue;
  final double reactionValue;
  final double rippleValue;
  final List<_Particle> particles;
  final bool isDark;

  _MedicalTechAmpulePainter({
    required this.scanState,
    required this.pulseValue,
    required this.flowValue,
    required this.reactionValue,
    required this.rippleValue,
    required this.particles,
    this.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final w = size.width;
    final h = size.height;

    // Medical-Tech Palette
    final glassColor = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.white.withOpacity(0.1);
    final glassBorder = isDark
        ? Colors.white.withOpacity(0.2)
        : Colors.white.withOpacity(0.3);

    // --- LAYERS ---

    // 1. BACK GLASS (Frosted)
    _drawGlassChamber(
      canvas,
      center,
      w,
      h,
      glassColor,
      glassBorder,
      isFront: false,
    );

    // 2. INTERNAL COMPONENTS
    _drawBrushedGoldElectrodes(canvas, center, w, h);
    _drawPilocarpineMesh(canvas, center, w, h);
    _drawHydrogelSponge(canvas, center, w, h);

    // 3. FLUID & PHYSICS
    _drawPhysicsLiquid(canvas, center, w, h);

    // 4. ACTIVE EFFECTS
    if (scanState.phase == ScanPhase.reaction) {
      _drawChemicalCloud(canvas, center, w, h);
    }
    if (scanState.phase == ScanPhase.processing ||
        scanState.phase == ScanPhase.completed) {
      _drawPulseRipple(canvas, center, w, h);
    }
    if (scanState.phase == ScanPhase.sweatInduction) {
      _drawSweatDroplets(canvas, center, w, h);
    }

    // 5. FRONT GLASS (Shine/Reflection)
    _drawGlassChamber(
      canvas,
      center,
      w,
      h,
      glassColor,
      glassBorder,
      isFront: true,
    );
  }

  // --- COMPONENT PAINTERS ---

  void _drawGlassChamber(
    Canvas canvas,
    Offset center,
    double w,
    double h,
    Color fill,
    Color border, {
    required bool isFront,
  }) {
    final RRect ampuleShape = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: w * 0.8, height: h * 0.9),
      const Radius.circular(30),
    );

    if (!isFront) {
      // Frosted Glass Effect (Blur + Fill)
      final paint = Paint()
        ..color = fill
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          3.0,
        ); // 0.4 equiv scaling? using 3.0 for visible blur
      canvas.drawRRect(ampuleShape, paint);

      // Inner Shadow for depth
      // (Simplified: darker border on inside)
    } else {
      // Front Hardware Border
      final borderPaint = Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRRect(ampuleShape, borderPaint);

      // Specular Highlights (Shine Lines)
      final shinePaint = Paint()
        ..shader = ui.Gradient.linear(
          Offset(center.dx - w * 0.3, center.dy - h * 0.4),
          Offset(center.dx - w * 0.3, center.dy + h * 0.4),
          [
            Colors.white.withOpacity(0),
            Colors.white.withOpacity(0.4),
            Colors.white.withOpacity(0),
          ],
          [0.0, 0.5, 1.0],
        );
      canvas.drawRect(
        Rect.fromLTWH(center.dx - w * 0.35, center.dy - h * 0.4, 4, h * 0.8),
        shinePaint,
      );

      // Secondary thinner shine
      canvas.drawRect(
        Rect.fromLTWH(center.dx + w * 0.35, center.dy - h * 0.3, 2, h * 0.6),
        shinePaint,
      );
    }
  }

  void _drawBrushedGoldElectrodes(
    Canvas canvas,
    Offset center,
    double w,
    double h,
  ) {
    final topY = center.dy - h * 0.45 + 40;

    // Brushed Metal Shader
    final shader = ui.Gradient.linear(
      Offset(center.dx - w / 2, topY),
      Offset(center.dx + w / 2, topY),
      [
        const Color(0xFFC5A035), // Dark Gold
        const Color(0xFFFFD700), // Bright Gold
        const Color(0xFFE5C100), // Med Gold
        const Color(0xFFC5A035),
      ],
      [0.0, 0.45, 0.55, 1.0], // Sharp transition for "brushed" look
    );

    final paint = Paint()..shader = shader;

    // Upper Electrode Plate
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, topY),
        width: w * 0.7,
        height: 15,
      ),
      paint,
    );

    // Connections
    final wirePaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(center.dx - w * 0.2, topY),
      Offset(center.dx - w * 0.2, topY - 50),
      wirePaint,
    );
    canvas.drawLine(
      Offset(center.dx + w * 0.2, topY),
      Offset(center.dx + w * 0.2, topY - 50),
      wirePaint,
    );
  }

  void _drawPilocarpineMesh(Canvas canvas, Offset center, double w, double h) {
    final y = center.dy - h * 0.25;
    final rect = Rect.fromCenter(
      center: Offset(center.dx, y),
      width: w * 0.6,
      height: 25,
    );

    // Mesh Texture (Cross-hatch pattern simulated with dots/lines)
    final paint = Paint()..color = Colors.grey.shade300;
    canvas.drawRect(rect, paint);

    final meshPaint = Paint()
      ..color = Colors.grey.shade500
      ..strokeWidth = 1;
    // Draw grid
    for (double i = rect.left; i < rect.right; i += 5) {
      canvas.drawLine(Offset(i, rect.top), Offset(i, rect.bottom), meshPaint);
    }
    for (double i = rect.top; i < rect.bottom; i += 5) {
      canvas.drawLine(Offset(rect.left, i), Offset(rect.right, i), meshPaint);
    }
  }

  void _drawHydrogelSponge(Canvas canvas, Offset center, double w, double h) {
    final y = center.dy;
    final rect = Rect.fromCenter(
      center: Offset(center.dx, y),
      width: w * 0.6,
      height: 20,
    );

    // Sponge Texture: Noise-like dots
    final paint = Paint()..color = const Color(0xFFE3F2FD); // Very light blue
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(5)),
      paint,
    );

    // Pores
    final porePaint = Paint()..color = Colors.blue.withOpacity(0.3);
    math.Random rnd = math.Random(12345); // Fixed seed for texture stability
    for (int i = 0; i < 50; i++) {
      double px = rect.left + rnd.nextDouble() * rect.width;
      double py = rect.top + rnd.nextDouble() * rect.height;
      canvas.drawCircle(Offset(px, py), 1.5, porePaint);
    }
  }

  void _drawPhysicsLiquid(Canvas canvas, Offset center, double w, double h) {
    // Liquid fills bottom chamber
    final bottomY = center.dy + h * 0.45 - 5;
    final chamberHeight = h * 0.35;

    // Calculate fill level
    double progress = 0;
    if (scanState.phase == ScanPhase.collection)
      progress = scanState.progress;
    else if (scanState.phase.index > ScanPhase.collection.index)
      progress = 1.0;

    if (progress <= 0) return;

    final currentH = chamberHeight * progress;
    final surfaceY = bottomY - currentH;

    final path = Path();
    path.moveTo(center.dx - w * 0.35, bottomY);
    path.lineTo(center.dx - w * 0.35, surfaceY);

    // Surface Tension Wobble
    final waveAmp = (scanState.phase == ScanPhase.collection) ? 2.0 : 0.5;
    final waveFreq = flowValue * 2 * math.pi;

    for (double x = 0; x <= w * 0.7; x += 2) {
      double dx = center.dx - w * 0.35 + x;
      double dy = surfaceY + math.sin((x / 30) + waveFreq) * waveAmp;
      path.lineTo(dx, dy);
    }

    path.lineTo(center.dx + w * 0.35, bottomY);
    path.close();

    // Color Transition: Blue -> Gold
    Color fluidColor = Colors.lightBlueAccent;
    if (scanState.phase == ScanPhase.reaction) {
      fluidColor = Color.lerp(
        Colors.lightBlueAccent,
        const Color(0xFFFFD700),
        reactionValue,
      )!;
    } else if (scanState.phase == ScanPhase.completed) {
      fluidColor = const Color(0xFFFFD700);
    }

    // Neon Boost for Dark Mode
    if (isDark) {
      fluidColor = fluidColor.withOpacity(1.0); // Ensure full opacity base
      // You could mix in some white or neon green/cyan if desired, but brightness is key
    }

    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(center.dx, surfaceY),
        Offset(center.dx, bottomY),
        [
          fluidColor.withOpacity(isDark ? 0.9 : 0.9),
          fluidColor.withOpacity(isDark ? 0.8 : 0.6),
        ],
      );

    if (isDark) {
      paint.maskFilter = const MaskFilter.blur(
        BlurStyle.solid,
        8,
      ); // Inner Glow
    }

    canvas.drawPath(path, paint);
  }

  void _drawChemicalCloud(Canvas canvas, Offset center, double w, double h) {
    final bottomY = center.dy + h * 0.45;
    final topY = center.dy + h * 0.1; // Cloud rises to here

    for (var p in particles) {
      // Map abstract particle coords to screen
      // p.y is 0 (top) to 1 (bottom) ish
      double py = topY + (p.y * (bottomY - topY));
      double px = (center.dx - w * 0.3) + (p.x * w * 0.6); // Constrain width

      // Cloud Color
      Color cloudColor = Color.lerp(
        Colors.lightBlue.withOpacity(0.5),
        Colors.amber.withOpacity(0.8),
        reactionValue, // Particles turn gold over time
      )!;

      final paint = Paint()
        ..color = cloudColor.withOpacity(p.opacity * 0.6)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          2.0,
        ); // Soft cloud puffs

      if (py > topY && py < bottomY) {
        canvas.drawCircle(Offset(px, py), p.size, paint);
      }
    }
  }

  void _drawPulseRipple(Canvas canvas, Offset center, double w, double h) {
    // Radiate from center upwards
    final radius = (rippleValue * h * 0.8);
    final opacity = 1.0 - rippleValue;

    final paint = Paint()
      ..color = Colors.lightBlueAccent.withOpacity(opacity * 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, radius, paint);
  }

  void _drawSweatDroplets(Canvas canvas, Offset center, double w, double h) {
    // Originate FROM TOP (Skin) towards Hydrogel
    final topY = center.dy - h * 0.45; // Skin level
    final spongeY = center.dy;

    // Draw active "sweating"
    final paint = Paint()..color = Colors.blue.withOpacity(0.6);

    // Animated falling drop
    double dropY = topY + (flowValue * (spongeY - topY));

    // multiple drops
    canvas.drawCircle(Offset(center.dx - 10, dropY), 3, paint);
    canvas.drawCircle(
      Offset(center.dx + 10, dropY - 20 < topY ? topY : dropY - 20),
      2.5,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _MedicalTechAmpulePainter oldDelegate) => true;
}
