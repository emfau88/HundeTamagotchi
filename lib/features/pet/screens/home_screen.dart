import 'package:dogtamagotchi/core/providers.dart';
import 'package:dogtamagotchi/features/minigame/catch_minigame_screen.dart';
import 'package:dogtamagotchi/features/notifications/screens/notification_settings_screen.dart';
import 'package:dogtamagotchi/features/pet/models/accessory.dart';
import 'package:dogtamagotchi/features/pet/models/dog_breed.dart';
import 'package:dogtamagotchi/features/pet/widgets/dog_painter_widget.dart';
import 'package:dogtamagotchi/features/user/screens/profile_screen.dart';
import 'package:dogtamagotchi/features/user/state/achievement.dart';
import 'package:dogtamagotchi/features/pet/models/pet.dart';
import 'package:dogtamagotchi/features/pet/models/trick.dart';
import 'package:dogtamagotchi/features/pet/state/dog_animation_state.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── COLOURS (aus Spec Section 5.1) ──────────────────────────────
const _kDark = Color(0xFF2d3436);
const _kAccent = Color(0xFFe17055);
const _kYellow = Color(0xFFfdcb6e);
const _kMint = Color(0xFF55efc4);
const _kBlue = Color(0xFF74b9ff);
const _kPink = Color(0xFFfd79a8);
const _kCyan = Color(0xFF81ecec);
const _kLavender = Color(0xFFa29bfe);
const _kFloorRed = Color(0xFFd63031);
const _kBgStart = Color(0xFFffeaa7);
const _kBgMid = Color(0xFFfab1a0);
const _kBgEnd = Color(0xFFfd79a8);

class DogHomeScreen extends ConsumerStatefulWidget {
  const DogHomeScreen({super.key});

  @override
  ConsumerState<DogHomeScreen> createState() => _DogHomeScreenState();
}

class _DogHomeScreenState extends ConsumerState<DogHomeScreen> {
  int? _lastSeenLevel;
  final GlobalKey<ParticleOverlayState> _particleKey = GlobalKey<ParticleOverlayState>();
  Set<String> _seenAchievementIds = <String>{};
  int? _lastSeenStreak;

  @override
  void initState() {
    super.initState();
    ref.listenManual(userProgressProvider, (prev, next) {
      final current = next.unlockedAchievementIds.toSet();
      if (_seenAchievementIds.isEmpty) {
        _seenAchievementIds = current;
        _lastSeenStreak = next.streak;
        return;
      }

      if (_lastSeenStreak != null && next.streak > _lastSeenStreak! && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🔥 Daily streak: Day ${next.streak}!'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
      _lastSeenStreak = next.streak;

      final newlyUnlocked = current.difference(_seenAchievementIds);
      if (newlyUnlocked.isNotEmpty && mounted) {
        final id = newlyUnlocked.first;
        final achievement = achievementCatalog.where((a) => a.id == id).firstOrNull;
        final title = achievement?.title ?? 'Achievement unlocked';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🏆 Achievement unlocked: $title'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
      _seenAchievementIds = current;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pet = ref.watch(petStateProvider);
    final notifier = ref.read(petStateProvider.notifier);
    final activePetId = ref.watch(activePetIdProvider);
    final pets = notifier.pets;

    if (_lastSeenLevel == null) {
      _lastSeenLevel = pet.level;
    } else if (pet.level > _lastSeenLevel!) {
      final reachedLevel = pet.level;
      _lastSeenLevel = reachedLevel;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog<void>(
          context: context,
          barrierDismissible: true,
          builder: (_) => _LevelUpDialog(name: pet.name, level: reachedLevel),
        );
      });
    } else {
      _lastSeenLevel = pet.level;
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_kBgStart, _kBgMid, _kBgEnd],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: _GameCard(pet: pet, pets: pets, activePetId: activePetId, particleKey: _particleKey),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── GAME CARD ────────────────────────────────────────────────────
class _GameCard extends ConsumerWidget {
  const _GameCard({required this.pet, required this.pets, required this.activePetId, required this.particleKey});

  final PetState pet;
  final List<Pet> pets;
  final String? activePetId;
  final GlobalKey<ParticleOverlayState> particleKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _kDark, width: 4),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _CardHeader(
            petName: pet.name,
            breed: pet.breed,
            level: pet.level,
            onOpenSettings: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const NotificationSettingsScreen()),
              );
            },
            onOpenProfile: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          _PetSwitcher(pets: pets, activePetId: activePetId),
          _DogViewport(pet: pet, particleKey: particleKey),
          const SizedBox(height: 12),
          _StatusText(pet: pet),
          const SizedBox(height: 12),
          _StatBars(pet: pet),
          const SizedBox(height: 16),
          _ActionButtons(pet: pet, particleKey: particleKey),
          const SizedBox(height: 12),
          _XpProgressBar(pet: pet),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ── HEADER ───────────────────────────────────────────────────────
class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.petName, required this.breed, required this.level, required this.onOpenSettings, required this.onOpenProfile});

  final String petName;
  final DogBreed breed;
  final int level;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Column(
        children: [
          Text(
            '🐾 ${breed.displayName} Buddy',
            style: const TextStyle(
              fontFamily: null,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: _kDark,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  petName,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: null,
                    fontSize: 20,
                    color: breed.accent,
                  ),
                ).animate().fadeIn(duration: 300.ms),
              ),
              const SizedBox(width: 6),
              _LevelChip(level: level),
              const SizedBox(width: 6),
              _RenameButton(currentName: petName),
              IconButton(
                onPressed: onOpenProfile,
                icon: const Icon(Icons.person_rounded, size: 20),
                tooltip: 'Profile',
              ),
              IconButton(
                onPressed: onOpenSettings,
                icon: const Icon(Icons.notifications_active_rounded, size: 20),
                tooltip: 'Notification settings',
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class _PetSwitcher extends ConsumerWidget {
  const _PetSwitcher({required this.pets, required this.activePetId});

  final List<Pet> pets;
  final String? activePetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(petStateProvider.notifier);

    return SizedBox(
      height: 110,
      child: ListView.separated(
        clipBehavior: Clip.hardEdge,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: pets.length + 1,
        separatorBuilder: (_, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          if (index == pets.length) {
            final atMax = pets.length >= 3;
            return _AddPetCard(
              disabled: atMax,
              onTap: () {
                if (atMax) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Max 3 dogs')),
                  );
                  return;
                }
                _openAdoptSheet(context, ref);
              },
            );
          }

          final p = pets[index];
          final st = p.state;
          final isActive = p.id == activePetId;
          return GestureDetector(
            onTap: () => notifier.switchActivePet(p.id),
            onLongPress: isActive
                ? null
                : () async {
                    final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Delete dog?'),
                            content: Text(
                              'Are you sure you want to say goodbye to ${st.name}? This cannot be undone.',
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                              FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                            ],
                          ),
                        ) ??
                        false;
                    if (!ok) return;
                    final deleted = await notifier.deletePet(p.id);
                    if (!deleted && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('At least 1 dog required')),
                      );
                    }
                  },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 110,
              height: 85,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isActive ? st.breed.accent : _kDark, width: isActive ? 3 : 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(st.breed.baseEmoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(height: 4),
                  Text(
                    st.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: _moodDotColor(st.mood),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AddPetCard extends StatelessWidget {
  const _AddPetCard({required this.onTap, required this.disabled});

  final VoidCallback onTap;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 96,
        decoration: BoxDecoration(
          color: disabled ? Colors.grey.shade300 : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _kDark, width: 2),
        ),
        child: const Center(
          child: Text('+', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

Color _moodDotColor(String mood) {
  switch (mood) {
    case 'happy':
      return Colors.green;
    case 'sad':
      return Colors.blueGrey;
    case 'hungry':
      return Colors.orange;
    case 'tired':
      return Colors.deepPurple;
    case 'sleeping':
      return Colors.indigo;
    case 'sick':
      return Colors.teal;
    default:
      return Colors.grey;
  }
}

Future<void> _openAdoptSheet(BuildContext context, WidgetRef ref) async {
  DogBreed? breed;
  final nameCtrl = TextEditingController();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) {
      int step = 0;
      return StatefulBuilder(
        builder: (ctx, setModal) {
          if (step == 0) {
            final breeds = DogBreed.values;
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Choose Breed', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ...breeds.map((b) => ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        tileColor: Colors.white,
                        leading: Text(b.baseEmoji, style: const TextStyle(fontSize: 28)),
                        title: Text(b.displayName),
                        subtitle: Text(_breedDesc(b)),
                        onTap: () {
                          breed = b;
                          setModal(() => step = 1);
                        },
                      )),
                ],
              ),
            );
          }

          if (step == 1) {
            return Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Name your dog', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    maxLength: 20,
                    decoration: const InputDecoration(hintText: 'Give your pup a name...'),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) return;
                      setModal(() => step = 2);
                    },
                    child: const Text('Confirm'),
                  ),
                ],
              ),
            );
          }

          final finalName = nameCtrl.text.trim();
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text((breed ?? DogBreed.bulldog).baseEmoji, style: const TextStyle(fontSize: 72))
                    .animate()
                    .scale(begin: const Offset(0.7, 0.7), end: const Offset(1, 1), duration: 420.ms, curve: Curves.elasticOut),
                const SizedBox(height: 10),
                Text('$finalName is excited to meet you! 🎉'),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () async {
                    final ok = await ref.read(petStateProvider.notifier).adoptPet(
                          name: finalName,
                          breed: breed ?? DogBreed.bulldog,
                        );
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Max 3 dogs')),
                      );
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

String _breedDesc(DogBreed b) {
  switch (b) {
    case DogBreed.bulldog:
      return 'Sturdy, goofy and always up for cuddles.';
    case DogBreed.airedaleTerrier:
      return 'Curious explorer with playful energy.';
    case DogBreed.weimaraner:
      return 'Graceful runner with a loyal heart.';
  }
}



class _RenameButton extends ConsumerWidget {
  const _RenameButton({required this.currentName});

  final String currentName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        final c = TextEditingController(text: currentName);
        final val = await showDialog<String>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Rename dog'),
            content: TextField(controller: c, maxLength: 20),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('Confirm')),
            ],
          ),
        );
        if (val == null || val.isEmpty) return;
        await ref.read(petStateProvider.notifier).rename(val);
      },
      child: const Icon(Icons.edit, size: 18, color: _kDark),
    );
  }
}

// ── DOG VIEWPORT ─────────────────────────────────────────────────
class _DogViewport extends ConsumerWidget {
  const _DogViewport({required this.pet, required this.particleKey});

  final PetState pet;
  final GlobalKey<ParticleOverlayState> particleKey;

  Color get _roomColor {
    switch (pet.mood) {
      case 'sleeping':
        return const Color(0xFF636e72);
      case 'hungry':
        return const Color(0xFFfdcb6e);
      case 'sad':
        return const Color(0xFF74b9ff);
      case 'sick':
        return const Color(0xFF55efc4);
      case 'happy':
        return const Color(0xFF81ecec);
      default:
        return const Color(0xFF74b9ff);
    }
  }

  DogAnimationState _resolvedAnimationState(DogAnimationState action) {
    if (action != DogAnimationState.idle) return action;
    switch (pet.mood) {
      case 'sleeping':
        return DogAnimationState.sleeping;
      case 'happy':
        return DogAnimationState.happy;
      case 'sad':
        return DogAnimationState.sad;
      default:
        return DogAnimationState.idle;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kDark, width: 4),
      ),
      clipBehavior: Clip.hardEdge,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_roomColor.withValues(alpha: 0.6), _roomColor],
          ),
        ),
        child: Stack(
          children: [
            // Floor
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 60,
                decoration: const BoxDecoration(
                  color: _kFloorRed,
                  border: Border(top: BorderSide(color: _kDark, width: 3)),
                ),
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _kDark, width: 3),
                      gradient: const LinearGradient(
                        colors: [_kYellow, _kAccent, _kYellow, _kAccent],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            _MoodAtmosphere(mood: pet.mood),

            _NightOverlay(),

            _AccessoryOverlay(activeAccessories: pet.activeAccessories, level: pet.level),

            // Dog
            Positioned.fill(
              child: Center(
                child: ParticleOverlay(
                  key: particleKey,
                  breed: pet.breed,
                  animationState: _resolvedAnimationState(ref.watch(dogAnimationStateProvider)),
                  isBlushing: false,
                  onTap: () {
                    ref.read(petStateProvider.notifier).petDog();
                    particleKey.currentState?.showHearts();
                  },
                ),
              ),
            ),

            const Positioned(
              top: 26,
              left: 0,
              right: 0,
              child: _FloatingDogEffect(),
            ),

            // Level badge
            Positioned(
              top: 10,
              left: 10,
              child: _LevelBadge(),
            ),

            // ZZZ overlay when sleeping
            if (pet.isSleeping)
              Positioned(
                top: 20,
                right: 30,
                child: const _ZzzOverlay(),
              ),
          ],
        ),
      ),
    );
  }
}

// ── BREATHING DOG ────────────────────────────────────────────────
// Übernommen 1:1 aus app.dart — gleiche AnimationController-Logik
class _BreathingDog extends ConsumerStatefulWidget {
  const _BreathingDog({required this.mood, required this.breed});

  final String mood;
  final DogBreed breed;

  @override
  ConsumerState<_BreathingDog> createState() => _BreathingDogState();
}

class _BreathingDogState extends ConsumerState<_BreathingDog> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  String get _emoji => widget.breed.baseEmoji;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.mood == 'sleeping' ? 2000 : 1300,
      ),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_BreathingDog old) {
    super.didUpdateWidget(old);
    // Schlafen = langsameres Atmen
    if (old.mood != widget.mood) {
      _controller.duration = Duration(
        milliseconds: widget.mood == 'sleeping' ? 2000 : 1300,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animState = ref.watch(dogAnimationStateProvider);

    Duration base = const Duration(milliseconds: 1800);
    double begin = 0.97;
    double end = 1.03;
    double rotation = 0;

    switch (animState) {
      case DogAnimationState.sleeping:
        base = const Duration(milliseconds: 3000);
        begin = 0.98;
        end = 1.02;
        rotation = 0.09;
        break;
      case DogAnimationState.happy:
        base = const Duration(milliseconds: 1200);
        begin = 0.96;
        end = 1.05;
        rotation = 0.05;
        break;
      case DogAnimationState.sad:
        begin = 0.96;
        end = 1.01;
        break;
      default:
        break;
    }

    Widget dog = ScaleTransition(
      scale: Tween<double>(begin: begin, end: end).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: Transform.rotate(
        angle: rotation,
        child: Text(_emoji, style: const TextStyle(fontSize: 72)),
      ),
    );

    if (animState == DogAnimationState.eating) {
      dog = dog
          .animate(key: const ValueKey('eat'))
          .moveY(begin: 0, end: -10, duration: 150.ms)
          .then()
          .moveY(begin: -10, end: 0, duration: 150.ms)
          .then()
          .moveY(begin: 0, end: -10, duration: 150.ms)
          .then()
          .moveY(begin: -10, end: 0, duration: 150.ms);
    } else if (animState == DogAnimationState.jumping) {
      dog = dog
          .animate(key: const ValueKey('jump'))
          .scaleXY(begin: 1.0, end: 1.2, duration: 120.ms)
          .then()
          .scaleXY(begin: 1.2, end: 0.9, duration: 120.ms)
          .moveY(begin: 0, end: -30, duration: 180.ms, curve: Curves.elasticOut)
          .then()
          .moveY(begin: -30, end: 0, duration: 180.ms, curve: Curves.elasticOut);
    } else if (animState == DogAnimationState.trick) {
      dog = dog
          .animate(key: const ValueKey('trick'))
          .rotate(begin: -0.25, end: 0.25, duration: 140.ms)
          .then()
          .rotate(begin: 0.25, end: -0.25, duration: 140.ms)
          .then()
          .rotate(begin: -0.25, end: 0, duration: 140.ms);
    } else if (animState == DogAnimationState.petting) {
      dog = dog
          .animate(key: const ValueKey('pet'))
          .rotate(begin: -0.14, end: 0.14, duration: 150.ms)
          .then()
          .rotate(begin: 0.14, end: 0, duration: 150.ms);
    } else if (animState == DogAnimationState.bathing) {
      dog = dog
          .animate(key: const ValueKey('bath'))
          .rotate(begin: -0.18, end: 0.18, duration: 100.ms)
          .then()
          .rotate(begin: 0.18, end: -0.18, duration: 100.ms)
          .then()
          .rotate(begin: -0.18, end: 0, duration: 100.ms);
    }

    if (_controller.duration != base) {
      _controller.duration = base;
      _controller.repeat(reverse: true);
    }
    return dog;
  }
}

class _MoodAtmosphere extends StatelessWidget {
  const _MoodAtmosphere({required this.mood});

  final String mood;

  @override
  Widget build(BuildContext context) {
    if (mood == 'happy') {
      return Positioned.fill(
        child: IgnorePointer(
          child: Align(
            alignment: Alignment.topCenter,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                3,
                (i) => Text('✨', style: const TextStyle(fontSize: 16))
                    .animate(onPlay: (c) => c.repeat())
                    .fadeIn(delay: (i * 180).ms, duration: 600.ms)
                    .then()
                    .fadeOut(duration: 900.ms),
              ),
            ),
          ),
        ),
      );
    }
    if (mood == 'sleeping') {
      return const Positioned(top: 8, right: 14, child: _ZzzOverlay());
    }
    if (mood == 'hungry') {
      return Positioned(
        top: 14,
        left: 0,
        right: 0,
        child: const Text('🦴', textAlign: TextAlign.center)
            .animate(onPlay: (c) => c.repeat())
            .moveX(begin: -70, end: 70, duration: 2200.ms, curve: Curves.easeInOut)
            .fadeIn(duration: 300.ms)
            .then()
            .fadeOut(duration: 400.ms),
      );
    }
    return const SizedBox.shrink();
  }
}

class _NightOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final h = DateTime.now().hour;
    final isNight = h >= 20 || h < 7;
    if (!isNight) return const SizedBox.shrink();
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black.withValues(alpha: 0.15), Colors.black.withValues(alpha: 0.08)],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccessoryOverlay extends StatelessWidget {
  const _AccessoryOverlay({required this.activeAccessories, required this.level});

  final Map<String, bool> activeAccessories;
  final int level;

  @override
  Widget build(BuildContext context) {
    final unlockedAndActive = accessoriesCatalog.where((a) {
      final isActive = activeAccessories[a.id] ?? false;
      return isActive && level >= a.unlockLevel;
    }).toList(growable: false);

    if (unlockedAndActive.isEmpty) return const SizedBox.shrink();

    return Positioned(
      top: 12,
      left: 16,
      right: 16,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final a in unlockedAndActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _kDark, width: 1),
              ),
              child: Text(a.emoji, style: const TextStyle(fontSize: 15)),
            ),
        ],
      ),
    );
  }
}

class _FloatingDogEffect extends ConsumerWidget {
  const _FloatingDogEffect();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(dogVisualEffectProvider);
    if (event == null) return const SizedBox.shrink();

    return IgnorePointer(
      child: SizedBox(
        height: 80,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(event.count, (index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(event.emoji, style: const TextStyle(fontSize: 24))
                  .animate(key: ValueKey('fx-${event.id}-$index'))
                  .moveY(begin: 10, end: -60, duration: 800.ms, curve: Curves.easeOut)
                  .moveX(begin: 0, end: (index.isEven ? -12 : 12).toDouble(), duration: 800.ms, curve: Curves.easeOut)
                  .fadeIn(delay: (index * 100).ms, duration: 120.ms)
                  .then()
                  .fadeOut(duration: 530.ms),
            );
          }),
        ),
      ),
    );
  }
}

// ── LEVEL BADGE ──────────────────────────────────────────────────
class _LevelBadge extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Einfache Level-Formel: Level = 1 + (XP / 150) — XP noch nicht im State,
    // Platzhalter Level 1 bis XP-System ergänzt wird
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _kYellow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kDark, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: const Text(
        'Level 1',
        style: TextStyle(
          fontFamily: null,
          fontSize: 14,
          color: _kDark,
        ),
      ),
    );
  }
}

// ── ZZZ OVERLAY ──────────────────────────────────────────────────
class _ZzzOverlay extends StatelessWidget {
  const _ZzzOverlay();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('z', style: TextStyle(fontSize: 18, color: Colors.white70))
            .animate(onPlay: (c) => c.repeat())
            .fadeIn(duration: 600.ms)
            .then()
            .fadeOut(duration: 600.ms),
        const Text('Z', style: TextStyle(fontSize: 26, color: Colors.white))
            .animate(onPlay: (c) => c.repeat())
            .fadeIn(delay: 400.ms, duration: 600.ms)
            .then()
            .fadeOut(duration: 600.ms),
      ],
    );
  }
}

// ── STATUS TEXT ──────────────────────────────────────────────────
class _StatusText extends ConsumerWidget {
  const _StatusText({required this.pet});

  final PetState pet;

  String get _message {
    switch (pet.mood) {
      case 'sleeping':
        return '💤 ${pet.name} schläft fest...';
      case 'hungry':
        return '🍖 ${pet.name} hat Hunger!';
      case 'sad':
        return '🥺 ${pet.name} ist einsam...';
      case 'tired':
        return '😪 ${pet.name} ist müde...';
      case 'sick':
        return '🤢 ${pet.name} fühlt sich nicht gut!';
      case 'happy':
        return '❤️ ${pet.name} ist glücklich!';
      default:
        return '🐾 ${pet.name} freut sich, dich zu sehen!';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accessoryStatus = ref.watch(accessoryStatusTextProvider);
    final text = accessoryStatus ?? _message;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: _kDark,
        ),
      ).animate(key: ValueKey(pet.mood)).fadeIn(duration: 300.ms),
    );
  }
}

// ── STAT BARS ────────────────────────────────────────────────────
class _StatBars extends StatelessWidget {
  const _StatBars({required this.pet});

  final PetState pet;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _StatBar(label: 'Hunger', icon: '🍖', value: pet.hunger),
          const SizedBox(height: 8),
          _StatBar(label: 'Happy', icon: '❤️', value: pet.happiness),
          const SizedBox(height: 8),
          _StatBar(label: 'Energy', icon: '⚡', value: pet.energy),
          const SizedBox(height: 8),
          _StatBar(label: 'Hygiene', icon: '🚿', value: pet.hygiene),
        ],
      ),
    );
  }
}

class _StatBar extends StatefulWidget {
  const _StatBar({
    required this.label,
    required this.icon,
    required this.value,
  });

  final String label;
  final String icon;
  final double value;

  @override
  State<_StatBar> createState() => _StatBarState();
}

class _StatBarState extends State<_StatBar> {
  double _prev = 0;

  @override
  void initState() {
    super.initState();
    _prev = widget.value;
  }

  @override
  void didUpdateWidget(covariant _StatBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _prev = oldWidget.value;
  }

  Color get _barColor {
    if (widget.value > 60) return Colors.green;
    if (widget.value >= 30) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 28,
          child: Text(widget.icon, style: const TextStyle(fontSize: 18)),
        ),
        const SizedBox(width: 6),
        if (widget.label == 'Hygiene' && widget.value < 40) const Text('💩'),
        Expanded(
          child: Container(
            height: 16,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _kDark, width: 1.5),
            ),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 500),
              opacity: widget.value < 30 ? 0.65 : 1.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: (widget.value / 100).clamp(0.0, 1.0)),
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                  builder: (context, animatedValue, _) {
                    final grew = widget.value > _prev;
                    return Container(
                      color: grew ? Colors.green.withValues(alpha: 0.18) : null,
                      child: LinearProgressIndicator(
                        value: animatedValue,
                        minHeight: 16,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(_barColor),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 36,
          child: Text(
            '${widget.value.toInt()}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _kDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _kYellow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kDark, width: 2),
      ),
      child: Text(
        'Lv $level',
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: _kDark),
      ),
    );
  }
}

class _XpProgressBar extends StatelessWidget {
  const _XpProgressBar({required this.pet});

  final PetState pet;

  @override
  Widget build(BuildContext context) {
    final progress = pet.levelProgress.clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              Text('XP ${pet.xp}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _kDark)),
              const Spacer(),
              Text('Level ${pet.level}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: _kDark)),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _kDark, width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 380),
                tween: Tween<double>(begin: 0, end: progress),
                builder: (context, v, child) => LinearProgressIndicator(
                  value: v,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(_kLavender),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelUpDialog extends StatelessWidget {
  const _LevelUpDialog({required this.name, required this.level});

  final String name;
  final int level;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          alignment: Alignment.center,
          children: [
          IgnorePointer(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                24,
                (i) => Text(i.isEven ? '🎉' : '✨', style: const TextStyle(fontSize: 18))
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(begin: -8, end: 8, duration: (500 + (i % 5) * 80).ms)
                    .fadeIn(duration: 220.ms),
              ),
            ),
          ),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _kDark, width: 3),
              ),
              child: Text(
                '$name reached Level $level! 🎉\n\nTap to dismiss',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _kDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── ACTION BUTTONS ───────────────────────────────────────────────
class _ActionButtons extends ConsumerWidget {
  const _ActionButtons({required this.pet, required this.particleKey});

  final PetState pet;
  final GlobalKey<ParticleOverlayState> particleKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(petStateProvider.notifier);
    final sleeping = pet.isSleeping;

    void triggerDogFx(String emoji, {int count = 3}) {
      final trigger = ref.read(dogAnimationTriggerProvider.notifier);
      trigger.state = trigger.state + 1;
      ref.read(dogVisualEffectProvider.notifier).state = DogVisualEffectEvent(
        id: trigger.state,
        emoji: emoji,
        count: count,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              _ActionBtn(
                label: 'FEED',
                icon: '🍖',
                color: const Color(0xFFfab1a0),
                onTap: sleeping ? null : () async {
                  await notifier.feed();
                  particleKey.currentState?.showFood();
                  triggerDogFx('🍖', count: 2);
                },
              ),
              const SizedBox(width: 10),
              _ActionBtn(
                label: 'PLAY',
                icon: '🎾',
                color: _kMint,
                onTap: sleeping ? null : () async {
                  await notifier.play();
                  particleKey.currentState?.showStars();
                  triggerDogFx('⭐', count: 2);
                  final trigger = ref.read(dogAnimationTriggerProvider.notifier);
                  await Future<void>.delayed(const Duration(milliseconds: 180));
                  trigger.state = trigger.state + 1;
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _ActionBtn(
                label: sleeping ? 'WAKE UP' : 'SLEEP',
                icon: sleeping ? '☀️' : 'ZZZ',
                color: _kBlue,
                onTap: sleeping
                    ? () async {
                        await notifier.wakeUp();
                        triggerDogFx('☀️', count: 2);
                      }
                    : () async {
                        await notifier.startSleep();
                        triggerDogFx('💤', count: 2);
                      },
              ),
              const SizedBox(width: 10),
              _ActionBtn(
                label: 'BATH',
                icon: '🚿',
                color: _kCyan,
                onTap: sleeping ? null : () async {
                  await notifier.bath();
                  particleKey.currentState?.showDroplets();
                  triggerDogFx('💧');
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _ActionBtn(
                label: 'PET',
                icon: '🤝',
                color: _kLavender,
                onTap: sleeping ? null : () async {
                  await notifier.petDog();
                  particleKey.currentState?.showHearts();
                  triggerDogFx('❤️');
                },
              ),
              const SizedBox(width: 10),
              _ActionBtn(
                label: 'TRICKS',
                icon: '🎓',
                color: _kPink,
                onTap: sleeping
                    ? null
                    : () {
                        _openTricksSheet(context, ref);
                      },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _ActionBtn(
                label: 'DRESS UP',
                icon: '👗',
                color: const Color(0xFFFFD166),
                onTap: () {
                  _openDressUpSheet(context, ref);
                },
              ),
              const SizedBox(width: 10),
              _ActionBtn(
                label: 'CATCH!',
                icon: '⚽',
                color: _kPink,
                onTap: sleeping || pet.energy <= 15
                    ? null
                    : () async {
                        final score = await Navigator.of(context).push<int>(
                          MaterialPageRoute(builder: (_) => const CatchMinigameScreen()),
                        );
                        if (!context.mounted || score == null) return;
                        final resultText = await notifier.applyCatchResult(score);
                        if (!context.mounted) return;
                        final name = ref.read(petStateProvider).name;
                        ref.read(accessoryStatusTextProvider.notifier).state = resultText;
                        Future<void>.delayed(const Duration(seconds: 4), () {
                          ref.read(accessoryStatusTextProvider.notifier).state = null;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('$name: $resultText')),
                        );
                      },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> _openDressUpSheet(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _DressUpSheet(),
  );
}

class _DressUpSheet extends ConsumerWidget {
  const _DressUpSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(petStateProvider);
    final notifier = ref.read(petStateProvider.notifier);

    Future<void> onToggle(Accessory a) async {
      final ok = await notifier.toggleAccessory(a.id);
      if (!context.mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unlocked at Level ${a.unlockLevel}')),
        );
        return;
      }

      final nowActive = ref.read(petStateProvider).activeAccessories[a.id] ?? false;
      if (nowActive) {
        final name = ref.read(petStateProvider).name;
        ref.read(accessoryStatusTextProvider.notifier).state = '$name looks adorable! ❤️';
        Future<void>.delayed(const Duration(seconds: 3), () {
          ref.read(accessoryStatusTextProvider.notifier).state = null;
        });
      }
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (context, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Dress Up',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _kDark),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  controller: controller,
                  itemCount: accessoriesCatalog.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.35,
                  ),
                  itemBuilder: (context, index) {
                    final a = accessoriesCatalog[index];
                    final locked = pet.level < a.unlockLevel;
                    final active = (pet.activeAccessories[a.id] ?? false) && !locked;

                    return InkWell(
                      onTap: () => onToggle(a),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: locked
                              ? Colors.grey.shade200
                              : (active ? const Color(0xFFE8F8F1) : Colors.white),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: active ? Colors.green.shade700 : _kDark, width: active ? 3 : 2),
                        ),
                        child: Stack(
                          children: [
                            if (locked)
                              const Positioned(
                                top: 0,
                                right: 0,
                                child: Icon(Icons.lock, size: 18, color: Colors.black54),
                              ),
                            if (active)
                              Positioned(
                                top: 0,
                                right: 0,
                                child: Icon(Icons.check_circle, size: 18, color: Colors.green.shade700),
                              ),
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(a.emoji, style: const TextStyle(fontSize: 28)),
                                  const SizedBox(height: 6),
                                  Text(
                                    a.name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontWeight: FontWeight.w700, color: _kDark),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    locked
                                        ? 'Level ${a.unlockLevel}'
                                        : (active ? 'Active' : 'Tap to wear'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: locked ? Colors.black54 : (active ? Colors.green.shade700 : Colors.black54),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

Future<void> _openTricksSheet(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _TricksSheet(),
  );
}

class _TricksSheet extends ConsumerWidget {
  const _TricksSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(petStateProvider);
    final notifier = ref.read(petStateProvider.notifier);

    Future<void> onPractice(Trick trick) async {
      final result = await notifier.practiceTrick(trick.id);
      if (!context.mounted) return;
      switch (result) {
        case TrickActionResult.success:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Practiced ${trick.name}!')),
          );
          break;
        case TrickActionResult.lowEnergy:
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Not enough energy.')),
          );
          break;
        case TrickActionResult.locked:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Locked until level ${trick.requiredLevel}.')),
          );
          break;
        case TrickActionResult.alreadyLearned:
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Already learned. Use Do It!')),
          );
          break;
        case TrickActionResult.sleeping:
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Your dog is sleeping.')),
          );
          break;
        case TrickActionResult.invalid:
          break;
      }
    }

    Future<void> onDoIt(Trick trick) async {
      final result = await notifier.performTrick(trick.id);
      if (!context.mounted) return;
      if (result == TrickActionResult.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${trick.name} performed! +5 XP, +5 happiness')),
        );
      }
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (context, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Tricks',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _kDark),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  controller: controller,
                  itemCount: tricksCatalog.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final trick = tricksCatalog[index];
                    final progress = pet.tricks[trick.id] ?? const TrickProgress(learned: false, practiceCount: 0);
                    final locked = pet.level < trick.requiredLevel;
                    final learned = progress.learned;
                    final practiceText = '${progress.practiceCount}/${trick.requiredPractices}';

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: locked ? Colors.grey.shade200 : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _kDark, width: 2),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: locked ? Colors.grey.shade300 : _kYellow.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(locked ? '🔒' : (learned ? '✅' : '🎯')),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      trick.name,
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _kDark),
                                    ),
                                    const SizedBox(height: 4),
                                    if (locked)
                                      Text('Locked • Level ${trick.requiredLevel}', style: const TextStyle(fontSize: 13))
                                    else if (learned)
                                      const Text('Learned • Do It! unlocked', style: TextStyle(fontSize: 13, color: Colors.green))
                                    else
                                      Text('Practice $practiceText', style: const TextStyle(fontSize: 13)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: (locked || learned || pet.energy < trick.energyCost)
                                      ? null
                                      : () => onPractice(trick),
                                  child: Text('Practice (-${trick.energyCost} energy)'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton(
                                  onPressed: learned ? () => onDoIt(trick) : null,
                                  child: const Text('Do It!'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActionBtn extends StatefulWidget {
  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  State<_ActionBtn> createState() => _ActionBtnState();
}

class _ActionBtnState extends State<_ActionBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;

    return Expanded(
      child: GestureDetector(
        onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: disabled
            ? null
            : (_) {
                setState(() => _pressed = false);
                widget.onTap?.call();
              },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
          decoration: BoxDecoration(
            color: disabled ? Colors.grey.shade300 : widget.color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _kDark, width: 3),
            boxShadow: disabled
                ? []
                : [
                    BoxShadow(
                      color: _kDark,
                      offset: Offset(0, _pressed ? 0 : 4),
                    ),
                  ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: TextStyle(
                  fontFamily: null,
                  fontSize: 16,
                  color: disabled ? Colors.grey : _kDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


extension _IterableFirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
