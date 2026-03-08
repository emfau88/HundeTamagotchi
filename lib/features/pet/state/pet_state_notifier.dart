import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PetStateNotifier extends StateNotifier<PetState> {
  PetStateNotifier() : super(PetState.initial());

  void rename(String newName) {
    state = state.copyWith(name: newName);
  }
}
