import 'dart:async';
import 'dart:math' as math;

import 'package:dogtamagotchi/features/pet/models/dog_breed.dart';
import 'package:dogtamagotchi/features/pet/state/dog_animation_state.dart';
import 'package:flutter/material.dart';

class DrawnDogWidget extends StatefulWidget {
  const DrawnDogWidget({
    super.key,
    required this.breed,
    required this.animationState,
    required this.isBlushing,
    this.onTap,
  });

  final DogBreed breed;
  final DogAnimationState animationState;
  final bool isBlushing;
  final VoidCallback? onTap;

  @override
  DrawnDogWidgetState createState() => DrawnDogWidgetState();
}

class DrawnDogWidgetState extends State<DrawnDogWidget> with TickerProviderStateMixin {
  late final AnimationController _breathingCtrl;
  late final AnimationController _tailCtrl;
  late final AnimationController _earCtrl;
  late final AnimationController _earWiggleCtrl;
  late final AnimationController _bounceCtrl;
  late final AnimationController _swayCtrl;
  late final AnimationController _eatCtrl;
  late final AnimationController _tiltCtrl;

  Timer? _blinkTimer;
  Timer? _wiggleTimer;

  bool _tapBlush = false;
  bool _isBlinking = false;

  bool get _sleeping => widget.animationState == DogAnimationState.sleeping;
  bool get _happy => widget.animationState == DogAnimationState.happy;

  @override
  void initState() {
    super.initState();

    _breathingCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _tailCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _earCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _earWiggleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _bounceCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _swayCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _eatCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _tiltCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000));

    _wiggleTimer = Timer.periodic(const Duration(milliseconds: 4000), (_) {
      if (mounted && !_sleeping) {
        _earWiggleCtrl.forward(from: 0);
      }
    });

    _scheduleBlink();
    _syncLoops();
  }

  @override
  void didUpdateWidget(covariant DrawnDogWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationState != widget.animationState) {
      _syncLoops();
      if (widget.animationState == DogAnimationState.eating) {
        eat();
      }
    }
  }

  void _syncLoops() {
    if (_happy) {
      if (!_swayCtrl.isAnimating) {
        _swayCtrl.repeat(reverse: true);
      }
      if (!_tiltCtrl.isAnimating) {
        _tiltCtrl.repeat(reverse: true);
      }
      _breathingCtrl.stop();
    } else {
      _swayCtrl.stop();
      _tiltCtrl.stop();
      _tiltCtrl.value = 0;
      _breathingCtrl.duration =
          _sleeping ? const Duration(milliseconds: 3000) : const Duration(milliseconds: 1800);
      if (!_breathingCtrl.isAnimating) {
        _breathingCtrl.repeat(reverse: true);
      }
    }

    if (_sleeping) {
      _tailCtrl.stop();
    } else if (!_tailCtrl.isAnimating) {
      _tailCtrl.repeat(reverse: true);
    }
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    final delay = math.Random().nextInt(3000) + 3000;
    _blinkTimer = Timer(Duration(milliseconds: delay), () {
      if (!mounted) return;
      if (_sleeping) {
        _scheduleBlink();
        return;
      }
      setState(() => _isBlinking = true);
      Future<void>.delayed(const Duration(milliseconds: 150), () {
        if (!mounted) return;
        setState(() => _isBlinking = false);
        _scheduleBlink();
      });
    });
  }

  void flapEars() {
    _earCtrl.forward(from: 0);
  }

  void bounce() {
    _bounceCtrl.forward(from: 0);
  }

  void eat() {
    _eatCtrl.forward(from: 0);
  }

  Future<void> _handleTap() async {
    widget.onTap?.call();
    flapEars();
    bounce();
    setState(() {
      _tapBlush = true;
    });
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _tapBlush = false);
  }

  @override
  void dispose() {
    _breathingCtrl.dispose();
    _tailCtrl.dispose();
    _earCtrl.dispose();
    _earWiggleCtrl.dispose();
    _bounceCtrl.dispose();
    _swayCtrl.dispose();
    _eatCtrl.dispose();
    _tiltCtrl.dispose();
    _blinkTimer?.cancel();
    _wiggleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _breathingCtrl,
          _tailCtrl,
          _earCtrl,
          _earWiggleCtrl,
          _bounceCtrl,
          _swayCtrl,
          _eatCtrl,
          _tiltCtrl,
        ]),
        builder: (context, _) {
          final tailAngle = _sleeping ? 0.0 : ((-15 + 30 * _tailCtrl.value) * math.pi / 180);

          final earWave = Curves.easeInOut.transform(
            _earCtrl.value <= 0.5 ? _earCtrl.value * 2 : (1 - _earCtrl.value) * 2,
          );
          final wiggleWave = Curves.easeInOut.transform(
            _earWiggleCtrl.value <= 0.5
                ? _earWiggleCtrl.value * 2
                : (1 - _earWiggleCtrl.value) * 2,
          );
          final leftEar = -0.35 + (-25 * earWave) * math.pi / 180 + (-0.14 * wiggleWave);
          final rightEar = 0.35 + (25 * earWave) * math.pi / 180 + (0.14 * wiggleWave);

          final headTiltAngle =
              _happy ? (-3.0 + 6.0 * _tiltCtrl.value) * math.pi / 180 : 0.0;

          return SizedBox(
            width: 200,
            height: 200,
            child: CustomPaint(
              size: const Size(200, 200),
              painter: _DogPainter(
                breed: widget.breed,
                animationState: widget.animationState,
                isBlushing: widget.isBlushing || _tapBlush,
                isBlinking: _isBlinking,
                leftEarAngle: leftEar,
                rightEarAngle: rightEar,
                tailAngle: tailAngle,
                headTiltAngle: headTiltAngle,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DogColors {
  const _DogColors({
    required this.body,
    required this.earInner,
    required this.iris,
    required this.collar,
    this.headMarking,
  });

  final Color body;
  final Color earInner;
  final Color iris;
  final Color collar;
  final Color? headMarking;
}

_DogColors _palette(DogBreed breed) {
  switch (breed) {
    case DogBreed.bulldog:
      return const _DogColors(
        body: Color(0xFFf0ece0),
        earInner: Color(0xFFf4a0a0),
        iris: Color(0xFF8B4513),
        collar: Color(0xFF2d3436),
      );
    case DogBreed.airedaleTerrier:
      return const _DogColors(
        body: Color(0xFFc8a97e),
        earInner: Color(0xFF8B6914),
        iris: Color(0xFF4a3000),
        collar: Color(0xFF8B0000),
        headMarking: Color(0x996B4500),
      );
    case DogBreed.weimaraner:
      return const _DogColors(
        body: Color(0xFFb8b0a0),
        earInner: Color(0xFF9a9090),
        iris: Color(0xFF4a7a4a),
        collar: Color(0xFF1a3a6a),
      );
  }
}

class _DogPainter extends CustomPainter {
  _DogPainter({
    required this.breed,
    required this.animationState,
    required this.isBlushing,
    required this.isBlinking,
    required this.leftEarAngle,
    required this.rightEarAngle,
    required this.tailAngle,
    required this.headTiltAngle,
  });

  final DogBreed breed;
  final DogAnimationState animationState;
  final bool isBlushing;
  final bool isBlinking;
  final double leftEarAngle;
  final double rightEarAngle;
  final double tailAngle;
  final double headTiltAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final c = _palette(breed);

    final bodyCenter = Offset(size.width / 2, 126);
    final bodyRect = Rect.fromCenter(center: bodyCenter, width: 120, height: 90);
    final headCenter = Offset(size.width / 2, 84);
    final headRadius = 50.0;

    final bodyPaint = Paint()..color = c.body;
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = const Color(0xFF2d3436);

    // Apply happy head tilt — wraps all drawing
    if (headTiltAngle != 0.0) {
      canvas.save();
      canvas.translate(100, 100);
      canvas.rotate(headTiltAngle);
      canvas.translate(-100, -100);
    }

    // Tail
    final tailAttach = Offset(bodyRect.right - 8, bodyRect.bottom - 20);
    canvas.save();
    canvas.translate(tailAttach.dx, tailAttach.dy);
    canvas.rotate(tailAngle);
    final tail = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(28, -20, 20, -38)
      ..quadraticBezierTo(10, -28, 4, -10)
      ..close();
    canvas.drawPath(tail, bodyPaint);
    canvas.drawPath(tail, outlinePaint);
    canvas.restore();

    // Body
    canvas.drawOval(bodyRect, bodyPaint);
    canvas.drawOval(bodyRect, outlinePaint);

    // Paws
    final pawPaint = Paint()..color = c.body.withValues(alpha: 0.95);
    final leftPawRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(bodyRect.center.dx - 22, bodyRect.bottom - 8), width: 24, height: 16),
      const Radius.circular(8),
    );
    final rightPawRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(bodyRect.center.dx + 22, bodyRect.bottom - 8), width: 24, height: 16),
      const Radius.circular(8),
    );
    canvas.drawRRect(leftPawRRect, pawPaint);
    canvas.drawRRect(leftPawRRect, outlinePaint);
    canvas.drawRRect(rightPawRRect, pawPaint);
    canvas.drawRRect(rightPawRRect, outlinePaint);

    // Head
    canvas.drawCircle(headCenter, headRadius, bodyPaint);
    canvas.drawCircle(headCenter, headRadius, outlinePaint);

    if (breed == DogBreed.airedaleTerrier && c.headMarking != null) {
      final mark = Paint()..color = c.headMarking!;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(headCenter.dx, headCenter.dy - 12), width: 74, height: 44),
        mark,
      );
    }

    // Ears
    final earOuter = Paint()..color = c.body.withValues(alpha: 0.95);
    final earInner = Paint()..color = c.earInner;

    final earH = breed == DogBreed.weimaraner ? 56.0 : 42.0;
    final earW = 24.0;

    void drawEar({required Offset attach, required double angle, required bool left}) {
      canvas.save();
      canvas.translate(attach.dx, attach.dy);
      canvas.rotate(angle);
      final rect = Rect.fromCenter(
        center: Offset(left ? -6 : 6, earH / 2),
        width: earW,
        height: earH,
      );
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(12)), earOuter);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(12)), outlinePaint);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(4), const Radius.circular(10)),
        earInner,
      );
      canvas.restore();
    }

    drawEar(
      attach: Offset(headCenter.dx - 32, headCenter.dy - 42),
      angle: leftEarAngle,
      left: true,
    );
    drawEar(
      attach: Offset(headCenter.dx + 32, headCenter.dy - 42),
      angle: rightEarAngle,
      left: false,
    );

    // Eyes
    final leftEye = Offset(headCenter.dx - 18, headCenter.dy - 6);
    final rightEye = Offset(headCenter.dx + 18, headCenter.dy - 6);

    if (animationState == DogAnimationState.sleeping || isBlinking) {
      final eyeLine = Paint()
        ..color = Colors.black87
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(leftEye.translate(-8, 0), leftEye.translate(8, 0), eyeLine);
      canvas.drawLine(rightEye.translate(-8, 0), rightEye.translate(8, 0), eyeLine);
    } else {
      final white = Paint()..color = Colors.white;
      final iris = Paint()..color = c.iris;
      final pupil = Paint()..color = Colors.black;

      for (final eye in [leftEye, rightEye]) {
        canvas.drawCircle(eye, 8, white);
        canvas.drawCircle(eye, 8, outlinePaint);
        canvas.drawCircle(eye, 5, iris);
        canvas.drawCircle(eye, 2.5, pupil);
      }

      if (animationState == DogAnimationState.sad) {
        final lid = Paint()..color = c.body.withValues(alpha: 0.92);
        canvas.drawArc(
          Rect.fromCircle(center: leftEye.translate(0, -1), radius: 8),
          math.pi,
          math.pi,
          true,
          lid,
        );
        canvas.drawArc(
          Rect.fromCircle(center: rightEye.translate(0, -1), radius: 8),
          math.pi,
          math.pi,
          true,
          lid,
        );
      }
    }

    // Snout — drawn before nose so nose sits on top
    final snoutPaint = Paint()..color = const Color(0xFFe8e4d8);
    final snoutRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(headCenter.dx, 118), width: 44, height: 28),
      const Radius.circular(12),
    );
    canvas.drawRRect(snoutRect, snoutPaint);
    canvas.drawRRect(snoutRect, outlinePaint);

    // Nose
    final nosePaint = Paint()..color = const Color(0xFF2E2E2E);
    final noseRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(headCenter.dx, headCenter.dy + 10), width: 18, height: 10),
      const Radius.circular(4),
    );
    canvas.drawRRect(noseRect, nosePaint);
    canvas.drawRRect(noseRect, outlinePaint);

    // Nose shine
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(92, 108), width: 8, height: 5),
      Paint()..color = Colors.white.withValues(alpha: 0.4),
    );

    // Mouth
    final mouth = Path();
    final mY = headCenter.dy + 24;
    mouth.moveTo(headCenter.dx - 14, mY);
    if (animationState == DogAnimationState.happy) {
      mouth.quadraticBezierTo(headCenter.dx, mY + 8, headCenter.dx + 14, mY);
    } else if (animationState == DogAnimationState.sad) {
      mouth.quadraticBezierTo(headCenter.dx, mY - 8, headCenter.dx + 14, mY);
    } else {
      mouth.lineTo(headCenter.dx + 14, mY);
    }
    canvas.drawPath(
      mouth,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = Colors.black87,
    );

    // Cheeks
    if (isBlushing) {
      final blush = Paint()..color = const Color(0x66FF7DA8);
      canvas.drawCircle(Offset(leftEye.dx - 6, leftEye.dy + 18), 8, blush);
      canvas.drawCircle(Offset(rightEye.dx + 6, rightEye.dy + 18), 8, blush);
    }

    // Restore head tilt transform
    if (headTiltAngle != 0.0) {
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _DogPainter oldDelegate) {
    return oldDelegate.breed != breed ||
        oldDelegate.animationState != animationState ||
        oldDelegate.isBlushing != isBlushing ||
        oldDelegate.isBlinking != isBlinking ||
        oldDelegate.leftEarAngle != leftEarAngle ||
        oldDelegate.rightEarAngle != rightEarAngle ||
        oldDelegate.tailAngle != tailAngle ||
        oldDelegate.headTiltAngle != headTiltAngle;
  }
}

class FloatingParticle extends StatefulWidget {
  const FloatingParticle({
    super.key,
    required this.emoji,
  });

  final String emoji;

  @override
  State<FloatingParticle> createState() => _FloatingParticleState();
}

class _FloatingParticleState extends State<FloatingParticle> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<double> _y;
  late final double _drift;

  @override
  void initState() {
    super.initState();
    _drift = (math.Random().nextDouble() * 40) - 20;
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 70),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _y = Tween<double>(begin: 0, end: -80).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: Offset(_drift * _ctrl.value, _y.value),
            child: Text(widget.emoji, style: const TextStyle(fontSize: 24)),
          ),
        );
      },
    );
  }
}

class ParticleOverlay extends StatefulWidget {
  const ParticleOverlay({
    super.key,
    required this.breed,
    required this.animationState,
    required this.isBlushing,
    this.onTap,
  });

  final DogBreed breed;
  final DogAnimationState animationState;
  final bool isBlushing;
  final VoidCallback? onTap;

  @override
  ParticleOverlayState createState() => ParticleOverlayState();
}

class _ActiveParticle {
  const _ActiveParticle({required this.id, required this.emoji, required this.dx});

  final int id;
  final String emoji;
  final double dx;
}

class ParticleOverlayState extends State<ParticleOverlay> {
  final List<_ActiveParticle> _particles = <_ActiveParticle>[];
  int _id = 0;

  Future<void> showHearts() async {
    for (var i = 0; i < 3; i++) {
      _spawn('❤️');
      if (i < 2) await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> showFood() async {
    for (var i = 0; i < 2; i++) {
      _spawn('🍖');
    }
  }

  Future<void> showDroplets() async {
    for (var i = 0; i < 3; i++) {
      _spawn('💧');
      if (i < 2) await Future<void>.delayed(const Duration(milliseconds: 80));
    }
  }

  Future<void> showStars() async {
    for (var i = 0; i < 2; i++) {
      _spawn('⭐');
    }
  }

  void _spawn(String emoji) {
    final p = _ActiveParticle(
      id: _id++,
      emoji: emoji,
      dx: (math.Random().nextDouble() * 40) - 20,
    );
    setState(() => _particles.add(p));
    Future<void>.delayed(const Duration(milliseconds: 920), () {
      if (!mounted) return;
      setState(() => _particles.removeWhere((e) => e.id == p.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DrawnDogWidget(
            breed: widget.breed,
            animationState: widget.animationState,
            isBlushing: widget.isBlushing,
            onTap: widget.onTap,
          ),
          ..._particles.map(
            (p) => Positioned.fill(
              child: IgnorePointer(
                child: Align(
                  alignment: Alignment.center,
                  child: Transform.translate(
                    offset: Offset(p.dx, 0),
                    child: FloatingParticle(emoji: p.emoji),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
