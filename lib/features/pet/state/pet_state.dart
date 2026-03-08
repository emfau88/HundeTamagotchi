import 'package:dogtamagotchi/features/pet/models/dog_breed.dart';

class PetState {
  const PetState({
    required this.name,
    required this.breed,
    required this.hunger,
    required this.energy,
    required this.happiness,
    required this.hygiene,
    required this.isSleeping,
    required this.lastUpdatedEpochMs,
  });

  final String name;
  final DogBreed breed;
  final double hunger;
  final double energy;
  final double happiness;
  final double hygiene;
  final bool isSleeping;
  final int lastUpdatedEpochMs;

  // Mood wird berechnet, nie gespeichert
  String get mood {
    if (isSleeping) return 'sleeping';
    if (hunger < 15) return 'hungry';
    if (happiness < 15) return 'sad';
    if (energy < 15) return 'tired';
    if (hygiene < 20) return 'sick';
    if (hunger > 60 && happiness > 60 && energy > 60) return 'happy';
    return 'content';
  }

  factory PetState.initial() => PetState(
        name: 'Bulldog Buddy',
        breed: DogBreed.bulldog,
        hunger: 50,
        energy: 80,
        happiness: 70,
        hygiene: 100,
        isSleeping: false,
        lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
      );

  factory PetState.fromMap(Map<dynamic, dynamic> map) => PetState(
        name: (map['name'] as String?) ?? 'Bulldog Buddy',
        breed: DogBreedX.fromKey(map['breed'] as String?),
        hunger: ((map['hunger'] as num?) ?? 50).toDouble(),
        energy: ((map['energy'] as num?) ?? 80).toDouble(),
        happiness: ((map['happiness'] as num?) ?? 70).toDouble(),
        hygiene: ((map['hygiene'] as num?) ?? 100).toDouble(),
        isSleeping: (map['isSleeping'] as bool?) ?? false,
        lastUpdatedEpochMs:
            ((map['lastUpdatedEpochMs'] as num?) ?? DateTime.now().millisecondsSinceEpoch).toInt(),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'breed': breed.key,
        'hunger': hunger,
        'energy': energy,
        'happiness': happiness,
        'hygiene': hygiene,
        'isSleeping': isSleeping,
        'lastUpdatedEpochMs': lastUpdatedEpochMs,
      };

  PetState copyWith({
    String? name,
    DogBreed? breed,
    double? hunger,
    double? energy,
    double? happiness,
    double? hygiene,
    bool? isSleeping,
    int? lastUpdatedEpochMs,
  }) =>
      PetState(
        name: name ?? this.name,
        breed: breed ?? this.breed,
        hunger: hunger ?? this.hunger,
        energy: energy ?? this.energy,
        happiness: happiness ?? this.happiness,
        hygiene: hygiene ?? this.hygiene,
        isSleeping: isSleeping ?? this.isSleeping,
        lastUpdatedEpochMs: lastUpdatedEpochMs ?? this.lastUpdatedEpochMs,
      );
}
