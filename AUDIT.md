# HundeTamagotchi Project Audit

Generated on: 2026-03-09
Project root: `C:\Users\madde\bulldog\HundeTamagotchi`

## 1. PROJECT OVERVIEW
- App name: `dogtamagotchi` (UI branding: `Bulldog Buddy` / `DogTamagotchi`)
- Purpose: Single-player virtual dog care game (Tamagotchi style) with stats decay, actions (feed/play/sleep/bath/pet), tricks, dress-up accessories, multi-pet management, lightweight minigame, and local reminders.
- Target platform: Flutter multi-platform scaffold is present (Android, iOS, Web, Windows, Linux, macOS). Runtime/game UX is primarily built for mobile touch.
- Current version/state:
- `pubspec.yaml` version: `1.0.0+1`
- Architecture is local-first using Hive + Riverpod.
- Remote sync is stubbed only (no backend integration yet).
- Routing uses plain Navigator/Material routes (no dedicated router package).
- Tests are placeholder only.

## 2. COMPLETE FILE STRUCTURE
Notes:
- This section lists all tracked files/folders plus key non-tracked generated folders currently present.
- Generated caches/build outputs are intentionally not fully expanded because they are machine-generated and reproducible.

### Top-level folders (present in working tree)
- `.claude/` - Local Claude/Codex workspace settings.
- `.dart_tool/` - Flutter/Dart generated tool cache and build metadata (generated).
- `.git/` - Git repository metadata.
- `android/` - Android runner and Gradle project.
- `build/` - Generated build outputs (generated).
- `ios/` - iOS runner Xcode project.
- `lib/` - Application source code (main logic).
- `linux/` - Linux desktop runner.
- `macos/` - macOS desktop runner.
- `test/` - Dart/Flutter tests.
- `web/` - Web runner shell files/icons.
- `windows/` - Windows desktop runner.

### Top-level files
- `.flutter-plugins-dependencies` - Flutter-generated plugin dependency metadata.
- `.gitignore` - Ignore rules for generated/local files.
- `.metadata` - Flutter project metadata.
- `analysis_options.yaml` - Dart analyzer/lints configuration.
- `pubspec.lock` - Resolved package lockfile.
- `pubspec.yaml` - Package manifest, dependencies, version.
- `README.md` - Default Flutter starter readme (not project-specific).

### Tracked source tree (folders and files)
- `.claude/` - Local IDE/assistant config container.
- `.claude/settings.local.json` - Local Claude settings.

- `android/` - Android app/build definitions.
- `android/.gitignore` - Android-specific ignore rules.
- `android/build.gradle.kts` - Android top-level Gradle build config.
- `android/gradle.properties` - Gradle properties.
- `android/gradle/wrapper/` - Gradle wrapper folder.
- `android/gradle/wrapper/gradle-wrapper.properties` - Gradle wrapper config.
- `android/settings.gradle.kts` - Android Gradle project settings.
- `android/app/` - Android app module.
- `android/app/build.gradle.kts` - App module Gradle config.
- `android/app/src/` - Android source sets.
- `android/app/src/debug/` - Debug manifest source set.
- `android/app/src/debug/AndroidManifest.xml` - Debug Android manifest.
- `android/app/src/main/` - Main Android source set.
- `android/app/src/main/AndroidManifest.xml` - Main Android manifest.
- `android/app/src/main/kotlin/` - Kotlin source root.
- `android/app/src/main/kotlin/com/example/dogtamagotchi/` - Android package folder.
- `android/app/src/main/kotlin/com/example/dogtamagotchi/MainActivity.kt` - Flutter entry activity.
- `android/app/src/main/res/` - Android resources root.
- `android/app/src/main/res/drawable/launch_background.xml` - Launch background drawable.
- `android/app/src/main/res/drawable-v21/launch_background.xml` - API21+ launch background.
- `android/app/src/main/res/mipmap-hdpi/ic_launcher.png` - App icon (hdpi).
- `android/app/src/main/res/mipmap-mdpi/ic_launcher.png` - App icon (mdpi).
- `android/app/src/main/res/mipmap-xhdpi/ic_launcher.png` - App icon (xhdpi).
- `android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png` - App icon (xxhdpi).
- `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png` - App icon (xxxhdpi).
- `android/app/src/main/res/values/styles.xml` - Android styles.
- `android/app/src/main/res/values-night/styles.xml` - Night styles.
- `android/app/src/profile/AndroidManifest.xml` - Profile manifest source set.

- `ios/` - iOS runner project.
- `ios/.gitignore` - iOS ignore rules.
- `ios/Flutter/` - Flutter iOS generated/shared xcconfig files.
- `ios/Flutter/AppFrameworkInfo.plist` - iOS app framework plist.
- `ios/Flutter/Debug.xcconfig` - Debug xcconfig.
- `ios/Flutter/Release.xcconfig` - Release xcconfig.
- `ios/Runner/` - iOS app target source.
- `ios/Runner/AppDelegate.swift` - iOS app delegate.
- `ios/Runner/Info.plist` - iOS bundle configuration.
- `ios/Runner/Runner-Bridging-Header.h` - Swift/Obj-C bridging header.
- `ios/Runner/Assets.xcassets/` - iOS asset catalog.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/` - iOS app icon set folder.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json` - App icon manifest.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png` - iOS app icon 1024.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@1x.png` - iOS app icon 20@1x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@2x.png` - iOS app icon 20@2x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@3x.png` - iOS app icon 20@3x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@1x.png` - iOS app icon 29@1x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@2x.png` - iOS app icon 29@2x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@3x.png` - iOS app icon 29@3x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@1x.png` - iOS app icon 40@1x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@2x.png` - iOS app icon 40@2x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@3x.png` - iOS app icon 40@3x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@2x.png` - iOS app icon 60@2x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@3x.png` - iOS app icon 60@3x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@1x.png` - iOS app icon 76@1x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@2x.png` - iOS app icon 76@2x.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-83.5x83.5@2x.png` - iOS app icon 83.5@2x.
- `ios/Runner/Assets.xcassets/LaunchImage.imageset/` - Launch image set folder.
- `ios/Runner/Assets.xcassets/LaunchImage.imageset/Contents.json` - Launch image manifest.
- `ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png` - Launch image base.
- `ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@2x.png` - Launch image @2x.
- `ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png` - Launch image @3x.
- `ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md` - Launch image notes.
- `ios/Runner/Base.lproj/` - iOS storyboard localization base.
- `ios/Runner/Base.lproj/LaunchScreen.storyboard` - Launch screen storyboard.
- `ios/Runner/Base.lproj/Main.storyboard` - Main storyboard.
- `ios/Runner.xcodeproj/` - iOS Xcode project.
- `ios/Runner.xcodeproj/project.pbxproj` - Xcode project definition.
- `ios/Runner.xcodeproj/project.xcworkspace/contents.xcworkspacedata` - Workspace data.
- `ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist` - Workspace checks config.
- `ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/WorkspaceSettings.xcsettings` - Workspace settings.
- `ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme` - Xcode scheme.
- `ios/Runner.xcworkspace/contents.xcworkspacedata` - Runner workspace data.
- `ios/Runner.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist` - Workspace checks.
- `ios/Runner.xcworkspace/xcshareddata/WorkspaceSettings.xcsettings` - Workspace settings.
- `ios/RunnerTests/` - iOS unit tests folder.
- `ios/RunnerTests/RunnerTests.swift` - iOS placeholder test file.

- `lib/` - Main Dart source root.
- `lib/main.dart` - Application startup, Hive initialization, provider overrides.
- `lib/app.dart` - `MaterialApp`, splash screen, handoff to home screen.
- `lib/core/` - Shared core wiring.
- `lib/core/providers.dart` - Riverpod provider graph and shared state providers.
- `lib/features/` - Feature-first domain organization.
- `lib/features/minigame/` - Catch minigame feature.
- `lib/features/minigame/catch_minigame_screen.dart` - Falling-item tap minigame screen.
- `lib/features/notifications/` - Local notification feature.
- `lib/features/notifications/notification_service.dart` - Notification init/scheduling service.
- `lib/features/notifications/screens/` - Notification feature UI screens.
- `lib/features/notifications/screens/notification_settings_screen.dart` - Toggle-based notification preferences UI.
- `lib/features/notifications/state/` - Notification state/notifier types.
- `lib/features/notifications/state/notification_state.dart` - Notification settings model (+ map serialization).
- `lib/features/notifications/state/notification_settings_notifier.dart` - StateNotifier for saving settings.
- `lib/features/pet/` - Main pet gameplay feature.
- `lib/features/pet/data/` - Persistence/repository/sync data layer.
- `lib/features/pet/data/pet_local_data_source.dart` - Legacy/local Hive map IO (pet meta + notifications).
- `lib/features/pet/data/pet_repository.dart` - Multi-pet repository using `pets_box` list.
- `lib/features/pet/data/pet_remote_sync_service.dart` - Placeholder in-memory remote sync service.
- `lib/features/pet/models/` - Domain model entities/enums/catalogs.
- `lib/features/pet/models/accessory.dart` - Accessory model and accessory catalog constants.
- `lib/features/pet/models/dog_breed.dart` - Breed enum + UI metadata and key mapping.
- `lib/features/pet/models/pet.dart` - Pet aggregate model (`id` + `PetState`).
- `lib/features/pet/models/trick.dart` - Trick model and trick catalog constants.
- `lib/features/pet/screens/` - Pet UI screens.
- `lib/features/pet/screens/home_screen.dart` - Main game screen and all in-screen components/sheets.
- `lib/features/pet/state/` - Pet state and state transitions.
- `lib/features/pet/state/dog_animation_state.dart` - Animation state enum.
- `lib/features/pet/state/pet_state.dart` - Core pet state model + `TrickProgress`.
- `lib/features/pet/state/pet_state_notifier.dart` - Main gameplay logic/state machine (`StateNotifier`).
- `lib/features/pet/state/sync_status.dart` - Sync status enum.
- `lib/features/pet/widgets/` - Custom drawing and visual effect widgets.
- `lib/features/pet/widgets/dog_painter_widget.dart` - CustomPaint dog renderer + particle overlay widgets.
- `lib/features/user/` - User identity/profile feature placeholder.
- `lib/features/user/state/` - User state models.
- `lib/features/user/state/user_profile.dart` - Stub user profile model.

- `linux/` - Linux desktop runner project.
- `linux/.gitignore` - Linux ignore rules.
- `linux/CMakeLists.txt` - Linux CMake root config.
- `linux/flutter/` - Linux Flutter generated bridge files.
- `linux/flutter/CMakeLists.txt` - Linux Flutter CMake include config.
- `linux/flutter/generated_plugin_registrant.cc` - Generated Linux plugin registrant impl.
- `linux/flutter/generated_plugin_registrant.h` - Generated Linux plugin registrant header.
- `linux/flutter/generated_plugins.cmake` - Generated plugin cmake includes.
- `linux/runner/` - Linux runner code.
- `linux/runner/CMakeLists.txt` - Linux runner CMake config.
- `linux/runner/main.cc` - Linux app entrypoint.
- `linux/runner/my_application.cc` - Linux application wrapper implementation.
- `linux/runner/my_application.h` - Linux application wrapper header.

- `macos/` - macOS runner project.
- `macos/.gitignore` - macOS ignore rules.
- `macos/Flutter/` - Flutter macOS generated/config files.
- `macos/Flutter/Flutter-Debug.xcconfig` - Debug flutter xcconfig.
- `macos/Flutter/Flutter-Release.xcconfig` - Release flutter xcconfig.
- `macos/Flutter/GeneratedPluginRegistrant.swift` - Generated plugin registrant.
- `macos/Runner/` - macOS app target code/resources.
- `macos/Runner/AppDelegate.swift` - macOS app delegate.
- `macos/Runner/DebugProfile.entitlements` - macOS debug/profile entitlements.
- `macos/Runner/Info.plist` - macOS bundle config.
- `macos/Runner/MainFlutterWindow.swift` - Main Flutter window setup.
- `macos/Runner/Release.entitlements` - macOS release entitlements.
- `macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json` - macOS icon manifest.
- `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_16.png` - macOS icon 16.
- `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_32.png` - macOS icon 32.
- `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_64.png` - macOS icon 64.
- `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_128.png` - macOS icon 128.
- `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_256.png` - macOS icon 256.
- `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_512.png` - macOS icon 512.
- `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png` - macOS icon 1024.
- `macos/Runner/Base.lproj/MainMenu.xib` - macOS base menu UI.
- `macos/Runner/Configs/AppInfo.xcconfig` - App info config.
- `macos/Runner/Configs/Debug.xcconfig` - Debug config.
- `macos/Runner/Configs/Release.xcconfig` - Release config.
- `macos/Runner/Configs/Warnings.xcconfig` - Warning-level config.
- `macos/Runner.xcodeproj/project.pbxproj` - Xcode project definition.
- `macos/Runner.xcodeproj/project.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist` - Workspace checks.
- `macos/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme` - macOS scheme.
- `macos/Runner.xcworkspace/contents.xcworkspacedata` - Workspace data.
- `macos/Runner.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist` - Workspace checks.
- `macos/RunnerTests/RunnerTests.swift` - macOS placeholder tests.

- `test/` - Test folder.
- `test/widget_test.dart` - Placeholder unit test (`1+1==2`).

- `web/` - Web runner shell.
- `web/favicon.png` - Browser tab icon.
- `web/index.html` - Web app host page.
- `web/manifest.json` - PWA/web manifest.
- `web/icons/` - Web app icon assets.
- `web/icons/Icon-192.png` - Web icon 192.
- `web/icons/Icon-512.png` - Web icon 512.
- `web/icons/Icon-maskable-192.png` - Web maskable icon 192.
- `web/icons/Icon-maskable-512.png` - Web maskable icon 512.

- `windows/` - Windows desktop runner project.
- `windows/.gitignore` - Windows ignore rules.
- `windows/CMakeLists.txt` - Windows CMake root.
- `windows/flutter/` - Flutter-generated Windows runner bridge.
- `windows/flutter/CMakeLists.txt` - Flutter Windows CMake include.
- `windows/flutter/generated_plugin_registrant.cc` - Generated plugin registrant impl.
- `windows/flutter/generated_plugin_registrant.h` - Generated plugin registrant header.
- `windows/flutter/generated_plugins.cmake` - Generated plugin cmake list.
- `windows/runner/` - Native Windows runner source.
- `windows/runner/CMakeLists.txt` - Runner CMake config.
- `windows/runner/Runner.rc` - Windows resources script.
- `windows/runner/flutter_window.cpp` - Flutter window implementation.
- `windows/runner/flutter_window.h` - Flutter window header.
- `windows/runner/main.cpp` - Windows app entrypoint.
- `windows/runner/resource.h` - Windows resource IDs.
- `windows/runner/runner.exe.manifest` - Runner executable manifest.
- `windows/runner/utils.cpp` - Utility functions implementation.
- `windows/runner/utils.h` - Utility functions header.
- `windows/runner/win32_window.cpp` - Win32 window implementation.
- `windows/runner/win32_window.h` - Win32 window header.
- `windows/runner/resources/` - Runner resource files.
- `windows/runner/resources/app_icon.ico` - Windows app icon.

## 3. TECH STACK
### Framework/runtime
- `flutter` (SDK) - UI framework/runtime.
- Dart SDK constraint: `^3.10.8`.

### Direct dependencies (`pubspec.yaml`)
- `flutter_riverpod: ^2.6.1` - App-wide state management (providers + `StateNotifier`).
- `cupertino_icons: ^1.0.8` - iOS-style icon pack dependency from Flutter template.
- `hive: ^2.2.3` - Local key-value persistence engine.
- `hive_flutter: ^1.1.0` - Flutter integration for Hive initialization.
- `flutter_animate: ^4.5.2` - Declarative animation chaining in UI.
- `lottie: ^3.3.2` - Lottie asset preloading/animation support (currently optional preload in splash).
- `flutter_local_notifications: ^17.2.3` - Local notification scheduling/reminders.
- `timezone: ^0.9.4` - Time-zone aware scheduling for notifications.

### Dev dependencies (`pubspec.yaml`)
- `flutter_test` (SDK) - Testing framework.
- `flutter_lints: ^6.0.0` - Static linting baseline.

## 4. DATA MODELS
This section lists model fields and serialization keys exactly as used in code/Hive payloads.

### `PetState`
Fields:
- `name: String`
- `breed: DogBreed`
- `hunger: double`
- `energy: double`
- `happiness: double`
- `hygiene: double`
- `isSleeping: bool`
- `lastUpdatedEpochMs: int`
- `xp: int`
- `level: int`
- `tricks: Map<String, TrickProgress>`
- `activeAccessories: Map<String, bool>`

Derived/non-persisted getters:
- `levelProgress` (derived from `xp`)
- `mood` (derived from stats + `isSleeping`)

`PetState.fromMap` expected keys:
- `name`
- `breed` (string key, mapped with `DogBreedX.fromKey`)
- `hunger`
- `energy`
- `happiness`
- `hygiene`
- `isSleeping`
- `lastUpdatedEpochMs`
- `xp`
- `level`
- `tricks` (map of trick id -> `TrickProgress` map)
- `activeAccessories` (map of accessory id -> bool)

`PetState.toMap` writes keys:
- `name`
- `breed`
- `hunger`
- `energy`
- `happiness`
- `hygiene`
- `isSleeping`
- `lastUpdatedEpochMs`
- `xp`
- `level`
- `tricks`
- `activeAccessories`

### `Pet`
Fields:
- `id: String`
- `state: PetState`

`Pet.fromMap` expected keys:
- `id`
- `state`

`Pet.toMap` writes keys:
- `id`
- `state`

### `TrickProgress`
Fields:
- `learned: bool`
- `practiceCount: int`

`TrickProgress.fromMap` expected keys:
- `learned`
- `practiceCount`

`TrickProgress.toMap` writes keys:
- `learned`
- `practiceCount`

### `DogBreed` enum
Values:
- `DogBreed.bulldog`
- `DogBreed.airedaleTerrier`
- `DogBreed.weimaraner`

Persisted key mapping (`DogBreedX.key`):
- `bulldog` -> `DogBreed.bulldog`
- `airedaleTerrier` -> `DogBreed.airedaleTerrier`
- `weimaraner` -> `DogBreed.weimaraner`

### `DogAnimationState` enum
Values:
- `idle`
- `happy`
- `eating`
- `jumping`
- `trick`
- `sleeping`
- `petting`
- `bathing`
- `sad`

### `NotificationState`
Fields:
- `hungerLow: bool`
- `happinessLow: bool`
- `energyLow: bool`
- `hygieneLow: bool`
- `dailyMorning: bool`
- `dailyEvening: bool`
- `inactive24h: bool`

`NotificationState.fromMap` expected keys:
- `hungerLow`
- `happinessLow`
- `energyLow`
- `hygieneLow`
- `dailyMorning`
- `dailyEvening`
- `inactive24h`

`NotificationState.toMap` writes keys:
- `hungerLow`
- `happinessLow`
- `energyLow`
- `hygieneLow`
- `dailyMorning`
- `dailyEvening`
- `inactive24h`

### `Accessory`
Fields:
- `id: String`
- `name: String`
- `emoji: String`
- `unlockLevel: int`

Persistence:
- Not serialized directly via model methods.
- `id` keys are used in `PetState.activeAccessories` map.

Catalog IDs:
- `party_hat`, `bow`, `sunglasses`, `scarf`, `crown`, `bowtie`

### `Trick`
Fields:
- `id: String`
- `name: String`
- `requiredLevel: int`
- `requiredPractices: int`
- `energyCost: int`

Persistence:
- Not serialized directly via model methods.
- `id` keys are used in `PetState.tricks` map.

Catalog IDs:
- `sit`, `give_paw`, `roll_over`, `speak`, `high_five`

### `UserProfile`
Fields:
- `id: String`
- `displayName: String`

Persistence:
- No Hive map serialization implemented.
- Stub only (`id: local-user`, `displayName: Player`).

### `DogVisualEffectEvent`
Fields:
- `id: int`
- `emoji: String`
- `count: int`

Persistence:
- Ephemeral provider-only UI event model.

### `SyncStatus` enum
Values:
- `idle`
- `syncing`
- `error`

### `TrickActionResult` enum
Values:
- `success`
- `sleeping`
- `locked`
- `lowEnergy`
- `alreadyLearned`
- `invalid`

## 5. STATE MANAGEMENT (RIVERPOD)
All providers are in `lib/core/providers.dart`.

- `petBoxProvider`: `Provider<Box<Map>>` - Hive legacy/meta box injection (`pet_box`), overridden in `main.dart`.
- `petsBoxProvider`: `Provider<Box<List>>` - Hive multi-pet box injection (`pets_box`), overridden in `main.dart`.
- `petLocalDataSourceProvider`: `Provider<PetLocalDataSource>` - Legacy/meta local data source.
- `petRepositoryProvider`: `Provider<PetRepository>` - Repository for multi-pet persistence.
- `petRemoteSyncServiceProvider`: `Provider<PetRemoteSyncService>` - Stub remote sync service.
- `petSyncStatusProvider`: `StateProvider<SyncStatus>` - Sync status state holder.
- `activePetIdProvider`: `StateProvider<String?>` - Current active pet id.
- `dogAnimationTriggerProvider`: `StateProvider<int>` - Animation/effect trigger counter.
- `dogAnimationStateProvider`: `StateProvider<DogAnimationState>` - Current dog animation state.
- `dogVisualEffectProvider`: `StateProvider<DogVisualEffectEvent?>` - Temporary floating emoji effect event state.
- `petStateProvider`: `StateNotifierProvider<PetStateNotifier, PetState>` - Core game state and gameplay transitions.
- `userProfileProvider`: `Provider<UserProfile>` - Stub user profile.
- `notificationSettingsProvider`: `StateNotifierProvider<NotificationSettingsNotifier, NotificationState>` - Notification settings state.
- `accessoryStatusTextProvider`: `StateProvider<String?>` - Temporary status text override in UI.

## 6. IMPLEMENTED FEATURES
- Splash screen with simple animation and delayed transition to home screen.
- Hive initialization and automatic migration from legacy `pet_box/pet_state` to `pets_box/pets_list`.
- Multi-pet persistence and active pet switching.
- Pet adoption flow (breed selection + naming) with max 3 pets.
- Pet deletion with restrictions (cannot delete active pet; must keep at least one pet).
- Rename active pet.
- Core stat system (`hunger`, `happiness`, `energy`, `hygiene`) with offline decay and minute ticker.
- Sleep/wake behavior with alternate decay/gain logic.
- XP + level system (level formula, XP gains from actions, level-up dialog).
- Mood derivation from state and mood-based visuals.
- Action buttons: feed, play, sleep/wake, bath, pet.
- Trick system:
- Trick catalog with unlock levels/required practices/energy costs.
- Practice and perform logic with result states and snackbars.
- Progress persisted in `tricks` map.
- Dress-up system:
- Accessory catalog with unlock levels.
- Toggle active accessories and persist in `activeAccessories` map.
- Catch minigame screen:
- 15s session, falling good/bad items, score return.
- Score applied to XP/happiness/energy with status text feedback.
- Custom painted animated dog (`DrawnDogWidget` + `_DogPainter`) with breed-specific drawing and animation states.
- Floating visual effects driven by `dogVisualEffectProvider` in viewport.
- Notification settings screen with persisted toggles.
- Local notification scheduling for low stats + daily reminders + inactivity reminder.
- First-open-of-day detection and daily XP reward (`+25`) via `last_open_date`.
- Day/night overlay in viewport based on local hour.

## 7. KNOWN BUGS / ISSUES
- Dog viewport rendering/visual effects wiring bug:
- `DogHomeScreen` creates `GlobalKey<ParticleOverlayState>` and action handlers call `particleKey.currentState?.showFood/showStars/showDroplets/showHearts`.
- `_DogViewport` renders `DrawnDogWidget` directly and never mounts `ParticleOverlay` with that key.
- Result: `particleKey.currentState` is always `null`; those particle methods never render.
- Level badge bug in viewport:
- `_LevelBadge` is hardcoded to text `Level 1` instead of reflecting `pet.level`.
- UX inconsistency: header/XP bar show real level while viewport badge is static.
- Legacy/dead UI path still present:
- `_BreathingDog` widget remains in `home_screen.dart` but is not used by current viewport rendering.
- Maintenance confusion risk.
- Remote sync is non-functional for real backend use:
- `PetRemoteSyncService` stores only an in-memory `_serverSnapshot` and is not connected to any network backend.
- Notification platform scope limitations:
- `NotificationService.init` only configures Android initialization settings path; cross-platform behavior is incomplete.
- Character encoding artifacts seen in some source comments/strings (mojibake in file text), which can reduce readability and lead to accidental text regressions.

## 8. WHAT IS NOT YET IMPLEMENTED
- Real backend/cloud sync (Firebase or other) and conflict resolution persistence across devices.
- Real user account/profile/authentication flow (currently stub profile only).
- Dedicated router/deep linking/navigation graph (currently ad-hoc Navigator + routes/sheets).
- Robust automated test coverage for gameplay/state/persistence/notifications/UI.
- Explicit assets pipeline for Lottie level-up animation file (`assets/lottie/level_up.json` is optional and currently not declared in `pubspec.yaml`).
- Any server API, telemetry, analytics, or crash reporting.
- Internationalization/localization framework (mixed EN/DE strings currently hardcoded).

## 9. HIVE BOXES
### `pet_box` (legacy/meta box)
Configured by:
- `PetLocalDataSource.boxName = 'pet_box'`

Key/value usage:
- Key `pet_state`:
- Value: `Map<String, dynamic>` serialized `PetState` (legacy single-pet storage; now migration source).
- `toMap` field names stored inside map:
- `name`, `breed`, `hunger`, `energy`, `happiness`, `hygiene`, `isSleeping`, `lastUpdatedEpochMs`, `xp`, `level`, `tricks`, `activeAccessories`
- Nested trick progress map keys: `learned`, `practiceCount`
- Key `last_open_date`:
- Value: `{'date': 'YYYY-MM-DD'}` (UTC date string).
- Key `notification_settings`:
- Value: `NotificationState.toMap()` with keys:
- `hungerLow`, `happinessLow`, `energyLow`, `hygieneLow`, `dailyMorning`, `dailyEvening`, `inactive24h`

### `pets_box` (current primary pet storage)
Configured by:
- `PetRepository.boxName = 'pets_box'`

Key/value usage:
- Key `pets_list`:
- Value: `List<Map<String, dynamic>>` where each item is `Pet.toMap()`:
- Pet item keys: `id`, `state`
- `state` is `PetState.toMap()` with keys:
- `name`, `breed`, `hunger`, `energy`, `happiness`, `hygiene`, `isSleeping`, `lastUpdatedEpochMs`, `xp`, `level`, `tricks`, `activeAccessories`
- `tricks` map values use keys: `learned`, `practiceCount`
- `activeAccessories` map keys are accessory ids (e.g., `party_hat`, `bow`, etc.) with bool values.

## 10. NAVIGATION
- Router approach: Flutter Navigator 1.0 with imperative routing (`MaterialPageRoute`, dialogs, bottom sheets).
- No `go_router`, `auto_route`, or named route table is configured.

Flow:
- App entry: `main.dart` -> `DogTamagotchiApp`.
- `DogTamagotchiApp` home: `SplashScreen`.
- `SplashScreen` after ~700ms -> `Navigator.pushReplacement` to `DogHomeScreen`.
- From `DogHomeScreen`:
- Notification settings icon -> `NotificationSettingsScreen` via `MaterialPageRoute`.
- `CATCH!` action -> `CatchMinigameScreen` via `MaterialPageRoute`, returns `int score` via `Navigator.pop(score)`.
- Adopt flow -> `showModalBottomSheet` (multi-step within sheet).
- Dress-up -> `showModalBottomSheet` with draggable sheet.
- Tricks -> `showModalBottomSheet` with draggable sheet.
- Rename/Delete/LevelUp feedback -> dialogs/snackbars.

## 11. IMPORTANT CONVENTIONS
- Feature-first folder structure under `lib/features/<feature>/{data,models,state,screens,widgets}`.
- Riverpod state wiring centralized in `lib/core/providers.dart`.
- Main gameplay behavior lives in `PetStateNotifier`; UI should call notifier methods instead of mutating models directly.
- Data models are immutable-style with `copyWith` + `fromMap`/`toMap` manual serialization.
- Hive uses plain boxes/maps/lists (no Hive type adapters).
- Persisted field keys are string literals and must remain stable for compatibility.
- Pet mood is derived, not persisted; never store `mood` in Hive.
- IDs:
- Pet IDs generated as `pet_<microsecondsSinceEpoch>`.
- Accessory and trick IDs are catalog constants and are used as map keys.
- Active pet selection is stored in provider state (`activePetIdProvider`) during runtime, not persisted separately.
- Notifications are rescheduled by canceling all and re-creating based on current pet + settings.
- Current codebase mixes English and German UI strings and has some mojibake artifacts; treat string edits carefully.
- There is minimal automated testing; manual verification is required after gameplay/state changes.

## Additional onboarding notes
- `flutter analyze` currently passes with no analyzer issues.
- Existing test coverage is effectively absent (`test/widget_test.dart` is only a placeholder).
- Highest-risk areas for regression:
- `PetStateNotifier` gameplay transitions/side effects.
- Hive map key compatibility.
- Notification scheduling behavior and timing assumptions.
- Home viewport visual composition (current rendering bug noted above).
