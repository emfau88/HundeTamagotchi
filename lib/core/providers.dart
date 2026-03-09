import 'package:dogtamagotchi/features/notifications/state/notification_settings_notifier.dart';
import 'package:dogtamagotchi/features/notifications/state/notification_state.dart';
import 'package:dogtamagotchi/features/pet/data/pet_local_data_source.dart';
import 'package:dogtamagotchi/features/pet/data/pet_remote_sync_service.dart';
import 'package:dogtamagotchi/features/pet/data/pet_repository.dart';
import 'package:dogtamagotchi/features/pet/state/dog_animation_state.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state_notifier.dart';
import 'package:dogtamagotchi/features/pet/state/sync_status.dart';
import 'package:dogtamagotchi/features/user/state/achievement.dart';
import 'package:dogtamagotchi/features/user/state/user_profile.dart';
import 'package:dogtamagotchi/features/user/state/user_progress.dart';
import 'package:dogtamagotchi/features/user/state/user_progress_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

final petBoxProvider = Provider<Box<Map>>(
  (_) => throw UnimplementedError('petBoxProvider must be overridden in main'),
);

final petsBoxProvider = Provider<Box<List>>(
  (_) => throw UnimplementedError('petsBoxProvider must be overridden in main'),
);

final petLocalDataSourceProvider = Provider<PetLocalDataSource>(
  (ref) => PetLocalDataSource(ref.watch(petBoxProvider)),
);

final petRepositoryProvider = Provider<PetRepository>(
  (ref) => PetRepository(ref.watch(petsBoxProvider)),
);

// Stub — macht nichts, bleibt für spätere Firebase-Integration
final petRemoteSyncServiceProvider = Provider<PetRemoteSyncService>(
  (ref) => PetRemoteSyncService(),
);

final petSyncStatusProvider = StateProvider<SyncStatus>((ref) => SyncStatus.idle);

final activePetIdProvider = StateProvider<String?>((ref) => null);

final dogAnimationTriggerProvider = StateProvider<int>((ref) => 0);
final dogAnimationStateProvider = StateProvider<DogAnimationState>((ref) => DogAnimationState.idle);

class DogVisualEffectEvent {
  const DogVisualEffectEvent({required this.id, required this.emoji, required this.count});

  final int id;
  final String emoji;
  final int count;
}

final dogVisualEffectProvider = StateProvider<DogVisualEffectEvent?>(
  (ref) => null,
);

final petStateProvider = StateNotifierProvider<PetStateNotifier, PetState>(
  (ref) {
    final activeId = ref.watch(activePetIdProvider);
    return PetStateNotifier(
      ref.watch(petRepositoryProvider),
      ref.watch(petLocalDataSourceProvider),
      ref.watch(petRemoteSyncServiceProvider),
      ref.watch(petSyncStatusProvider.notifier),
      ref.watch(userProgressProvider.notifier),
      ref.watch(dogAnimationStateProvider.notifier),
      ref.watch(activePetIdProvider.notifier),
      activeId,
    );
  },
);

final userProfileProvider = Provider<UserProfile>((ref) => UserProfile.stub());

final notificationSettingsProvider = StateNotifierProvider<NotificationSettingsNotifier, NotificationState>(
  (ref) => NotificationSettingsNotifier(ref.watch(petLocalDataSourceProvider)),
);


final accessoryStatusTextProvider = StateProvider<String?>((ref) => null);


final userProgressProvider = StateNotifierProvider<UserProgressNotifier, UserProgress>(
  (ref) => UserProgressNotifier(ref.watch(petLocalDataSourceProvider)),
);

final unlockedAchievementsProvider = Provider<List<Achievement>>((ref) {
  final progress = ref.watch(userProgressProvider);
  final ids = progress.unlockedAchievementIds.toSet();
  return achievementCatalog.where((a) => ids.contains(a.id)).toList(growable: false);
});
