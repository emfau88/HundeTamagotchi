import 'package:dogtamagotchi/features/notifications/state/notification_state.dart';
import 'package:dogtamagotchi/features/pet/state/pet_state.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const AndroidNotificationChannel defaultChannel = AndroidNotificationChannel(
    'dog_care_channel',
    'Dog Care Reminders',
    description: 'Reminders to care for your dog.',
    importance: Importance.high,
  );

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _tzReady = false;

  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    await android?.createNotificationChannel(defaultChannel);

    if (!_tzReady) {
      tz.initializeTimeZones();
      _tzReady = true;
    }
  }

  FlutterLocalNotificationsPlugin get plugin => _plugin;

  Future<void> cancelAllPending() => _plugin.cancelAll();

  Future<void> rescheduleForPet(PetState pet, NotificationState settings) async {
    await cancelAllPending();
    final now = DateTime.now();

    if (settings.hungerLow && pet.hunger < 20) {
      await _schedule(
        id: 1001,
        when: now.add(const Duration(minutes: 30)),
        title: 'Your dog is hungry',
        body: '${pet.name} is staring at an empty bowl... 🥺',
      );
    }

    if (settings.happinessLow && pet.happiness < 20) {
      await _schedule(
        id: 1002,
        when: now.add(const Duration(hours: 2)),
        title: 'Your dog misses you',
        body: '${pet.name} misses you. Come back? 💔',
      );
    }

    if (settings.energyLow && pet.energy < 20) {
      await _schedule(
        id: 1003,
        when: now.add(const Duration(minutes: 45)),
        title: 'Your dog is exhausted',
        body: '${pet.name} can barely keep their eyes open 💤',
      );
    }

    if (settings.hygieneLow && pet.hygiene < 20) {
      await _schedule(
        id: 1004,
        when: now.add(const Duration(hours: 1)),
        title: 'Bath time',
        body: '${pet.name} could really use a bath right now... 🚿',
      );
    }

    if (settings.dailyMorning) {
      await _schedule(
      id: 2001,
      when: _nextFixedHour(9),
      title: 'Good morning!',
      body: 'Good morning! ${pet.name} is already waiting! 🐾',
    );
    }

    if (settings.dailyEvening) {
      await _schedule(
      id: 2002,
      when: _nextFixedHour(19),
      title: 'Evening check-in',
      body: '${pet.name} had a long day. Ready to play? ⚡',
    );
    }

    if (settings.inactive24h) {
      await _schedule(
      id: 3001,
      when: now.add(const Duration(hours: 24)),
      title: 'Come back soon',
      body: '${pet.name} misses you a lot. It has been a whole day! 🐶',
    );
    }
  }

  DateTime _nextFixedHour(int hour) {
    final now = DateTime.now();
    var dt = DateTime(now.year, now.month, now.day, hour);
    if (!dt.isAfter(now)) dt = dt.add(const Duration(days: 1));
    return dt;
  }

  Future<void> _schedule({
    required int id,
    required DateTime when,
    required String title,
    required String body,
  }) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        defaultChannel.id,
        defaultChannel.name,
        channelDescription: defaultChannel.description,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(when, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
