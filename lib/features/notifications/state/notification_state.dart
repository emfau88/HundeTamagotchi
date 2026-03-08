class NotificationState {
  const NotificationState({
    required this.hungerLow,
    required this.happinessLow,
    required this.energyLow,
    required this.hygieneLow,
    required this.dailyMorning,
    required this.dailyEvening,
    required this.inactive24h,
  });

  final bool hungerLow;
  final bool happinessLow;
  final bool energyLow;
  final bool hygieneLow;
  final bool dailyMorning;
  final bool dailyEvening;
  final bool inactive24h;

  factory NotificationState.defaults() => const NotificationState(
        hungerLow: true,
        happinessLow: true,
        energyLow: true,
        hygieneLow: true,
        dailyMorning: true,
        dailyEvening: true,
        inactive24h: true,
      );

  factory NotificationState.fromMap(Map<dynamic, dynamic> map) => NotificationState(
        hungerLow: (map['hungerLow'] as bool?) ?? true,
        happinessLow: (map['happinessLow'] as bool?) ?? true,
        energyLow: (map['energyLow'] as bool?) ?? true,
        hygieneLow: (map['hygieneLow'] as bool?) ?? true,
        dailyMorning: (map['dailyMorning'] as bool?) ?? true,
        dailyEvening: (map['dailyEvening'] as bool?) ?? true,
        inactive24h: (map['inactive24h'] as bool?) ?? true,
      );

  Map<String, dynamic> toMap() => {
        'hungerLow': hungerLow,
        'happinessLow': happinessLow,
        'energyLow': energyLow,
        'hygieneLow': hygieneLow,
        'dailyMorning': dailyMorning,
        'dailyEvening': dailyEvening,
        'inactive24h': inactive24h,
      };

  NotificationState copyWith({
    bool? hungerLow,
    bool? happinessLow,
    bool? energyLow,
    bool? hygieneLow,
    bool? dailyMorning,
    bool? dailyEvening,
    bool? inactive24h,
  }) {
    return NotificationState(
      hungerLow: hungerLow ?? this.hungerLow,
      happinessLow: happinessLow ?? this.happinessLow,
      energyLow: energyLow ?? this.energyLow,
      hygieneLow: hygieneLow ?? this.hygieneLow,
      dailyMorning: dailyMorning ?? this.dailyMorning,
      dailyEvening: dailyEvening ?? this.dailyEvening,
      inactive24h: inactive24h ?? this.inactive24h,
    );
  }
}
