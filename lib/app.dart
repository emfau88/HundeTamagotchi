import 'dart:async';

import 'package:dogtamagotchi/features/pet/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
