import 'package:dogtamagotchi/app.dart';
import 'package:dogtamagotchi/core/providers.dart';
import 'package:dogtamagotchi/features/pet/data/pet_local_data_source.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final box = await Hive.openBox<Map>(PetLocalDataSource.boxName);

  runApp(
    ProviderScope(
      overrides: [petBoxProvider.overrideWithValue(box)],
      child: const DogTamagotchiApp(),
    ),
  );
}
