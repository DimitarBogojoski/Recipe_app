import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../screens/meals_detail_screen.dart';
import 'api_service.dart';

/// Мора да биде top-level функција.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {}

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  static final navigatorKey = GlobalKey<NavigatorState>();

  // Време на дневниот потсетник
  static const _hour = 10;
  static const _minute = 0;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_recipe',
      'Рецепт на денот',
      channelDescription: 'Дневен потсетник за рандом рецепт',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final _local = FlutterLocalNotificationsPlugin();

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    if (!_supported) return; // Chrome/Windows немаат поддршка

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Skopje'));

await _local.initialize(
  settings: const InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(),
  ),
  onDidReceiveNotificationResponse: (_) {
    openRandomRecipe();
  },
);

    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _initFcm();
    await _scheduleDaily();
  }

  Future<void> _initFcm() async {
    final fcm = FirebaseMessaging.instance;
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await fcm.requestPermission();
    await fcm.subscribeToTopic('daily_recipe');

    // Порака додека апликацијата е отворена
    FirebaseMessaging.onMessage.listen((m) {
      final n = m.notification;
      if (n != null) {
        _local.show(
  id: 1,
  title: n.title,
  body: n.body,
  notificationDetails: _details,
  payload: 'random',
);
        }
    });

    // Клик на push нотификација
    FirebaseMessaging.onMessageOpenedApp.listen((_) => openRandomRecipe());
  }

  Future<void> _scheduleDaily() async {
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      _hour,
      _minute,
    );
    if (when.isBefore(now)) when = when.add(const Duration(days: 1));

await _local.zonedSchedule(
  id: 0,
  title: 'Рецепт на денот 🍽️',
  body: 'Отвори ја апликацијата и види го денешниот рандом рецепт!',
  scheduledDate: when,
  notificationDetails: _details,
  androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  matchDateTimeComponents: DateTimeComponents.time,
  payload: 'random',
);
  }

  Future<void> openRandomRecipe() async {
    final meal = await ApiService().getRandomMeal();
    final nav = navigatorKey.currentState;
    if (meal == null || nav == null) return;
    nav.push(
      MaterialPageRoute(
        builder: (_) => MealDetailScreen(mealId: meal.id, preloaded: meal),
      ),
    );
  }
}
