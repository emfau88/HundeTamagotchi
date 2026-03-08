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
  late final AnimationController _bounceCtrl;
  late final AnimationController _swayCtrl;
  late final AnimationController _eatCtrl;

  bool _tapBlush = false;
  int _particleSeed = 0;

  bool get _sleeping => widget.animationState == DogAnimationState.sleeping;
  bool get _happy => widget.animationState == DogAnimationState.happy;
  @override
  void initState() {
    super.initState();

    _breathingCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _tailCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _earCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _bounceCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _swayCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _eatCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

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
      _breathingCtrl.stop();
    } else {
      _swayCtrl.stop();
      _breathingCtrl.duration = _sleeping ? const Duration(milliseconds: 3000) : const Duration(milliseconds: 1800);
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
      _particleSeed++;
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
    _bounceCtrl.dispose();
    _swayCtrl.dispose();
    _eatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: _handleTap,
        child: SizedBox(
          width: 200,
          height: 200,
          child: AnimatedBuilder(
            animation: Listenable.merge([_breathingCtrl, _tailCtrl, _earCtrl, _bounceCtrl, _swayCtrl, _eatCtrl]),
            builder: (context, child) {
              final breath = Curves.easeInOut.transform(_breathingCtrl.value);
              final breathingScale = _happy ? 1.0 : (1.0 + 0.03 * math.sin(math.pi * breath));

              final sway = _happy ? ((-3 + 6 * _swayCtrl.value) * math.pi / 180) : 0.0;
              final tailAngle = _sleeping ? 0.0 : ((-15 + 30 * _tailCtrl.value) * math.pi / 180);

              final earWave = Curves.easeInOut.transform(_earCtrl.value <= 0.5 ? _earCtrl.value * 2 : (1 - _earCtrl.value) * 2);
              final leftEar = (-25 * earWave) * math.pi / 180;
              final rightEar = (25 * earWave) * math.pi / 180;

              final bounceT = Curves.elasticOut.transform(_bounceCtrl.value);
              final bounceY = -20 * math.sin(math.pi * bounceT);
              final bounceScale = 1 + 0.15 * math.sin(math.pi * bounceT);

              final eatY = widget.animationState == DogAnimationState.eating
                  ? 8 * math.sin(_eatCtrl.value * 6 * math.pi).abs()
                  : 0.0;

              return Transform.translate(
                offset: Offset(0, bounceY + eatY),
                child: Transform.rotate(
                  angle: sway,
                  child: Transform.scale(
                    scale: breathingScale * bounceScale,
                    child: Stack(
                      children: [
                        CustomPaint(
                          size: const Size(200, 200),
                          painter: _DogPainter(
                            breed: widget.breed,
                            animationState: widget.animationState,
                            isBlushing: widget.isBlushing || _tapBlush,
                            leftEarAngle: leftEar,
                            rightEarAngle: rightEar,
                            tailAngle: tailAngle,
                          ),
                        ),
                        if (_tapBlush)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Center(
                                child: FloatingParticle(
                                  key: ValueKey('p$_particleSeed'),
                                  emoji: '❤️',
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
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
    required this.leftEarAngle,
    required this.rightEarAngle,
    required this.tailAngle,
  });

  final DogBreed breed;
  final DogAnimationState animationState;
  final bool isBlushing;
  final double leftEarAngle;
  final double rightEarAngle;
  final double tailAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final c = _palette(breed);

    final bodyCenter = Offset(size.width / 2, 126);
    final bodyRect = Rect.fromCenter(center: bodyCenter, width: 120, height: 90);
    final headCenter = Offset(size.width / 2, 84);
    final headRadius = 50.0;

    final bodyPaint = Paint()..color = c.body;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.black.withValues(alpha: 0.18);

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
    canvas.restore();

    // Body
    canvas.drawOval(bodyRect, bodyPaint);
    canvas.drawOval(bodyRect, outline);

    // Paws
    final pawPaint = Paint()..color = c.body.withValues(alpha: 0.95);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(bodyRect.center.dx - 22, bodyRect.bottom - 8), width: 24, height: 16),
        const Radius.circular(8),
      ),
      pawPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(bodyRect.center.dx + 22, bodyRect.bottom - 8), width: 24, height: 16),
        const Radius.circular(8),
      ),
      pawPaint,
    );

    // Head
    canvas.drawCircle(headCenter, headRadius, bodyPaint);
    canvas.drawCircle(headCenter, headRadius, outline);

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

    if (animationState == DogAnimationState.sleeping) {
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
        canvas.drawCircle(eye, 5, iris);
        canvas.drawCircle(eye, 2.5, pupil);
      }

      if (animationState == DogAnimationState.sad) {
        final lid = Paint()..color = c.body.withValues(alpha: 0.92);
        canvas.drawArc(Rect.fromCircle(center: leftEye.translate(0, -1), radius: 8), math.pi, math.pi, true, lid);
        canvas.drawArc(Rect.fromCircle(center: rightEye.translate(0, -1), radius: 8), math.pi, math.pi, true, lid);
      }
    }

    // Nose
    final nosePaint = Paint()..color = const Color(0xFF2E2E2E);
    final noseRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(headCenter.dx, headCenter.dy + 10), width: 18, height: 10),
      const Radius.circular(4),
    );
    canvas.drawRRect(noseRect, nosePaint);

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

    // Collar + tag
    final collarRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(headCenter.dx, headCenter.dy + 38), width: 72, height: 10),
      const Radius.circular(6),
    );
    canvas.drawRRect(collarRect, Paint()..color = c.collar);
    canvas.drawCircle(
      Offset(headCenter.dx, headCenter.dy + 48),
      5,
      Paint()..color = const Color(0xFFFFD166),
    );
  }

  @override
  bool shouldRepaint(covariant _DogPainter oldDelegate) {
    return oldDelegate.breed != breed ||
        oldDelegate.animationState != animationState ||
        oldDelegate.isBlushing != isBlushing ||
        oldDelegate.leftEarAngle != leftEarAngle ||
        oldDelegate.rightEarAngle != rightEarAngle ||
        oldDelegate.tailAngle != tailAngle;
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
    _y = Tween<double>(begin: 0, end: -80).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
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
