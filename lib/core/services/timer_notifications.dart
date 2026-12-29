import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../features/timer/domain/timer_session.dart';
import '../l10n/app_strings.dart';

/// Name of the port used to tell the running app that a button was pressed.
const String timerPortName = 'mygymapp_timer';

/// Ongoing notifications drawn by the system chronometer (nothing has to run
/// in the background) plus an exact alarm for the end of the countdown.
abstract final class TimerNotifications {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static const int _countdownId = 1;
  static const int _doneId = 2;
  static const int _watchId = 3;

  static Future<void> init() async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_timer'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveBackgroundNotificationResponse: onTimerNotificationAction,
    );
  }

  static Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true);
  }

  static String _clock(int ms) {
    final s = (ms / 1000).ceil();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(s ~/ 60)}:${two(s % 60)}';
  }

  static AndroidNotificationDetails _ongoing(
    String Function(String) tr, {
    required List<(String, String)> actions,
    int? when,
    bool countDown = false,
    int? timeoutAfter,
  }) {
    return AndroidNotificationDetails(
      'timer_running',
      tr('Timer'),
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      onlyAlertOnce: true,
      playSound: false,
      enableVibration: false,
      showWhen: when != null,
      when: when,
      usesChronometer: when != null,
      chronometerCountDown: countDown,
      timeoutAfter: timeoutAfter,
      category: AndroidNotificationCategory.stopwatch,
      visibility: NotificationVisibility.public,
      actions: [
        for (final (id, label) in actions)
          AndroidNotificationAction(id, tr(label), cancelNotification: false),
      ],
    );
  }

  static Future<void> syncCountdown(TimerSession s) async {
    String tr(String key) => AppStrings.of(s.language, key);
    final now = DateTime.now();

    switch (s.countdown) {
      case SessionStatus.idle:
        await _plugin.cancel(id: _countdownId);
        await _plugin.cancel(id: _doneId);
      case SessionStatus.paused:
        await _plugin.cancel(id: _doneId);
        await _plugin.show(
          id: _countdownId,
          title: tr('Timer'),
          body: '${tr('Paused')} · ${_clock(s.remainingMs)}',
          notificationDetails: NotificationDetails(
            android: _ongoing(tr, actions: [
              (TimerActions.countdownResume, 'Resume'),
              (TimerActions.countdownStop, 'Stop'),
            ]),
          ),
        );
      case SessionStatus.running:
        final left = s.remainingAt(now);
        if (left <= 0) {
          await _plugin.cancel(id: _countdownId);
          return;
        }
        await _plugin.show(
          id: _countdownId,
          title: tr('Timer'),
          body: tr('Running'),
          notificationDetails: NotificationDetails(
            android: _ongoing(
              tr,
              when: s.endsAtMs,
              countDown: true,
              timeoutAfter: left,
              actions: [
                (TimerActions.countdownPause, 'Pause'),
                (TimerActions.countdownStop, 'Stop'),
              ],
            ),
          ),
        );
        await _scheduleEnd(s);
    }
  }

  static Future<void> _scheduleEnd(TimerSession s) async {
    String tr(String key) => AppStrings.of(s.language, key);
    // Android fixes a channel's vibration at creation: one channel per pattern.
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'timer_done_${s.vibration.join('_')}',
        tr("Time's up"),
        importance: Importance.max,
        priority: Priority.high,
        enableVibration: true,
        vibrationPattern: Int64List.fromList(s.vibration),
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        visibility: NotificationVisibility.public,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    final at = tz.TZDateTime.from(
      DateTime.fromMillisecondsSinceEpoch(s.endsAtMs),
      tz.local,
    );

    Future<void> schedule(AndroidScheduleMode mode) => _plugin.zonedSchedule(
          id: _doneId,
          title: tr("Time's up"),
          body: tr('Timer'),
          scheduledDate: at,
          notificationDetails: details,
          androidScheduleMode: mode,
        );

    try {
      await schedule(AndroidScheduleMode.alarmClock);
    } catch (_) {
      // Exact alarms refused: better late than never.
      await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  static Future<void> syncStopwatch(TimerSession s) async {
    String tr(String key) => AppStrings.of(s.language, key);
    if (s.watch == SessionStatus.idle) {
      await _plugin.cancel(id: _watchId);
      return;
    }
    final running = s.watch == SessionStatus.running;
    final laps = s.laps.isEmpty ? '' : ' · ${tr('Lap')} ${s.laps.length}';

    await _plugin.show(
      id: _watchId,
      title: tr('Stopwatch'),
      body: running
          ? '${tr('Running')}$laps'
          : '${tr('Paused')} · ${_clock(s.elapsedMs)}$laps',
      notificationDetails: NotificationDetails(
        android: _ongoing(
          tr,
          when: running ? s.startedAtMs : null,
          actions: running
              ? [
                  (TimerActions.watchLap, 'Lap'),
                  (TimerActions.watchPause, 'Pause'),
                  (TimerActions.watchStop, 'Stop'),
                ]
              : [
                  (TimerActions.watchResume, 'Resume'),
                  (TimerActions.watchStop, 'Stop'),
                ],
        ),
      ),
    );
  }
}

/// Runs in its own isolate, also when the app has been closed.
@pragma('vm:entry-point')
Future<void> onTimerNotificationAction(NotificationResponse response) async {
  final action = response.actionId;
  if (action == null) return;
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  final store = TimerSessionStore();
  final session = (await store.read()).apply(action, DateTime.now());
  await store.write(session);
  await TimerNotifications.init();
  if (action.startsWith('countdown')) {
    await TimerNotifications.syncCountdown(session);
  } else {
    await TimerNotifications.syncStopwatch(session);
  }
  IsolateNameServer.lookupPortByName(timerPortName)?.send(action);
}
