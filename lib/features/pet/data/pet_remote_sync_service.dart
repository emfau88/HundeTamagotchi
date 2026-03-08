import 'package:dogtamagotchi/features/pet/state/pet_state.dart';

class PetRemoteSyncService {
  PetState? _serverSnapshot;

  Future<PetState?> sync(PetState local) async {
    // Placeholder for Firebase sync. Conflict rule: most recent timestamp wins.
    final server = _serverSnapshot;
    if (server == null || local.lastUpdatedEpochMs >= server.lastUpdatedEpochMs) {
      _serverSnapshot = local;
      return local;
    }
    return server;
  }
}
