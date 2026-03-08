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

  factory PetState.fromMap(Map<dynamic, dynamic> map) {
    return PetState(
      name: (map['name'] as String?) ?? 'Bulldog Buddy',
      hunger: ((map['hunger'] as num?) ?? 50).toDouble(),
      energy: ((map['energy'] as num?) ?? 80).toDouble(),
      happiness: ((map['happiness'] as num?) ?? 70).toDouble(),
      lastUpdatedEpochMs:
          ((map['lastUpdatedEpochMs'] as num?) ?? DateTime.now().millisecondsSinceEpoch).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'hunger': hunger,
      'energy': energy,
      'happiness': happiness,
      'lastUpdatedEpochMs': lastUpdatedEpochMs,
    };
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
