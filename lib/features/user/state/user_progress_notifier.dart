import 'package:dogtamagotchi/features/pet/data/pet_local_data_source.dart';
import 'package:dogtamagotchi/features/user/state/achievement.dart';
import 'package:dogtamagotchi/features/user/state/user_progress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserProgressNotifier extends StateNotifier<UserProgress> {
  UserProgressNotifier(this._local) : super(_local.readUserProgress());

  final PetLocalDataSource _local;

  Future<void> onAppOpenUtc() async {
    final today = _todayUtc();
    final yesterday = DateTime.now().toUtc().subtract(const Duration(days: 1));
    final yesterdayKey = _ymdUtc(yesterday);

    if (state.lastLoginDateUtc == today) return;

    final nextStreak = state.lastLoginDateUtc == yesterdayKey ? state.streak + 1 : 1;
    await _set(state.copyWith(streak: nextStreak, lastLoginDateUtc: today));
  }

  Future<void> addTotalXp(int xp) async {
    if (xp <= 0) return;
    await _set(state.copyWith(totalXp: state.totalXp + xp));
  }

  Future<void> incFeed() async => _set(state.copyWith(feedCount: state.feedCount + 1));

  Future<void> incPoopCleaned() async => _set(state.copyWith(poopsCleaned: state.poopsCleaned + 1));

  Future<void> updateMaxDogsOwned(int currentDogs) async {
    if (currentDogs <= state.maxDogsOwned) return;
    await _set(state.copyWith(maxDogsOwned: currentDogs));
  }

  Future<void> updateTricksLearned(int learnedCount) async {
    if (learnedCount <= state.tricksLearned) return;
    await _set(state.copyWith(tricksLearned: learnedCount));
  }

  Future<void> incCatchSessions() async => _set(state.copyWith(catchSessions: state.catchSessions + 1));

  Future<void> updateMaxLevelReached(int level) async {
    if (level <= state.maxLevelReached) return;
    await _set(state.copyWith(maxLevelReached: level));
  }

  Future<void> _set(UserProgress next) async {
    final unlocked = _deriveUnlocks(next);
    state = next.copyWith(unlockedAchievementIds: unlocked);
    await _local.writeUserProgress(state);
  }

  List<String> _deriveUnlocks(UserProgress p) {
    final ids = <String>[];
    for (final a in achievementCatalog) {
      final value = switch (a.metric) {
        'feedCount' => p.feedCount,
        'totalXp' => p.totalXp,
        'streak' => p.streak,
        'poopsCleaned' => p.poopsCleaned,
        'maxDogsOwned' => p.maxDogsOwned,
        'tricksLearned' => p.tricksLearned,
        'catchSessions' => p.catchSessions,
        'maxLevelReached' => p.maxLevelReached,
        _ => 0,
      };
      if (value >= a.target) ids.add(a.id);
    }
    return ids;
  }

  String _todayUtc() => _ymdUtc(DateTime.now().toUtc());

  String _ymdUtc(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}
