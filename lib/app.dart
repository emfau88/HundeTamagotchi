import 'package:dogtamagotchi/core/providers.dart';
import 'package:dogtamagotchi/features/pet/state/sync_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DogTamagotchiApp extends StatelessWidget {
  const DogTamagotchiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DogTamagotchi',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown)),
      home: const DogHomeScreen(),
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
              child: Text('Pet: ${pet.name}'),
            ),
          ),
        ],
      ),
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
