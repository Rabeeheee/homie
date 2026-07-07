import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated OLED-style face for the Homie AI device.
/// Uses CustomPaint + AnimationController for smooth mood transitions and blinking.
class HomieFaceWidget extends StatefulWidget {
  final String mood;
  final double size;

  const HomieFaceWidget({
    super.key,
    required this.mood,
    this.size = 160,
  });

  @override
  State<HomieFaceWidget> createState() => _HomieFaceWidgetState();
}

class _HomieFaceWidgetState extends State<HomieFaceWidget>
    with TickerProviderStateMixin {
  late AnimationController _blinkController;
  late AnimationController _moodController;
  late Animation<double> _blinkAnim;
  late Animation<double> _moodAnim;
  late Animation<double> _floatAnim;
  late AnimationController _floatController;

  String _previousMood = 'normal';

  @override
  void initState() {
    super.initState();
    _previousMood = widget.mood;

    // Blink controller
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _blinkAnim = Tween<double>(begin: 1.0, end: 0.05).animate(
      CurvedAnimation(parent: _blinkController, curve: Curves.easeInOut),
    );
    _startBlinkLoop();

    // Mood transition
    _moodController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _moodAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _moodController, curve: Curves.easeOutBack),
    );

    // Float animation
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  void _startBlinkLoop() async {
    while (mounted) {
      await Future.delayed(
        Duration(milliseconds: 2800 + math.Random().nextInt(2000)),
      );
      if (!mounted) break;
      await _blinkController.forward();
      await Future.delayed(const Duration(milliseconds: 80));
      if (!mounted) break;
      await _blinkController.reverse();
    }
  }

  @override
  void didUpdateWidget(HomieFaceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _previousMood = oldWidget.mood;
      _moodController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _blinkController.dispose();
    _moodController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_blinkAnim, _moodAnim, _floatAnim]),
      builder: (context, _) {
        return Transform.translate(
          offset: Offset(0, _floatAnim.value),
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _HomiesFacePainter(
              mood: widget.mood,
              blinkProgress: _blinkAnim.value,
              moodProgress: _moodAnim.value,
            ),
          ),
        );
      },
    );
  }
}

class _HomiesFacePainter extends CustomPainter {
  final String mood;
  final double blinkProgress;
  final double moodProgress;

  const _HomiesFacePainter({
    required this.mood,
    required this.blinkProgress,
    required this.moodProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    // Face circle
    final facePaint = Paint()
      ..color = const Color(0xFF111111)
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawCircle(Offset(cx, cy), r, facePaint);
    canvas.drawCircle(Offset(cx, cy), r, borderPaint);

    // Glow effect
    final glowPaint = Paint()
      ..color = const Color(0x22FFFFFF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 12);
    canvas.drawCircle(Offset(cx, cy), r, glowPaint);

    _drawFaceParts(canvas, size, cx, cy, r);
  }

  void _drawFaceParts(Canvas canvas, Size size, double cx, double cy, double r) {
    final eyePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final pupilPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    final mouthPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final eyeY = cy - r * 0.18;
    final eyeOffsetX = r * 0.32;
    final eyeW = r * 0.22;
    final eyeH = (r * 0.28) * blinkProgress;

    switch (mood.toLowerCase()) {
      case 'happy':
        _drawHappyFace(canvas, cx, cy, r, eyePaint, mouthPaint, eyeW, eyeH, eyeY, eyeOffsetX);
        break;
      case 'sad':
        _drawSadFace(canvas, cx, cy, r, eyePaint, pupilPaint, mouthPaint, eyeW, eyeH, eyeY, eyeOffsetX);
        break;
      case 'surprised':
        _drawSurprisedFace(canvas, cx, cy, r, eyePaint, pupilPaint, mouthPaint, eyeW, eyeH, eyeY, eyeOffsetX);
        break;
      case 'angry':
        _drawAngryFace(canvas, cx, cy, r, eyePaint, mouthPaint, eyeW, eyeH, eyeY, eyeOffsetX);
        break;
      case 'thinking':
        _drawThinkingFace(canvas, cx, cy, r, eyePaint, pupilPaint, mouthPaint, eyeW, eyeH, eyeY, eyeOffsetX);
        break;
      case 'wink':
        _drawWinkFace(canvas, cx, cy, r, eyePaint, mouthPaint, eyeW, eyeH, eyeY, eyeOffsetX);
        break;
      case 'love':
        _drawLoveFace(canvas, cx, cy, r, mouthPaint, eyeW, eyeH, eyeY, eyeOffsetX);
        break;
      case 'sleep':
        _drawSleepFace(canvas, cx, cy, r, eyePaint, mouthPaint, eyeW, eyeH, eyeY, eyeOffsetX);
        break;
      default:
        _drawNormalFace(canvas, cx, cy, r, eyePaint, pupilPaint, mouthPaint, eyeW, eyeH, eyeY, eyeOffsetX);
    }
  }

  void _drawNormalFace(Canvas canvas, double cx, double cy, double r,
      Paint eyePaint, Paint pupilPaint, Paint mouthPaint,
      double eyeW, double eyeH, double eyeY, double eyeOffsetX) {
    // Left eye
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - eyeOffsetX, eyeY), width: eyeW, height: eyeH), eyePaint);
    // Right eye
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + eyeOffsetX, eyeY), width: eyeW, height: eyeH), eyePaint);

    // Mouth – neutral line
    final mouthY = cy + r * 0.3;
    final path = Path()
      ..moveTo(cx - r * 0.22, mouthY)
      ..quadraticBezierTo(cx, mouthY + r * 0.04, cx + r * 0.22, mouthY);
    canvas.drawPath(path, mouthPaint);
  }

  void _drawHappyFace(Canvas canvas, double cx, double cy, double r,
      Paint eyePaint, Paint mouthPaint,
      double eyeW, double eyeH, double eyeY, double eyeOffsetX) {
    // Happy eyes (upward arcs = closed happy)
    final eyeArcPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx - eyeOffsetX, eyeY), width: eyeW * 1.1, height: eyeH * 1.2),
      math.pi, math.pi, false, eyeArcPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx + eyeOffsetX, eyeY), width: eyeW * 1.1, height: eyeH * 1.2),
      math.pi, math.pi, false, eyeArcPaint,
    );
    // Big smile
    final mouthY = cy + r * 0.26;
    final path = Path()
      ..moveTo(cx - r * 0.28, mouthY)
      ..quadraticBezierTo(cx, mouthY + r * 0.22, cx + r * 0.28, mouthY);
    canvas.drawPath(path, mouthPaint);
  }

  void _drawSadFace(Canvas canvas, double cx, double cy, double r,
      Paint eyePaint, Paint pupilPaint, Paint mouthPaint,
      double eyeW, double eyeH, double eyeY, double eyeOffsetX) {
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - eyeOffsetX, eyeY + r * 0.05), width: eyeW, height: eyeH), eyePaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + eyeOffsetX, eyeY + r * 0.05), width: eyeW, height: eyeH), eyePaint);
    // Frown
    final mouthY = cy + r * 0.38;
    final path = Path()
      ..moveTo(cx - r * 0.24, mouthY)
      ..quadraticBezierTo(cx, mouthY - r * 0.16, cx + r * 0.24, mouthY);
    canvas.drawPath(path, mouthPaint);
    // Tear
    final tearPaint = Paint()..color = const Color(0xFFAAAAAA)..style = PaintingStyle.fill;
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - eyeOffsetX, eyeY + r * 0.18), width: 4, height: 7), tearPaint);
  }

  void _drawSurprisedFace(Canvas canvas, double cx, double cy, double r,
      Paint eyePaint, Paint pupilPaint, Paint mouthPaint,
      double eyeW, double eyeH, double eyeY, double eyeOffsetX) {
    final bigEyeH = (r * 0.36) * blinkProgress;
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - eyeOffsetX, eyeY), width: eyeW * 1.15, height: bigEyeH * 1.15), eyePaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + eyeOffsetX, eyeY), width: eyeW * 1.15, height: bigEyeH * 1.15), eyePaint);
    // O mouth
    final mouthY = cy + r * 0.32;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, mouthY), width: r * 0.2, height: r * 0.24),
      mouthPaint,
    );
  }

  void _drawAngryFace(Canvas canvas, double cx, double cy, double r,
      Paint eyePaint, Paint mouthPaint,
      double eyeW, double eyeH, double eyeY, double eyeOffsetX) {
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - eyeOffsetX, eyeY), width: eyeW, height: eyeH), eyePaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + eyeOffsetX, eyeY), width: eyeW, height: eyeH), eyePaint);
    // Angry brows (lines going down toward center)
    final browPaint = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - eyeOffsetX - eyeW * 0.5, eyeY - eyeH * 0.9), Offset(cx - eyeOffsetX + eyeW * 0.3, eyeY - eyeH * 0.5), browPaint);
    canvas.drawLine(Offset(cx + eyeOffsetX + eyeW * 0.5, eyeY - eyeH * 0.9), Offset(cx + eyeOffsetX - eyeW * 0.3, eyeY - eyeH * 0.5), browPaint);
    // Angry frown
    final mouthY = cy + r * 0.38;
    final path = Path()
      ..moveTo(cx - r * 0.24, mouthY)
      ..quadraticBezierTo(cx, mouthY - r * 0.12, cx + r * 0.24, mouthY);
    canvas.drawPath(path, mouthPaint);
  }

  void _drawThinkingFace(Canvas canvas, double cx, double cy, double r,
      Paint eyePaint, Paint pupilPaint, Paint mouthPaint,
      double eyeW, double eyeH, double eyeY, double eyeOffsetX) {
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - eyeOffsetX, eyeY), width: eyeW, height: eyeH), eyePaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + eyeOffsetX, eyeY), width: eyeW, height: eyeH), eyePaint);
    // Pupils looking up-right
    canvas.drawCircle(Offset(cx - eyeOffsetX + 2, eyeY - 2), 3, pupilPaint);
    canvas.drawCircle(Offset(cx + eyeOffsetX + 2, eyeY - 2), 3, pupilPaint);
    // Squiggly mouth
    final mouthY = cy + r * 0.32;
    final path = Path()
      ..moveTo(cx - r * 0.18, mouthY)
      ..quadraticBezierTo(cx - r * 0.08, mouthY - 5, cx, mouthY)
      ..quadraticBezierTo(cx + r * 0.08, mouthY + 5, cx + r * 0.18, mouthY);
    canvas.drawPath(path, mouthPaint);
    // Thought dots
    final dotPaint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx + r * 0.42, cy - r * 0.15), 3, dotPaint);
    canvas.drawCircle(Offset(cx + r * 0.52, cy - r * 0.3), 4.5, dotPaint);
    canvas.drawCircle(Offset(cx + r * 0.62, cy - r * 0.47), 6, dotPaint);
  }

  void _drawWinkFace(Canvas canvas, double cx, double cy, double r,
      Paint eyePaint, Paint mouthPaint,
      double eyeW, double eyeH, double eyeY, double eyeOffsetX) {
    // Left eye normal
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - eyeOffsetX, eyeY), width: eyeW, height: eyeH), eyePaint);
    // Right eye wink (arc)
    final winkPaint = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx + eyeOffsetX, eyeY), width: eyeW, height: eyeH * 0.7),
      math.pi, math.pi, false, winkPaint,
    );
    // Smirk
    final mouthY = cy + r * 0.3;
    final path = Path()
      ..moveTo(cx - r * 0.1, mouthY)
      ..quadraticBezierTo(cx + r * 0.1, mouthY + r * 0.12, cx + r * 0.24, mouthY - r * 0.04);
    canvas.drawPath(path, mouthPaint);
  }

  void _drawLoveFace(Canvas canvas, double cx, double cy, double r,
      Paint mouthPaint, double eyeW, double eyeH, double eyeY, double eyeOffsetX) {
    // Draw hearts as eyes
    _drawHeart(canvas, Offset(cx - eyeOffsetX, eyeY), eyeW * 0.55);
    _drawHeart(canvas, Offset(cx + eyeOffsetX, eyeY), eyeW * 0.55);
    // Smile
    final mouthY = cy + r * 0.3;
    final path = Path()
      ..moveTo(cx - r * 0.26, mouthY)
      ..quadraticBezierTo(cx, mouthY + r * 0.18, cx + r * 0.26, mouthY);
    canvas.drawPath(path, mouthPaint);
  }

  void _drawHeart(Canvas canvas, Offset center, double size) {
    final paint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(center.dx, center.dy + size * 0.3);
    path.cubicTo(center.dx - size * 1.0, center.dy - size * 0.5, center.dx - size * 1.8, center.dy + size * 0.2, center.dx, center.dy + size * 1.2);
    path.cubicTo(center.dx + size * 1.8, center.dy + size * 0.2, center.dx + size * 1.0, center.dy - size * 0.5, center.dx, center.dy + size * 0.3);
    canvas.drawPath(path, paint);
  }

  void _drawSleepFace(Canvas canvas, double cx, double cy, double r,
      Paint eyePaint, Paint mouthPaint,
      double eyeW, double eyeH, double eyeY, double eyeOffsetX) {
    // Closed eyes (thin lines)
    final closedPaint = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - eyeOffsetX - eyeW * 0.5, eyeY), Offset(cx - eyeOffsetX + eyeW * 0.5, eyeY), closedPaint);
    canvas.drawLine(Offset(cx + eyeOffsetX - eyeW * 0.5, eyeY), Offset(cx + eyeOffsetX + eyeW * 0.5, eyeY), closedPaint);
    // Relaxed mouth
    final mouthY = cy + r * 0.32;
    final path = Path()
      ..moveTo(cx - r * 0.16, mouthY)
      ..quadraticBezierTo(cx, mouthY + r * 0.06, cx + r * 0.16, mouthY);
    canvas.drawPath(path, mouthPaint);
    // Zzz
    final zzPaint = Paint()..color = const Color(0xFFAAAAAA)..style = PaintingStyle.stroke..strokeWidth = 1.5..strokeCap = StrokeCap.round;
    for (int i = 0; i < 3; i++) {
      final offset = i * 8.0;
      final y = cy - r * 0.3 - offset;
      final w = 6.0 + i * 3;
      canvas.drawLine(Offset(cx + r * 0.5, y + w * 0.5), Offset(cx + r * 0.5 + w, y + w * 0.5), zzPaint);
      canvas.drawLine(Offset(cx + r * 0.5 + w, y + w * 0.5), Offset(cx + r * 0.5, y - w * 0.5), zzPaint);
      canvas.drawLine(Offset(cx + r * 0.5, y - w * 0.5), Offset(cx + r * 0.5 + w, y - w * 0.5), zzPaint);
    }
  }

  @override
  bool shouldRepaint(_HomiesFacePainter oldDelegate) =>
      oldDelegate.mood != mood ||
      oldDelegate.blinkProgress != blinkProgress ||
      oldDelegate.moodProgress != moodProgress;
}
