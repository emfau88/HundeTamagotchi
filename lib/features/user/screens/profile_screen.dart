import 'package:dogtamagotchi/core/providers.dart';
import 'package:dogtamagotchi/features/notifications/screens/notification_settings_screen.dart';
import 'package:dogtamagotchi/features/pet/models/dog_breed.dart';
import 'package:dogtamagotchi/features/user/state/achievement.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



int _nextStreakMilestone(int streak) {
  for (final m in const [3, 7, 14, 30]) {
    if (streak < m) return m;
  }
  return 30;
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final progress = ref.watch(userProgressProvider);
    final unlocked = ref.watch(unlockedAchievementsProvider).map((e) => e.id).toSet();
    final activePet = ref.watch(petStateProvider);
    final allPets = ref.read(petStateProvider.notifier).pets;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(profile.displayName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total XP: ${progress.totalXp}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text('Streak: ${progress.streak} days', style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text('Feed count: ${progress.feedCount}'),
                  Text('Catch sessions: ${progress.catchSessions}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Daily Login', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                    progress.lastLoginDateUtc == null
                        ? 'No login recorded yet.'
                        : 'Last login (UTC): ${progress.lastLoginDateUtc}',
                  ),
                  const SizedBox(height: 6),
                  Builder(
                    builder: (_) {
                      final next = _nextStreakMilestone(progress.streak);
                      final pct = (progress.streak / next).clamp(0.0, 1.0);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Next streak milestone: $next days'),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(value: pct),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Dog Summary', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('Active: ${activePet.name} (${activePet.breed.displayName}) Lv ${activePet.level}'),
                  const SizedBox(height: 4),
                  ...allPets.map(
                    (p) => Text('${p.state.breed.baseEmoji} ${p.state.name} • Lv ${p.state.level} • ${p.state.mood}'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Achievements', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: achievementCatalog.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.3,
            ),
            itemBuilder: (_, i) {
              final a = achievementCatalog[i];
              final isUnlocked = unlocked.contains(a.id);
              return Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isUnlocked ? const Color(0xFFE8F8F1) : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isUnlocked ? Colors.green.shade700 : Colors.black54, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(isUnlocked ? '🏆' : '🔒'),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(a.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(a.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const NotificationSettingsScreen()),
              );
            },
            icon: const Icon(Icons.notifications_active_rounded),
            label: const Text('Notification Settings'),
          ),
        ],
      ),
    );
  }
}
