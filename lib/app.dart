import 'package:flutter/material.dart';

class DogTamagotchiApp extends StatelessWidget {
  const DogTamagotchiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DogTamagotchi',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown)),
      home: const Scaffold(
        body: Center(
          child: Text('DogTamagotchi bootstrap ready (Section 10.1)'),
        ),
      ),
    );
  }
}
