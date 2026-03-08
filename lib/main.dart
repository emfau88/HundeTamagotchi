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

  final legacyBox = await Hive.openBox<Map>(PetLocalDataSource.boxName);
  final petsBox = await Hive.openBox<List>(PetRepository.boxName);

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
