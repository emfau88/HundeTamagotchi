// ignore_for_file: unused_field

import 'dart:async';

import 'package:dogtamagotchi/features/notifications/notification_service.dart';
import 'package:dogtamagotchi/features/pet/data/pet_local_data_source.dart';
import 'package:dogtamagotchi/features/pet/data/pet_remote_sync_service.dart';
import 'package:dogtamagotchi/features/pet/data/pet_repository.dart';
import 'package:dogtamagotchi/features/pet/models/accessory.dart';
import 'package:dogtamagotchi/features/pet/models/dog_breed.dart';
import 'package:dogtamagotchi/features/pet/models/pet.dart';
import 'package:dogtamagotchi/features/pet/models/trick.dart';
import 'package:dogtamagotchi/features/pet/state/dog_animation_state.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:dogtamagotchi/features/pet/state/sync_status.dart';
import 'package:dogtamagotchi/features/user/state/user_progress_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _hungerDecayPerMin = 3.0;
const _happinessDecayPerMin = 1.5;
const _energyDecayPerMin = 1.0;
const _hygieneDecayPerMin = 0.5;
const _energyGainSleepPerMin = 4.0;
const _maxOfflineMinutes = 240.0;

enum TrickActionResult { success, sleeping, locked, lowEnergy, alreadyLearned, invalid }

class PetStateNotifier extends StateNotifier<PetState> {
  PetStateNotifier(
    this._repo,
    this._local,
    this._remote,
    this._syncStatus,
    this._progress,
    this._dogAnimState,
    this._activePetId,
    this._initialActivePetId,
  ) : super(PetState.initial()) {
    _bootstrap();
  }

  final PetRepository _repo;
  final PetLocalDataSource _local;
  final PetRemoteSyncService _remote;
  final StateController<SyncStatus> _syncStatus;
  final UserProgressNotifier _progress;
  final StateController<DogAnimationState> _dogAnimState;
  final StateController<String?> _activePetId;
  final String? _initialActivePetId;

  Timer? _ticker;
  late String _currentPetId;
  final List<int> _petDogEpochMs = <int>[];

  List<Pet> get pets => _repo.loadAll();

  Future<void> _bootstrap() async {
    final activePet = _repo.getActive(activeId: _initialActivePetId);
    _currentPetId = activePet.id;
    _activePetId.state = activePet.id;

    state = _applyOfflineDecay(activePet.state).copyWith(
      tricks: _normalizeTricks(activePet.state.tricks),
      activeAccessories: _normalizeAccessories(activePet.state.activeAccessories),
    );
    await _saveCurrent();

    await _progress.onAppOpenUtc();

    if (_local.isFirstOpenToday()) {
      await addXP(25);
      await _local.writeLastOpenDateToday();
    }

    await _progress.updateMaxDogsOwned(_repo.loadAll().length);
    await _progress.updateMaxLevelReached(state.level);

    await NotificationService.instance.rescheduleForPet(state, _local.readNotificationSettings());

    _syncStatus.state = SyncStatus.idle;
    _dogAnimState.state = state.isSleeping ? DogAnimationState.sleeping : _idleMoodAnim();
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



  Map<String, bool> _normalizeAccessories(Map<String, bool> current) {
    final next = <String, bool>{...current};
    for (final accessory in accessoriesCatalog) {
      next.putIfAbsent(accessory.id, () => false);
    }
    return next;
  }

  Future<bool> toggleAccessory(String accessoryId) async {
    Accessory? target;
    for (final a in accessoriesCatalog) {
      if (a.id == accessoryId) {
        target = a;
        break;
      }
    }
    if (target == null) return false;
    if (state.level < target.unlockLevel) return false;

    final current = _normalizeAccessories(state.activeAccessories);
    current[target.id] = !(current[target.id] ?? false);
    state = state.copyWith(
      activeAccessories: current,
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
    return true;
  }

  Map<String, TrickProgress> _normalizeTricks(Map<String, TrickProgress> current) {
    final next = <String, TrickProgress>{...current};
    for (final trick in tricksCatalog) {
      next.putIfAbsent(trick.id, () => const TrickProgress(learned: false, practiceCount: 0));
    }
    return next;
  }

  PetState _applyOfflineDecay(PetState saved) {
    final elapsedMs = DateTime.now().millisecondsSinceEpoch - saved.lastUpdatedEpochMs;
    final elapsedMin = (elapsedMs / 60000).clamp(0.0, _maxOfflineMinutes);
    if (elapsedMin < 1) return saved;
    return _decayState(saved, elapsedMin);
  }

  Future<void> _tick() async {
    state = _decayState(state, 1.0);
    state = state.copyWith(lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch);
    await _saveCurrent();
  }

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


  DogAnimationState _idleMoodAnim() => switch (state.mood) {
        'sleeping' => DogAnimationState.sleeping,
        'happy' => DogAnimationState.happy,
        'sad' => DogAnimationState.sad,
        _ => DogAnimationState.idle,
      };

  void _setActionAnim(DogAnimationState actionState, {Duration hold = const Duration(milliseconds: 420)}) {
    _dogAnimState.state = actionState;
    Timer(hold, () {
      _dogAnimState.state = _idleMoodAnim();
    });
  }


  int _computeLevel(int xp) => (1 + (xp ~/ 150)).clamp(1, 10);

  Future<void> addXP(int amount) async {
    if (amount <= 0) return;
    final nextXp = (state.xp + amount).clamp(0, 1499);
    final nextLevel = _computeLevel(nextXp);
    state = state.copyWith(
      xp: nextXp,
      level: nextLevel,
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
    await _progress.addTotalXp(amount);
    await _progress.updateMaxLevelReached(nextLevel);
  }


  Future<TrickActionResult> practiceTrick(String trickId) async {
    if (state.isSleeping) return TrickActionResult.sleeping;

    Trick? trick;
    for (final t in tricksCatalog) {
      if (t.id == trickId) {
        trick = t;
        break;
      }
    }
    if (trick == null) return TrickActionResult.invalid;
    if (state.level < trick.requiredLevel) return TrickActionResult.locked;
    if (state.energy < trick.energyCost) return TrickActionResult.lowEnergy;

    final current = state.tricks[trickId] ?? const TrickProgress(learned: false, practiceCount: 0);
    if (current.learned) return TrickActionResult.alreadyLearned;

    final nextCount = current.practiceCount + 1;
    final learnedNow = nextCount >= trick.requiredPractices;
    final updated = <String, TrickProgress>{
      ...state.tricks,
      trickId: current.copyWith(
        practiceCount: nextCount,
        learned: learnedNow || current.learned,
      ),
    };

    state = state.copyWith(
      energy: (state.energy - trick.energyCost).clamp(0.0, 100.0),
      tricks: updated,
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    _setActionAnim(DogAnimationState.trick, hold: const Duration(milliseconds: 700));
    await _saveCurrent();

    if (learnedNow) {
      await addXP(75);
      final learnedCount = updated.values.where((e) => e.learned).length;
      await _progress.updateTricksLearned(learnedCount);
      _dogAnimState.state = DogAnimationState.happy;
    }

    return TrickActionResult.success;
  }

  Future<TrickActionResult> performTrick(String trickId) async {
    if (state.isSleeping) return TrickActionResult.sleeping;

    Trick? trick;
    for (final t in tricksCatalog) {
      if (t.id == trickId) {
        trick = t;
        break;
      }
    }
    if (trick == null) return TrickActionResult.invalid;

    final current = state.tricks[trickId] ?? const TrickProgress(learned: false, practiceCount: 0);
    if (!current.learned) return TrickActionResult.locked;

    state = state.copyWith(
      happiness: (state.happiness + 5).clamp(0.0, 100.0),
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    _setActionAnim(DogAnimationState.trick, hold: const Duration(milliseconds: 700));
    await _saveCurrent();
    await addXP(5);

    return TrickActionResult.success;
  }


  Future<String> applyCatchResult(int score) async {
    await _progress.incCatchSessions();
    var xpGain = 0;
    var happinessDelta = 0.0;
    var energyDelta = 0.0;
    late final String status;

    if (score <= 0) {
      status = 'Missed them all! Try again! 😅';
    } else if (score <= 4) {
      xpGain = 5;
      happinessDelta = 10;
      status = 'Good try! 🎾';
    } else if (score <= 9) {
      xpGain = 30;
      happinessDelta = 20;
      energyDelta = -10;
      status = 'Amazing! $score catches! 🌟';
    } else {
      xpGain = 60;
      happinessDelta = 30;
      energyDelta = -15;
      status = 'LEGENDARY! 🏆';
    }

    if (happinessDelta != 0 || energyDelta != 0) {
      state = state.copyWith(
        happiness: (state.happiness + happinessDelta).clamp(0.0, 100.0),
        energy: (state.energy + energyDelta).clamp(0.0, 100.0),
        lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
      );
      await _saveCurrent();
    }

    if (xpGain > 0) {
      await addXP(xpGain);
    }

    return status;
  }

  Future<void> feed() async {
    if (state.isSleeping) return;
    _setActionAnim(DogAnimationState.eating, hold: const Duration(milliseconds: 520));
    state = state.copyWith(
      hunger: (state.hunger + 35).clamp(0.0, 100.0),
      happiness: (state.happiness + 5).clamp(0.0, 100.0),
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
    await _progress.incFeed();
    await addXP(10);
  }

  Future<void> play() async {
    if (state.isSleeping || state.energy < 10) return;
    _setActionAnim(DogAnimationState.jumping, hold: const Duration(milliseconds: 650));
    state = state.copyWith(
      happiness: (state.happiness + 25).clamp(0.0, 100.0),
      energy: (state.energy - 15).clamp(0.0, 100.0),
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
    await addXP(15);
  }

  Future<void> startSleep() async {
    if (state.isSleeping) return;
    _dogAnimState.state = DogAnimationState.sleeping;
    state = state.copyWith(
      isSleeping: true,
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
  }

  Future<void> wakeUp() async {
    if (!state.isSleeping) return;
    _dogAnimState.state = DogAnimationState.idle;
    state = state.copyWith(
      isSleeping: false,
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
    await addXP(20);
  }

  Future<void> bath() async {
    if (state.isSleeping) return;
    _setActionAnim(DogAnimationState.bathing);
    state = state.copyWith(
      hygiene: (state.hygiene + 40).clamp(0.0, 100.0),
      happiness: (state.happiness + 5).clamp(0.0, 100.0),
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
    await addXP(10);
  }

  Future<void> petDog() async {
    if (state.isSleeping) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    _petDogEpochMs.removeWhere((t) => now - t > 60000);
    final canAwardXp = _petDogEpochMs.length < 5;
    _petDogEpochMs.add(now);

    _setActionAnim(DogAnimationState.petting);
    state = state.copyWith(
      happiness: (state.happiness + 10).clamp(0.0, 100.0),
      lastUpdatedEpochMs: now,
    );
    await _saveCurrent();
    if (canAwardXp) {
      await addXP(3);
    }
  }

  Future<void> rename(String newName) async {
    state = state.copyWith(
      name: newName,
      lastUpdatedEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveCurrent();
    _dogAnimState.state = _idleMoodAnim();
  }

  Future<void> switchActivePet(String id) async {
    if (id == _currentPetId) return;
    final found = _repo.loadAll().where((p) => p.id == id).toList();
    if (found.isEmpty) return;

    _currentPetId = id;
    _activePetId.state = id;
    state = _applyOfflineDecay(found.first.state).copyWith(
      tricks: _normalizeTricks(found.first.state.tricks),
      activeAccessories: _normalizeAccessories(found.first.state.activeAccessories),
    );
    _dogAnimState.state = state.isSleeping ? DogAnimationState.sleeping : _idleMoodAnim();
    await _saveCurrent();
    await NotificationService.instance.rescheduleForPet(state, _local.readNotificationSettings());
  }

  Future<bool> adoptPet({required String name, required DogBreed breed}) async {
    if (_repo.loadAll().length >= 3) return false;
    final pet = Pet(
      id: 'pet_${DateTime.now().microsecondsSinceEpoch}',
      state: PetState.initial().copyWith(
        name: name,
        breed: breed,
        xp: 0,
        level: 1,
        tricks: _normalizeTricks(const {}),
        activeAccessories: _normalizeAccessories(const {}),
      ),
    );
    await _repo.save(pet);
    await _progress.updateMaxDogsOwned(_repo.loadAll().length);
    await switchActivePet(pet.id);
    _dogAnimState.state = DogAnimationState.happy;
    return true;
  }

  Future<bool> deletePet(String id) async {
    final all = _repo.loadAll();
    if (all.length <= 1) return false;
    if (id == _currentPetId) return false;
    await _repo.delete(id);
    return true;
  }

  Future<void> _saveCurrent() async {
    await _repo.save(Pet(id: _currentPetId, state: state));
  }
}
