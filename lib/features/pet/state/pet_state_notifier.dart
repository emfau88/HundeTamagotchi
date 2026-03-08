// ignore_for_file: unused_field

import 'dart:async';

import 'package:dogtamagotchi/features/pet/data/pet_remote_sync_service.dart';
import 'package:dogtamagotchi/features/pet/data/pet_repository.dart';
import 'package:dogtamagotchi/features/pet/models/pet.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:dogtamagotchi/features/pet/state/sync_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Decay pro Minute — hier zentral anpassen
const _hungerDecayPerMin = 3.0;
const _happinessDecayPerMin = 1.5;
const _energyDecayPerMin = 1.0;
const _hygieneDecayPerMin = 0.5;
const _energyGainSleepPerMin = 4.0;

// Mercy-Cap: max 4 Stunden offline Decay
const _maxOfflineMinutes = 240.0;

class PetStateNotifier extends StateNotifier<PetState> {
  PetStateNotifier(
    this._repo,
    this._remote,
    this._syncStatus,
    this._activePetId,
    this._initialActivePetId,
  ) : super(PetState.initial()) {
    _bootstrap();
  }

  final PetRepository _repo;
  final PetRemoteSyncService _remote; // bleibt als Stub, wird nicht genutzt
  final StateController<SyncStatus> _syncStatus;
  final StateController<String?> _activePetId;
  final String? _initialActivePetId;

  Timer? _ticker;
  late String _currentPetId;

  // ── INIT ────────────────────────────────────────────────────────
  Future<void> _bootstrap() async {
    final activePet = _repo.getActive(activeId: _initialActivePetId);
    _currentPetId = activePet.id;
    _activePetId.state = activePet.id;

    state = _applyOfflineDecay(activePet.state);
    await _saveCurrent();
    _syncStatus.state = SyncStatus.idle;
    _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      _tick();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // ── OFFLINE DECAY ───────────────────────────────────────────────
  PetState _applyOfflineDecay(PetState saved) {
    final elapsedMs = DateTime.now().millisecondsSinceEpoch - saved.lastUpdatedEpochMs;
    final elapsedMin = (elapsedMs / 60000).clamp(0.0, _maxOfflineMinutes);

    if (elapsedMin < 1) return saved; // unter 1 Minute — nichts tun

    return _decayState(saved, elapsedMin);
  }

  // ── LIVE TICK (alle 60s) ────────────────────────────────────────
  Future<void> _tick() async {
    state = _decayState(state, 1.0);
    state = state.copyWith(
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
  }

  // ── DECAY CORE ──────────────────────────────────────────────────
  PetState _decayState(PetState s, double minutes) {
    if (s.isSleeping) {
      return s.copyWith(
        energy: (s.energy + _energyGainSleepPerMin * minutes).clamp(0.0, 100.0),
        happiness: (s.happiness - 0.5 * minutes).clamp(0.0, 100.0),
        hygiene: (s.hygiene - _hygieneDecayPerMin * minutes).clamp(0.0, 100.0),
        lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
      );
    }

    return s.copyWith(
      hunger: (s.hunger - _hungerDecayPerMin * minutes).clamp(0.0, 100.0),
      happiness: (s.happiness - _happinessDecayPerMin * minutes).clamp(0.0, 100.0),
      energy: (s.energy - _energyDecayPerMin * minutes).clamp(0.0, 100.0),
      hygiene: (s.hygiene - _hygieneDecayPerMin * minutes).clamp(0.0, 100.0),
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  // ── AKTIONEN ────────────────────────────────────────────────────
  Future<void> feed() async {
    if (state.isSleeping) return;

    state = state.copyWith(
      hunger: (state.hunger + 35).clamp(0.0, 100.0),
      happiness: (state.happiness + 5).clamp(0.0, 100.0),
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
  }

  Future<void> play() async {
    if (state.isSleeping) return;
    if (state.energy < 10) return; // zu müde

    state = state.copyWith(
      happiness: (state.happiness + 25).clamp(0.0, 100.0),
      energy: (state.energy - 15).clamp(0.0, 100.0),
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
  }

  Future<void> startSleep() async {
    if (state.isSleeping) return;

    state = state.copyWith(
      isSleeping: true,
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
  }

  Future<void> wakeUp() async {
    if (!state.isSleeping) return;

    state = state.copyWith(
      isSleeping: false,
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
  }

  Future<void> bath() async {
    if (state.isSleeping) return;

    state = state.copyWith(
      hygiene: (state.hygiene + 40).clamp(0.0, 100.0),
      happiness: (state.happiness + 5).clamp(0.0, 100.0),
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
  }

  Future<void> petDog() async {
    if (state.isSleeping) return;

    state = state.copyWith(
      happiness: (state.happiness + 10).clamp(0.0, 100.0),
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
  }

  Future<void> rename(String newName) async {
    state = state.copyWith(
      name: newName,
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
  }

  Future<void> _saveCurrent() async {
    await _repo.save(Pet(id: _currentPetId, state: state));
  }
}
