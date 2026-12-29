import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

enum SessionStatus { idle, running, paused }

/// Action ids used by the notification buttons.
abstract final class TimerActions {
  static const countdownPause = 'countdown_pause';
  static const countdownResume = 'countdown_resume';
  static const countdownStop = 'countdown_stop';
  static const watchLap = 'watch_lap';
  static const watchPause = 'watch_pause';
  static const watchResume = 'watch_resume';
  static const watchStop = 'watch_stop';
}

/// Wall-clock snapshot of the running timers. It is the only thing needed to
/// draw the notifications and to restore the app, even from another isolate.
class TimerSession {
  const TimerSession({
    this.countdown = SessionStatus.idle,
    this.durationSeconds = 90,
    this.remainingMs = 0,
    this.endsAtMs = 0,
    this.watch = SessionStatus.idle,
    this.elapsedMs = 0,
    this.startedAtMs = 0,
    this.laps = const [],
    this.language = 'en',
    this.vibration = const [0, 500],
  });

  final SessionStatus countdown;
  final int durationSeconds;
  final int remainingMs;
  final int endsAtMs;
  final SessionStatus watch;
  final int elapsedMs;
  final int startedAtMs;
  final List<int> laps;
  final String language;
  final List<int> vibration;

  int remainingAt(DateTime now) => countdown == SessionStatus.running
      ? endsAtMs - now.millisecondsSinceEpoch
      : remainingMs;

  int elapsedAt(DateTime now) => watch == SessionStatus.running
      ? now.millisecondsSinceEpoch - startedAtMs
      : elapsedMs;

  TimerSession apply(String action, DateTime now) {
    final t = now.millisecondsSinceEpoch;
    switch (action) {
      case TimerActions.countdownPause
          when countdown == SessionStatus.running:
        final left = remainingAt(now);
        return _copy(
          countdown: SessionStatus.paused,
          remainingMs: left < 0 ? 0 : left,
        );
      case TimerActions.countdownResume
          when countdown == SessionStatus.paused:
        return _copy(
          countdown: SessionStatus.running,
          endsAtMs: t + remainingMs,
        );
      case TimerActions.countdownStop:
        return _copy(countdown: SessionStatus.idle);
      case TimerActions.watchLap when watch == SessionStatus.running:
        return _copy(laps: [...laps, elapsedAt(now)]);
      case TimerActions.watchPause when watch == SessionStatus.running:
        return _copy(watch: SessionStatus.paused, elapsedMs: elapsedAt(now));
      case TimerActions.watchResume when watch == SessionStatus.paused:
        return _copy(watch: SessionStatus.running, startedAtMs: t - elapsedMs);
      case TimerActions.watchStop:
        return _copy(watch: SessionStatus.idle, elapsedMs: 0, laps: const []);
      default:
        return this;
    }
  }

  TimerSession _copy({
    SessionStatus? countdown,
    int? remainingMs,
    int? endsAtMs,
    SessionStatus? watch,
    int? elapsedMs,
    int? startedAtMs,
    List<int>? laps,
  }) {
    return TimerSession(
      countdown: countdown ?? this.countdown,
      durationSeconds: durationSeconds,
      remainingMs: remainingMs ?? this.remainingMs,
      endsAtMs: endsAtMs ?? this.endsAtMs,
      watch: watch ?? this.watch,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      laps: laps ?? this.laps,
      language: language,
      vibration: vibration,
    );
  }

  Map<String, dynamic> toJson() => {
        'countdown': countdown.name,
        'durationSeconds': durationSeconds,
        'remainingMs': remainingMs,
        'endsAtMs': endsAtMs,
        'watch': watch.name,
        'elapsedMs': elapsedMs,
        'startedAtMs': startedAtMs,
        'laps': laps,
        'language': language,
        'vibration': vibration,
      };

  factory TimerSession.fromJson(Map<String, dynamic> j) => TimerSession(
        countdown: SessionStatus.values.byName(j['countdown'] as String),
        durationSeconds: j['durationSeconds'] as int,
        remainingMs: j['remainingMs'] as int,
        endsAtMs: j['endsAtMs'] as int,
        watch: SessionStatus.values.byName(j['watch'] as String),
        elapsedMs: j['elapsedMs'] as int,
        startedAtMs: j['startedAtMs'] as int,
        laps: (j['laps'] as List).cast<int>(),
        language: j['language'] as String,
        vibration: (j['vibration'] as List).cast<int>(),
      );
}

/// Small runtime file, separate from the user's data.
class TimerSessionStore {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}timer_session.json');
  }

  Future<TimerSession> read() async {
    try {
      final raw = await (await _file()).readAsString();
      return TimerSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const TimerSession();
    }
  }

  Future<void> write(TimerSession session) async {
    await (await _file())
        .writeAsString(jsonEncode(session.toJson()), flush: true);
  }
}
