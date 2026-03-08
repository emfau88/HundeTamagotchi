import 'dart:async';

import 'package:dogtamagotchi/core/providers.dart';
import 'package:dogtamagotchi/features/pet/state/sync_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

class DogTamagotchiApp extends StatelessWidget {
  const DogTamagotchiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DogTamagotchi',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown)),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(_preloadAndContinue());
  }

  Future<void> _preloadAndContinue() async {
    // Section 10.3: preload Lottie on splash (safe no-op if asset doesn't exist yet).
    try {
      await rootBundle.load('assets/lottie/level_up.json');
      if (mounted) {
        await AssetLottie('assets/lottie/level_up.json').load();
      }
    } catch (_) {
      // Asset is optional at this stage.
    }

    await Future<void>.delayed(700.ms);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const DogHomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          'Bulldog Buddy',
          style: Theme.of(context).textTheme.headlineMedium,
        )
            .animate()
            .fadeIn(duration: 350.ms)
            .scale(begin: const Offset(0.94, 0.94), end: const Offset(1, 1), duration: 350.ms),
      ),
    );
  }
}

class DogHomeScreen extends ConsumerWidget {
  const DogHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(petStateProvider);
    final syncStatus = ref.watch(petSyncStatusProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('DogTamagotchi')),
      body: Column(
        children: [
          _SyncIndicator(status: syncStatus),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _BreathingPaw(),
                  const SizedBox(height: 12),
                  Text('Pet: ${pet.name}').animate().fadeIn(duration: 220.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BreathingPaw extends StatefulWidget {
  const _BreathingPaw();

  @override
  State<_BreathingPaw> createState() => _BreathingPawState();
}

class _BreathingPawState extends State<_BreathingPaw> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Section 10.3: looping animation via AnimationController.
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.95, end: 1.05).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: const Text('🐶', style: TextStyle(fontSize: 64)),
    );
  }
}

class _SyncIndicator extends StatelessWidget {
  const _SyncIndicator({required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == SyncStatus.idle) {
      return const SizedBox.shrink();
    }
    final text = status == SyncStatus.syncing ? 'Syncing…' : 'Sync issue (offline changes kept)';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: Colors.black.withValues(alpha: 0.06),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}
