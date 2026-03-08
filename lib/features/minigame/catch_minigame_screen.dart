import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

class CatchMinigameScreen extends StatefulWidget {
  const CatchMinigameScreen({super.key});

  @override
  State<CatchMinigameScreen> createState() => _CatchMinigameScreenState();
}

class _FallingItem {
  _FallingItem({
    required this.id,
    required this.emoji,
    required this.isBad,
    required this.x,
    required this.y,
    required this.speed,
  });

  final int id;
  final String emoji;
  final bool isBad;
  final double x;
  final double y;
  final double speed;

  _FallingItem copyWith({double? y}) => _FallingItem(
        id: id,
        emoji: emoji,
        isBad: isBad,
        x: x,
        y: y ?? this.y,
        speed: speed,
      );
}

class _CatchMinigameScreenState extends State<CatchMinigameScreen> {
  final _rng = Random();
  final List<_FallingItem> _items = <_FallingItem>[];

  Timer? _spawnTimer;
  Timer? _physicsTimer;
  Timer? _countdownTimer;

  int _nextId = 0;
  int _score = 0;
  int _secondsLeft = 15;
  bool _redFlash = false;
  String? _scoreFlashText;
  Color _scoreFlashColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 380), (_) => _spawn());
    _physicsTimer = Timer.periodic(const Duration(milliseconds: 33), (_) => _tick());
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsLeft -= 1);
      if (_secondsLeft <= 0) {
        _finish();
      }
    });
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    _physicsTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _spawn() {
    if (!mounted || _secondsLeft <= 0) return;

    const good = ['🦴', '🎾', '⭐'];
    const bad = ['💩'];
    final isBad = _rng.nextDouble() < 0.2;
    final emoji = isBad ? bad[_rng.nextInt(bad.length)] : good[_rng.nextInt(good.length)];

    final progress = (15 - _secondsLeft) / 15.0;
    final speed = 2.4 + (_rng.nextDouble() * 2.5) + (progress * 3.0);

    setState(() {
      _items.add(
        _FallingItem(
          id: _nextId++,
          emoji: emoji,
          isBad: isBad,
          x: 12 + _rng.nextDouble() * 280,
          y: -28,
          speed: speed,
        ),
      );
    });
  }

  void _tick() {
    if (!mounted || _secondsLeft <= 0) return;
    setState(() {
      for (var i = 0; i < _items.length; i++) {
        _items[i] = _items[i].copyWith(y: _items[i].y + _items[i].speed);
      }
      _items.removeWhere((e) => e.y > 680);
    });
  }


  void _showScoreFlash(String text, Color color) {
    setState(() {
      _scoreFlashText = text;
      _scoreFlashColor = color;
    });
    Future<void>.delayed(const Duration(milliseconds: 320), () {
      if (!mounted) return;
      setState(() => _scoreFlashText = null);
    });
  }

  void _tapItem(_FallingItem item) {
    setState(() {
      _items.removeWhere((e) => e.id == item.id);
      if (item.isBad) {
        _score -= 1;
        _redFlash = true;
      } else {
        _score += 1;
      }
    });

    if (item.isBad) {
      _showScoreFlash('-1', Colors.redAccent);
      Future<void>.delayed(const Duration(milliseconds: 140), () {
        if (!mounted) return;
        setState(() => _redFlash = false);
      });
    } else {
      _showScoreFlash('+1', Colors.lightGreenAccent.shade400);
    }
  }

  void _finish() {
    _spawnTimer?.cancel();
    _physicsTimer?.cancel();
    _countdownTimer?.cancel();
    if (mounted) Navigator.of(context).pop(_score);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111318),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 120),
                opacity: _redFlash ? 0.26 : 0,
                child: Container(color: Colors.red),
              ),
            ),
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  Text('⏱ $_secondsLeft', style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  Text('Score: $_score', style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            if (_scoreFlashText != null)
              Positioned(
                top: 54,
                left: 0,
                right: 0,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(scale: anim, child: child),
                    ),
                    child: Text(
                      _scoreFlashText!,
                      key: ValueKey(_scoreFlashText),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: _scoreFlashColor,
                      ),
                    ),
                  ),
                ),
              ),
            ..._items.map(
              (item) => Positioned(
                left: item.x,
                top: item.y,
                child: GestureDetector(
                  onTap: () => _tapItem(item),
                  child: Text(item.emoji, style: const TextStyle(fontSize: 32)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
