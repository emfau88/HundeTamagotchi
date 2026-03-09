class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.metric,
  });

  final String id;
  final String title;
  final String description;
  final int target;
  final String metric;
}

const achievementCatalog = <Achievement>[
  Achievement(id: 'feed_10', title: 'Snack Time', description: 'Feed your dog 10 times.', target: 10, metric: 'feedCount'),
  Achievement(id: 'feed_50', title: 'Master Feeder', description: 'Feed your dog 50 times.', target: 50, metric: 'feedCount'),
  Achievement(id: 'xp_250', title: 'On The Path', description: 'Reach 250 total XP.', target: 250, metric: 'totalXp'),
  Achievement(id: 'xp_1000', title: 'XP Grinder', description: 'Reach 1000 total XP.', target: 1000, metric: 'totalXp'),
  Achievement(id: 'streak_3', title: '3-Day Streak', description: 'Log in 3 days in a row.', target: 3, metric: 'streak'),
  Achievement(id: 'streak_7', title: 'One Week Strong', description: 'Log in 7 days in a row.', target: 7, metric: 'streak'),
  Achievement(id: 'streak_14', title: 'Habit Builder', description: 'Log in 14 days in a row.', target: 14, metric: 'streak'),
  Achievement(id: 'streak_30', title: 'Unstoppable', description: 'Log in 30 days in a row.', target: 30, metric: 'streak'),
  Achievement(id: 'clean_5', title: 'Clean Pup', description: 'Clean up 5 times.', target: 5, metric: 'poopsCleaned'),
  Achievement(id: 'clean_25', title: 'Sparkling Home', description: 'Clean up 25 times.', target: 25, metric: 'poopsCleaned'),
  Achievement(id: 'pets_3', title: 'Three Companions', description: 'Own 3 dogs at once.', target: 3, metric: 'maxDogsOwned'),
  Achievement(id: 'trick_1', title: 'First Trick', description: 'Learn your first trick.', target: 1, metric: 'tricksLearned'),
  Achievement(id: 'trick_5', title: 'Trainer', description: 'Learn 5 tricks.', target: 5, metric: 'tricksLearned'),
  Achievement(id: 'minigame_10', title: 'Catcher', description: 'Play catch 10 times.', target: 10, metric: 'catchSessions'),
  Achievement(id: 'minigame_50', title: 'Pro Catcher', description: 'Play catch 50 times.', target: 50, metric: 'catchSessions'),
  Achievement(id: 'level_5', title: 'Growing Up', description: 'Reach level 5 with any dog.', target: 5, metric: 'maxLevelReached'),
  Achievement(id: 'level_10', title: 'Top Dog', description: 'Reach level 10 with any dog.', target: 10, metric: 'maxLevelReached'),
];
