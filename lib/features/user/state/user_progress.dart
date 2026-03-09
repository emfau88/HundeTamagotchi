class UserProgress {
  const UserProgress({
    required this.streak,
    required this.totalXp,
    required this.lastLoginDateUtc,
    required this.feedCount,
    required this.poopsCleaned,
    required this.maxDogsOwned,
    required this.tricksLearned,
    required this.catchSessions,
    required this.maxLevelReached,
    required this.unlockedAchievementIds,
  });

  final int streak;
  final int totalXp;
  final String? lastLoginDateUtc;
  final int feedCount;
  final int poopsCleaned;
  final int maxDogsOwned;
  final int tricksLearned;
  final int catchSessions;
  final int maxLevelReached;
  final List<String> unlockedAchievementIds;

  factory UserProgress.initial() => const UserProgress(
        streak: 0,
        totalXp: 0,
        lastLoginDateUtc: null,
        feedCount: 0,
        poopsCleaned: 0,
        maxDogsOwned: 1,
        tricksLearned: 0,
        catchSessions: 0,
        maxLevelReached: 1,
        unlockedAchievementIds: <String>[],
      );

  factory UserProgress.fromMap(Map<dynamic, dynamic> map) => UserProgress(
        streak: ((map['streak'] as num?) ?? 0).toInt(),
        totalXp: ((map['totalXp'] as num?) ?? 0).toInt(),
        lastLoginDateUtc: map['lastLoginDateUtc'] as String?,
        feedCount: ((map['feedCount'] as num?) ?? 0).toInt(),
        poopsCleaned: ((map['poopsCleaned'] as num?) ?? 0).toInt(),
        maxDogsOwned: ((map['maxDogsOwned'] as num?) ?? 1).toInt(),
        tricksLearned: ((map['tricksLearned'] as num?) ?? 0).toInt(),
        catchSessions: ((map['catchSessions'] as num?) ?? 0).toInt(),
        maxLevelReached: ((map['maxLevelReached'] as num?) ?? 1).toInt(),
        unlockedAchievementIds: ((map['unlockedAchievementIds'] as List?) ?? const <dynamic>[])
            .map((e) => e.toString())
            .toList(growable: false),
      );

  Map<String, dynamic> toMap() => {
        'streak': streak,
        'totalXp': totalXp,
        'lastLoginDateUtc': lastLoginDateUtc,
        'feedCount': feedCount,
        'poopsCleaned': poopsCleaned,
        'maxDogsOwned': maxDogsOwned,
        'tricksLearned': tricksLearned,
        'catchSessions': catchSessions,
        'maxLevelReached': maxLevelReached,
        'unlockedAchievementIds': unlockedAchievementIds,
      };

  UserProgress copyWith({
    int? streak,
    int? totalXp,
    String? lastLoginDateUtc,
    bool clearLastLoginDateUtc = false,
    int? feedCount,
    int? poopsCleaned,
    int? maxDogsOwned,
    int? tricksLearned,
    int? catchSessions,
    int? maxLevelReached,
    List<String>? unlockedAchievementIds,
  }) {
    return UserProgress(
      streak: streak ?? this.streak,
      totalXp: totalXp ?? this.totalXp,
      lastLoginDateUtc: clearLastLoginDateUtc ? null : (lastLoginDateUtc ?? this.lastLoginDateUtc),
      feedCount: feedCount ?? this.feedCount,
      poopsCleaned: poopsCleaned ?? this.poopsCleaned,
      maxDogsOwned: maxDogsOwned ?? this.maxDogsOwned,
      tricksLearned: tricksLearned ?? this.tricksLearned,
      catchSessions: catchSessions ?? this.catchSessions,
      maxLevelReached: maxLevelReached ?? this.maxLevelReached,
      unlockedAchievementIds: unlockedAchievementIds ?? this.unlockedAchievementIds,
    );
  }
}
