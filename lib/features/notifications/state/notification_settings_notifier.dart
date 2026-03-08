import 'package:dogtamagotchi/features/notifications/state/notification_state.dart';
import 'package:dogtamagotchi/features/pet/data/pet_local_data_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationSettingsNotifier extends StateNotifier<NotificationState> {
  NotificationSettingsNotifier(this._local) : super(_local.readNotificationSettings());

  final PetLocalDataSource _local;

  Future<void> setHungerLow(bool value) => _save(state.copyWith(hungerLow: value));
  Future<void> setHappinessLow(bool value) => _save(state.copyWith(happinessLow: value));
  Future<void> setEnergyLow(bool value) => _save(state.copyWith(energyLow: value));
  Future<void> setHygieneLow(bool value) => _save(state.copyWith(hygieneLow: value));
  Future<void> setDailyMorning(bool value) => _save(state.copyWith(dailyMorning: value));
  Future<void> setDailyEvening(bool value) => _save(state.copyWith(dailyEvening: value));
  Future<void> setInactive24h(bool value) => _save(state.copyWith(inactive24h: value));

  Future<void> _save(NotificationState next) async {
    state = next;
    await _local.writeNotificationSettings(next);
  }
}
