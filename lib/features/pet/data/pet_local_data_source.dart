import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:hive/hive.dart';

class PetLocalDataSource {
  PetLocalDataSource(this._box);

  static const boxName = 'pet_box';
  static const petKey = 'pet_state';

  final Box<Map> _box;

  PetState? readPetState() {
    final raw = _box.get(petKey);
    if (raw == null) return null;
    return PetState.fromMap(raw);
  }

  Future<void> writePetState(PetState state) async {
    await _box.put(petKey, state.toMap());
  }
}
