import 'package:dogtamagotchi/features/pet/data/pet_local_data_source.dart';
import 'package:dogtamagotchi/features/pet/data/pet_remote_sync_service.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:dogtamagotchi/features/pet/state/sync_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PetStateNotifier extends StateNotifier<PetState> {
  PetStateNotifier(this._local, this._remote, this._syncStatus) : super(PetState.initial()) {
    _bootstrap();
  }

  final PetLocalDataSource _local;
  final PetRemoteSyncService _remote;
  final StateController<SyncStatus> _syncStatus;

  Future<void> _bootstrap() async {
    final localState = _local.readPetState();
    if (localState != null) {
      state = localState;
    }
    await _syncInBackground();
  }

  Future<void> rename(String newName) async {
    state = state.copyWith(
      name: newName,
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _local.writePetState(state);
    await _syncInBackground();
  }

  Future<void> _syncInBackground() async {
    _syncStatus.state = SyncStatus.syncing;
    try {
      final resolved = await _remote.sync(state);
      if (resolved != null && resolved.lastUpdatedEpochMs > state.lastUpdatedEpochMs) {
        state = resolved;
        await _local.writePetState(state);
      }
      _syncStatus.state = SyncStatus.idle;
    } catch (_) {
      _syncStatus.state = SyncStatus.error;
    }
  }
}
