import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

enum SessionStatus { idle, running, paused }

/// Wall-clock snapshot of the timers. Shared with the native Android code,
/// which draws the notifications and applies their buttons to this file.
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
    this.vibration = const [],
    this.labels = const {},
  });

  final SessionStatus countdown;
  final int durationSeconds;
  final int remainingMs;
  final int endsAtMs;
  final SessionStatus watch;
  final int elapsedMs;
  final int startedAtMs;
  final List<int> laps;

  /// End-of-timer timings; empty = vibration off.
  final List<int> vibration;

  /// Notification texts in the app language.
  final Map<String, String> labels;

  int remainingAt(DateTime now) => countdown == SessionStatus.running
      ? endsAtMs - now.millisecondsSinceEpoch
      : remainingMs;

  int elapsedAt(DateTime now) => watch == SessionStatus.running
      ? now.millisecondsSinceEpoch - startedAtMs
      : elapsedMs;

  Map<String, dynamic> toJson() => {
        'countdown': countdown.name,
        'durationSeconds': durationSeconds,
        'remainingMs': remainingMs,
        'endsAtMs': endsAtMs,
        'watch': watch.name,
        'elapsedMs': elapsedMs,
        'startedAtMs': startedAtMs,
        'laps': laps,
        'vibration': vibration,
        'labels': labels,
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
        vibration: (j['vibration'] as List? ?? const []).cast<int>(),
        labels: (j['labels'] as Map? ?? const {}).cast<String, String>(),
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
