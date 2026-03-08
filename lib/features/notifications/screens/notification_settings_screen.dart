import 'package:dogtamagotchi/core/providers.dart';
import 'package:dogtamagotchi/features/notifications/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsProvider);
    final notifier = ref.read(notificationSettingsProvider.notifier);
    final pet = ref.watch(petStateProvider);

    Future<void> applyAndReschedule(Future<void> Function() update) async {
      await update();
      await NotificationService.instance
          .rescheduleForPet(pet, ref.read(notificationSettingsProvider));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Notification Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Hunger < 20'),
            value: settings.hungerLow,
            onChanged: (v) => applyAndReschedule(() => notifier.setHungerLow(v)),
          ),
          SwitchListTile(
            title: const Text('Happiness < 20'),
            value: settings.happinessLow,
            onChanged: (v) => applyAndReschedule(() => notifier.setHappinessLow(v)),
          ),
          SwitchListTile(
            title: const Text('Energy < 20'),
            value: settings.energyLow,
            onChanged: (v) => applyAndReschedule(() => notifier.setEnergyLow(v)),
          ),
          SwitchListTile(
            title: const Text('Hygiene < 20'),
            value: settings.hygieneLow,
            onChanged: (v) => applyAndReschedule(() => notifier.setHygieneLow(v)),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Daily 9:00 reminder'),
            value: settings.dailyMorning,
            onChanged: (v) => applyAndReschedule(() => notifier.setDailyMorning(v)),
          ),
          SwitchListTile(
            title: const Text('Daily 19:00 reminder'),
            value: settings.dailyEvening,
            onChanged: (v) => applyAndReschedule(() => notifier.setDailyEvening(v)),
          ),
          SwitchListTile(
            title: const Text('No open for 24h'),
            value: settings.inactive24h,
            onChanged: (v) => applyAndReschedule(() => notifier.setInactive24h(v)),
          ),
        ],
      ),
    );
  }
}
