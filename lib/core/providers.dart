import 'package:dogtamagotchi/features/notifications/state/notification_state.dart';
import 'package:dogtamagotchi/features/pet/data/pet_local_data_source.dart';
import 'package:dogtamagotchi/features/pet/data/pet_remote_sync_service.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state_notifier.dart';
import 'package:dogtamagotchi/features/pet/state/sync_status.dart';
import 'package:dogtamagotchi/features/user/state/user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

final petBoxProvider = Provider<Box<Map>>(
  (_) => throw UnimplementedError('petBoxProvider must be overridden in main'),
);

final petLocalDataSourceProvider = Provider<PetLocalDataSource>(
  (ref) => PetLocalDataSource(ref.watch(petBoxProvider)),
);

// Stub — macht nichts, bleibt für spätere Firebase-Integration
final petRemoteSyncServiceProvider = Provider<PetRemoteSyncService>(
  (ref) => PetRemoteSyncService(),
);

final petSyncStatusProvider = StateProvider<SyncStatus>((ref) => SyncStatus.idle);

final petStateProvider = StateNotifierProvider<PetStateNotifier, PetState>(
  (ref) => PetStateNotifier(
    ref.watch(petLocalDataSourceProvider),
    ref.watch(petRemoteSyncServiceProvider),
    ref.watch(petSyncStatusProvider.notifier),
  ),
);

final userProfileProvider = Provider<UserProfile>((ref) => UserProfile.stub());

final notificationProvider = Provider<NotificationState>((ref) => NotificationState.stub());
