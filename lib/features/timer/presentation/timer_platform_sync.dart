import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/services/timer_notifications.dart';
import '../../../core/services/vibration_service.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import '../domain/timer_session.dart';
import 'providers/timer_providers.dart';

/// Connects the timers to the platform: notifications, wake lock and end
/// vibration. Lives above the app, so it works on every screen.
class TimerPlatformSync extends ConsumerStatefulWidget {
  const TimerPlatformSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<TimerPlatformSync> createState() => _TimerPlatformSyncState();
}

class _TimerPlatformSyncState extends ConsumerState<TimerPlatformSync> {
  final _store = TimerSessionStore();
  late final AppLifecycleListener _lifecycle;
  Future<void> _queue = Future<void>.value();
  int _endsAtMs = 0;
  bool _asked = false;

  @override
  void initState() {
    super.initState();
    TimerNotifications.onChanged(_restore);
    _lifecycle = AppLifecycleListener(onResume: _restore);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restore());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Platform calls run one after the other and never crash the app.
  void _enqueue(Future<void> Function() job) {
    _queue = _queue.then((_) => job()).catchError((Object error) {
      if (kDebugMode) debugPrint('Timer platform error: $error');
    });
  }

  Future<void> _restore() async {
    final session = await _store.read();
    if (!mounted) return;
    final now = DateTime.now();
    if (session.countdown != SessionStatus.idle) {
      _endsAtMs = session.endsAtMs;
      ref.read(countdownProvider.notifier).restore(
            running: session.countdown == SessionStatus.running,
            durationSeconds: session.durationSeconds,
            remainingMs: session.remainingAt(now),
          );
    } else if (ref.read(countdownProvider).status != TimerStatus.idle &&
        ref.read(countdownProvider).status != TimerStatus.finished) {
      ref.read(countdownProvider.notifier).quit();
    }
    if (session.watch != SessionStatus.idle) {
      ref.read(stopwatchProvider.notifier).restore(
            running: session.watch == SessionStatus.running,
            elapsedMs: session.elapsedAt(now),
            laps: session.laps,
          );
    } else if (ref.read(stopwatchProvider).status != TimerStatus.idle) {
      ref.read(stopwatchProvider.notifier).reset();
    }
    // Redraws after returning (e.g. from the permission dialog).
    _enqueue(() => TimerNotifications.sync('all'));
  }

  TimerSession _snapshot() {
    final c = ref.read(countdownProvider);
    final w = ref.read(stopwatchProvider);
    final profile = ref.read(userProfileProvider);
    final now = DateTime.now().millisecondsSinceEpoch;

    SessionStatus map(TimerStatus s) => switch (s) {
          TimerStatus.running => SessionStatus.running,
          TimerStatus.paused => SessionStatus.paused,
          _ => SessionStatus.idle,
        };

    final language = profile.language == AppLanguage.system
        ? PlatformDispatcher.instance.locale.languageCode
        : profile.language.name;
    String tr(String key) => AppStrings.of(language, key);

    return TimerSession(
      countdown: map(c.status),
      durationSeconds: c.durationSeconds,
      remainingMs: c.remainingMs,
      endsAtMs: now + c.remainingMs,
      watch: map(w.status),
      elapsedMs: w.elapsedMs,
      startedAtMs: now - w.elapsedMs,
      laps: w.laps,
      vibration: profile.vibrationEnabled
          ? vibrationTimings(
              profile.vibrationPattern,
              profile.vibrationDurationMs,
            )
          : const [],
      labels: {
        'timer': tr('Timer'),
        'stopwatch': tr('Stopwatch'),
        'paused': tr('Paused'),
        'pause': tr('Pause'),
        'resume': tr('Resume'),
        'cancel': tr('Cancel'),
        'stop': tr('Stop'),
        'reset': tr('Reset'),
        'lap': tr('Lap'),
        'noLaps': tr('No laps completed'),
        'laps': tr('Laps completed: {n}'),
        'done': tr("Time's up"),
      },
    );
  }

  void _push({bool countdown = false, bool stopwatch = false}) {
    final session = _snapshot();
    if (session.countdown == SessionStatus.running) {
      _endsAtMs = session.endsAtMs;
    }
    _enqueue(() async {
      await _store.write(session);
      if (!_asked &&
          (session.countdown == SessionStatus.running ||
              session.watch == SessionStatus.running)) {
        _asked = true;
        await TimerNotifications.requestPermission();
      }
      if (countdown) await TimerNotifications.sync('countdown');
      if (stopwatch) await TimerNotifications.sync('stopwatch');
    });
  }

  void _keepAwake() {
    final running =
        ref.read(countdownProvider).status == TimerStatus.running ||
            ref.read(stopwatchProvider).status == TimerStatus.running ||
            ref.read(repTimerProvider).status == TimerStatus.running;
    _enqueue(() => WakelockPlus.toggle(enable: running));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(countdownProvider.select((s) => s.status), (_, status) {
      _keepAwake();
      _push(countdown: true);
      // A countdown that ended while we were away was already signalled by
      // the system notification.
      final late = DateTime.now().millisecondsSinceEpoch - _endsAtMs;
      if (status == TimerStatus.finished && late < 2000) {
        final profile = ref.read(userProfileProvider);
        // After the notification is removed, so it cannot cut this short.
        _enqueue(() => vibrateForProfile(profile));
      }
    });
    ref.listen(stopwatchProvider.select((s) => s.status), (_, __) {
      _keepAwake();
      _push(stopwatch: true);
    });
    ref.listen(stopwatchProvider.select((s) => s.laps.length), (_, __) {
      _push(stopwatch: true);
    });
    ref.listen(repTimerProvider.select((s) => s.status), (_, __) {
      _keepAwake();
    });
    ref.listen(
      userProfileProvider.select(
        (p) => (
          p.language,
          p.vibrationEnabled,
          p.vibrationPattern,
          p.vibrationDurationMs,
        ),
      ),
      (_, __) => _push(countdown: true, stopwatch: true),
    );

    return widget.child;
  }
}
