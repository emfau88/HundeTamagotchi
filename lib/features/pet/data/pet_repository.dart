import 'package:dogtamagotchi/features/pet/models/pet.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:hive/hive.dart';

class PetRepository {
  PetRepository(this._box);

  static const boxName = 'pets_box';
  static const petsKey = 'pets_list';

  final Box<List> _box;

  List<Pet> loadAll() {
    final raw = _box.get(petsKey);
    if (raw == null) return <Pet>[];

    final pets = <Pet>[];
    for (final item in raw) {
      if (item is! Map) continue;
      try {
        pets.add(Pet.fromMap(item));
      } catch (_) {
        // Skip corrupted rows.
      }
    }
    return pets;
  }

  Future<void> save(Pet pet) async {
    final all = loadAll().toList(growable: true);
    final idx = all.indexWhere((p) => p.id == pet.id);
    if (idx >= 0) {
      all[idx] = pet;
    } else {
      all.add(pet);
    }
    await _box.put(petsKey, all.map((p) => p.toMap()).toList(growable: false));
  }

  Future<void> delete(String id) async {
    final all = loadAll().where((p) => p.id != id).map((p) => p.toMap()).toList(growable: false);
    await _box.put(petsKey, all);
  }

  Pet getActive({String? activeId}) {
    final all = loadAll();
    if (all.isEmpty) {
      return Pet(id: _newId(), state: PetState.initial());
    }
    if (activeId != null) {
      for (final p in all) {
        if (p.id == activeId) return p;
      }
    }
    return all.first;
  }

  Future<void> migrateFromLegacy(Box<Map> legacyPetBox) async {
    if (loadAll().isNotEmpty) return;
    final old = legacyPetBox.get('pet_state');
    if (old == null) return;

    try {
      final pet = Pet(
        id: _newId(),
        state: PetState.fromMap(old),
      );
      await save(pet);
      await legacyPetBox.delete('pet_state');
    } catch (_) {
      // Ignore legacy corruption; app will continue with a fresh pet.
    }
  }

  static String _newId() => 'pet_${DateTime.now().microsecondsSinceEpoch}';
}
