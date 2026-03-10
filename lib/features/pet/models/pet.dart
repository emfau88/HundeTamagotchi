import 'package:dogtamagotchi/features/pet/state/pet_state.dart';

class Pet {
  const Pet({
    required this.id,
    required this.state,
  });

  final String id;
  final PetState state;

  factory Pet.fromMap(Map<dynamic, dynamic> map) {
    try {
      return Pet(
        id: (map['id'] as String?) ?? 'pet_${DateTime.now().microsecondsSinceEpoch}',
        state: PetState.fromMap((map['state'] as Map?) ?? const {}),
      );
    } catch (_) {
      return Pet(
        id: 'pet_${DateTime.now().microsecondsSinceEpoch}',
        state: PetState.initial(),
      );
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'state': state.toMap(),
    };
  }

  Pet copyWith({
    String? id,
    PetState? state,
  }) {
    return Pet(
      id: id ?? this.id,
      state: state ?? this.state,
    );
  }
}
