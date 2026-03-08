import 'package:dogtamagotchi/features/notifications/state/notification_state.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state_notifier.dart';
import 'package:dogtamagotchi/features/user/state/user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final petStateProvider = StateNotifierProvider<PetStateNotifier, PetState>(
  (ref) => PetStateNotifier(),
);

final userProfileProvider = Provider<UserProfile>((ref) => UserProfile.stub());

final notificationProvider = Provider<NotificationState>((ref) => NotificationState.stub());
