import 'package:dogtamagotchi/app.dart';
import 'package:dogtamagotchi/core/providers.dart';
import 'package:dogtamagotchi/features/pet/data/pet_local_data_source.dart';
import 'package:dogtamagotchi/features/notifications/notification_service.dart';
import 'package:dogtamagotchi/features/pet/data/pet_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  late final Box<Map> legacyBox;
  late final Box<List> petsBox;

  try {
    legacyBox = await Hive.openBox<Map>(PetLocalDataSource.boxName);
  } catch (_) {
    await Hive.deleteBoxFromDisk(PetLocalDataSource.boxName);
    legacyBox = await Hive.openBox<Map>(PetLocalDataSource.boxName);
  }

  try {
    petsBox = await Hive.openBox<List>(PetRepository.boxName);
  } catch (_) {
    await Hive.deleteBoxFromDisk(PetRepository.boxName);
    petsBox = await Hive.openBox<List>(PetRepository.boxName);
  }

  final repo = PetRepository(petsBox);
  await repo.migrateFromLegacy(legacyBox);
  await NotificationService.instance.init();

  runApp(
    ProviderScope(
      overrides: [
        petBoxProvider.overrideWithValue(legacyBox),
        petsBoxProvider.overrideWithValue(petsBox),
      ],
      child: const DogTamagotchiApp(),
    ),
  );
}
