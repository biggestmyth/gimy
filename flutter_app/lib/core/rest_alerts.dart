import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../l10n/app_localizations_en.dart';
import '../l10n/app_localizations_fa.dart';

abstract class RestAlertService {
  const RestAlertService();

  Future<bool> requestPermission();
  Future<void> schedule({
    required DateTime at,
    required String restId,
    required String languageCode,
    required String workoutName,
    required String? nextExerciseName,
  });
  Future<void> cancel();
}

class NoopRestAlertService extends RestAlertService {
  const NoopRestAlertService();

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> schedule({
    required DateTime at,
    required String restId,
    required String languageCode,
    required String workoutName,
    required String? nextExerciseName,
  }) async {}

  @override
  Future<void> cancel() async {}
}

class LocalRestAlertService extends RestAlertService {
  LocalRestAlertService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const notificationId = 7308;
  static const channelId = 'gimy_rest';
  static const payloadPrefix = 'active_session:';

  final FlutterLocalNotificationsPlugin _plugin;
  void Function(String? restId)? _onOpenActiveSession;
  String? _pendingLaunchRestId;

  Future<void> initialize({
    required void Function(String? restId) onOpenActiveSession,
  }) async {
    _onOpenActiveSession = onOpenActiveSession;
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        _onOpenActiveSession?.call(_restIdFromPayload(response.payload));
      },
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      _pendingLaunchRestId = _restIdFromPayload(
        launch?.notificationResponse?.payload,
      );
    }
  }

  void handlePendingLaunch() {
    final restId = _pendingLaunchRestId;
    if (restId == null) return;
    _pendingLaunchRestId = null;
    _onOpenActiveSession?.call(restId);
  }

  @override
  Future<bool> requestPermission() async =>
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission() ??
      false;

  @override
  Future<void> schedule({
    required DateTime at,
    required String restId,
    required String languageCode,
    required String workoutName,
    required String? nextExerciseName,
  }) async {
    await cancel();
    final l10n = _localizations(languageCode);
    await _plugin.zonedSchedule(
      id: notificationId,
      title: l10n.restOverNotificationTitle,
      body:
          '$workoutName · ${nextExerciseName == null ? l10n.finishStrongNotificationBody : l10n.readyForExerciseNotificationBody(nextExerciseName)}',
      scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          'Rest Timer',
          channelDescription: 'Rest timer completion alerts',
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 120, 100, 120, 100, 120]),
          category: AndroidNotificationCategory.alarm,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: '$payloadPrefix$restId',
    );
  }

  @override
  Future<void> cancel() => _plugin.cancel(id: notificationId);

  AppLocalizations _localizations(String languageCode) =>
      languageCode == 'fa' ? AppLocalizationsFa() : AppLocalizationsEn();

  String? _restIdFromPayload(String? payload) {
    if (payload == null || !payload.startsWith(payloadPrefix)) return null;
    final restId = payload.substring(payloadPrefix.length);
    return restId.isEmpty ? null : restId;
  }
}
