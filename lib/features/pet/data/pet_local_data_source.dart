import 'package:dogtamagotchi/features/notifications/state/notification_state.dart';
import 'package:dogtamagotchi/features/user/state/user_progress.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:hive/hive.dart';

class PetLocalDataSource {
  PetLocalDataSource(this._box);

  static const boxName = 'pet_box';
  static const petKey = 'pet_state';
  static const lastOpenDateKey = 'last_open_date';
  static const notificationSettingsKey = 'notification_settings';
  static const userProgressKey = 'user_progress';

  final Box<Map> _box;

  PetState? readPetState() {
    final raw = _box.get(petKey);
    if (raw == null) return null;
    return PetState.fromMap(raw);
  }

  Future<void> writePetState(PetState state) async {
    await _box.put(petKey, state.toMap());
  }

  NotificationState readNotificationSettings() {
    final raw = _box.get(notificationSettingsKey);
    if (raw == null) return NotificationState.defaults();
    return NotificationState.fromMap(raw);
  }

  Future<void> writeNotificationSettings(NotificationState settings) async {
    await _box.put(notificationSettingsKey, settings.toMap());
  }

  UserProgress readUserProgress() {
    final raw = _box.get(userProgressKey);
    if (raw == null) return UserProgress.initial();
    return UserProgress.fromMap(raw);
  }

  Future<void> writeUserProgress(UserProgress progress) async {
    await _box.put(userProgressKey, progress.toMap());
  }

}

String _todayKeyUtc() {
  final now = DateTime.now().toUtc();
  return "${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
}

extension PetLocalMeta on PetLocalDataSource {
  String? readLastOpenDate() {
    final raw = _box.get(PetLocalDataSource.lastOpenDateKey);
    if (raw == null) return null;
    return raw['date'] as String?;
  }

  Future<void> writeLastOpenDateToday() async {
    await _box.put(PetLocalDataSource.lastOpenDateKey, {'date': _todayKeyUtc()});
  }

  bool isFirstOpenToday() {
    final today = _todayKeyUtc();
    return readLastOpenDate() != today;
  }
}
