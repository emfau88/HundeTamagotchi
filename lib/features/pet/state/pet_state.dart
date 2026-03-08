class PetState {
  const PetState({
    required this.name,
    required this.hunger,
    required this.energy,
    required this.happiness,
    required this.lastUpdatedEpochMs,
  });

  final String name;
  final double hunger;
  final double energy;
  final double happiness;
  final int lastUpdatedEpochMs;

  factory PetState.initial() {
    return PetState(
      name: 'Bulldog Buddy',
      hunger: 50,
      energy: 80,
      happiness: 70,
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  PetState copyWith({
    String? name,
    double? hunger,
    double? energy,
    double? happiness,
    int? lastUpdatedEpochMs,
  }) {
    return PetState(
      name: name ?? this.name,
      hunger: hunger ?? this.hunger,
      energy: energy ?? this.energy,
      happiness: happiness ?? this.happiness,
      lastUpdatedEpochMs: lastUpdatedEpochMs ?? this.lastUpdatedEpochMs,
    );
  }
}
