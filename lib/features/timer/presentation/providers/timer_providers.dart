import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/haptics.dart';
import '../../../profile/presentation/providers/profile_providers.dart';

enum TimerMode { timer, stopwatch, repTimer }

enum TimerStatus { idle, running, paused, finished }

enum RepPhase { eccentric, concentric }

class TimerModeNotifier extends Notifier<TimerMode> {
  @override
  TimerMode build() => TimerMode.timer;

  void setMode(TimerMode mode) => state = mode;
}

final timerModeProvider =
    NotifierProvider<TimerModeNotifier, TimerMode>(TimerModeNotifier.new);

// ---------------------------------------------------------------------------
// Countdown
// ---------------------------------------------------------------------------

class CountdownState {
  const CountdownState({
    this.status = TimerStatus.idle,
    this.durationSeconds = 90,
    this.sets = 1,
    this.currentSet = 1,
    this.totalSets = 1,
    this.remainingMs = 90000,
    this.extraMs = 0,
  });

  final TimerStatus status;

  /// Configured duration.
  final int durationSeconds;

  /// Configured repetitions (advanced view).
  final int sets;

  /// Progress of the running countdown.
  final int currentSet;
  final int totalSets;
  final int remainingMs;

  /// Time added with "+15 s" to the current set.
  final int extraMs;

  int get totalMs => durationSeconds * 1000;

  /// Remaining fraction, 1.0 -> 0.0.
  double get progress {
    final run = totalMs + extraMs;
    return run == 0 ? 0 : (remainingMs / run).clamp(0.0, 1.0).toDouble();
  }

  CountdownState copyWith({
    TimerStatus? status,
    int? durationSeconds,
    int? sets,
    int? currentSet,
    int? totalSets,
    int? remainingMs,
    int? extraMs,
  }) {
    return CountdownState(
      status: status ?? this.status,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      sets: sets ?? this.sets,
      currentSet: currentSet ?? this.currentSet,
      totalSets: totalSets ?? this.totalSets,
      remainingMs: remainingMs ?? this.remainingMs,
      extraMs: extraMs ?? this.extraMs,
    );
  }
}

/// All timers are driven by a [Ticker]: frame-accurate, monotonic, no drift.
class CountdownNotifier extends Notifier<CountdownState> {
  static const int maxSeconds = 59 * 60 + 59;

  Ticker? _ticker;
  int _baseMs = 0;

  @override
  CountdownState build() {
    ref.onDispose(() => _ticker?.dispose());
    return const CountdownState();
  }

  void setDuration(int seconds) {
    if (state.status != TimerStatus.idle) return;
    final value = seconds.clamp(0, maxSeconds).toInt();
    state = state.copyWith(durationSeconds: value, remainingMs: value * 1000);
  }

  void setSets(int sets) {
    if (state.status != TimerStatus.idle) return;
    state = state.copyWith(sets: sets.clamp(1, 10).toInt());
  }

  /// [repeat] restarts automatically for the configured number of sets.
  void start({bool repeat = false}) {
    if (state.totalMs == 0) return;
    state = state.copyWith(
      currentSet: 1,
      totalSets: repeat ? state.sets : 1,
      extraMs: 0,
    );
    _run(state.totalMs);
  }

  void pause() {
    if (state.status != TimerStatus.running) return;
    _ticker?.stop();
    state = state.copyWith(status: TimerStatus.paused);
  }

  void resume() {
    if (state.status != TimerStatus.paused) return;
    _run(state.remainingMs);
  }

  void addSeconds(int seconds) {
    final active = state.status == TimerStatus.running ||
        state.status == TimerStatus.paused;
    if (!active) return;
    final ms = seconds * 1000;
    _baseMs += ms;
    state = state.copyWith(
      remainingMs: state.remainingMs + ms,
      extraMs: state.extraMs + ms,
    );
  }

  void quit() {
    _ticker?.stop();
    state = state.copyWith(
      status: TimerStatus.idle,
      currentSet: 1,
      totalSets: 1,
      remainingMs: state.totalMs,
      extraMs: 0,
    );
  }

  void _run(int fromMs) {
    _baseMs = fromMs;
    _ticker?.dispose();
    _ticker = Ticker(_onTick)..start();
    state = state.copyWith(status: TimerStatus.running, remainingMs: fromMs);
  }

  void _onTick(Duration elapsed) {
    final remaining = _baseMs - elapsed.inMilliseconds;
    if (remaining > 0) {
      state = state.copyWith(remainingMs: remaining);
      return;
    }

    if (ref.read(userProfileProvider).timerVibration) Haptics.vibrate();

    if (state.currentSet < state.totalSets) {
      // Next set on the same ticker.
      _baseMs = elapsed.inMilliseconds + state.totalMs;
      state = state.copyWith(
        currentSet: state.currentSet + 1,
        remainingMs: state.totalMs,
        extraMs: 0,
      );
    } else {
      _ticker?.stop();
      state = state.copyWith(status: TimerStatus.finished, remainingMs: 0);
    }
  }
}

final countdownProvider =
    NotifierProvider<CountdownNotifier, CountdownState>(CountdownNotifier.new);

// ---------------------------------------------------------------------------
// Stopwatch
// ---------------------------------------------------------------------------

class StopwatchState {
  const StopwatchState({
    this.status = TimerStatus.idle,
    this.elapsedMs = 0,
    this.laps = const [],
  });

  final TimerStatus status;
  final int elapsedMs;

  /// Total elapsed time at each lap, oldest first.
  final List<int> laps;

  /// Duration of each lap, oldest first.
  List<int> get splits => [
        for (var i = 0; i < laps.length; i++)
          laps[i] - (i == 0 ? 0 : laps[i - 1]),
      ];

  StopwatchState copyWith({
    TimerStatus? status,
    int? elapsedMs,
    List<int>? laps,
  }) {
    return StopwatchState(
      status: status ?? this.status,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      laps: laps ?? this.laps,
    );
  }
}

class StopwatchNotifier extends Notifier<StopwatchState> {
  Ticker? _ticker;
  int _baseMs = 0;

  @override
  StopwatchState build() {
    ref.onDispose(() => _ticker?.dispose());
    return const StopwatchState();
  }

  /// Starts, or resumes after a pause.
  void start() {
    if (state.status == TimerStatus.running) return;
    _baseMs = state.elapsedMs;
    _ticker?.dispose();
    _ticker = Ticker(
      (elapsed) => state = state.copyWith(
        elapsedMs: _baseMs + elapsed.inMilliseconds,
      ),
    )..start();
    state = state.copyWith(status: TimerStatus.running);
  }

  void pause() {
    if (state.status != TimerStatus.running) return;
    _ticker?.stop();
    state = state.copyWith(status: TimerStatus.paused);
  }

  void lap() {
    if (state.status != TimerStatus.running) return;
    state = state.copyWith(laps: [...state.laps, state.elapsedMs]);
  }

  void reset() {
    _ticker?.stop();
    state = const StopwatchState();
  }
}

final stopwatchProvider =
    NotifierProvider<StopwatchNotifier, StopwatchState>(StopwatchNotifier.new);

// ---------------------------------------------------------------------------
// Rep timer (time under tension)
// ---------------------------------------------------------------------------

class RepTimerState {
  const RepTimerState({
    this.status = TimerStatus.idle,
    this.eccentricSeconds = 3,
    this.concentricSeconds = 1,
    this.elapsedMs = 0,
    this.reps = 0,
  });

  final TimerStatus status;
  final int eccentricSeconds;
  final int concentricSeconds;

  /// Time elapsed inside the current rep.
  final int elapsedMs;

  /// Completed reps.
  final int reps;

  int get eccentricMs => eccentricSeconds * 1000;
  int get cycleMs => (eccentricSeconds + concentricSeconds) * 1000;

  RepPhase get phase =>
      elapsedMs < eccentricMs ? RepPhase.eccentric : RepPhase.concentric;

  int get _phaseTotalMs => phase == RepPhase.eccentric
      ? eccentricMs
      : concentricSeconds * 1000;

  int get _phaseElapsedMs =>
      phase == RepPhase.eccentric ? elapsedMs : elapsedMs - eccentricMs;

  /// 0.0 -> 1.0 inside the current phase.
  double get phaseProgress =>
      (_phaseElapsedMs / _phaseTotalMs).clamp(0.0, 1.0).toDouble();

  int get secondsLeft =>
      ((_phaseTotalMs - _phaseElapsedMs) / 1000).ceil().clamp(1, 99).toInt();

  /// 0 = top of the movement, 1 = bottom.
  double get depth {
    if (status == TimerStatus.idle) return 0;
    return phase == RepPhase.eccentric ? phaseProgress : 1 - phaseProgress;
  }

  RepTimerState copyWith({
    TimerStatus? status,
    int? eccentricSeconds,
    int? concentricSeconds,
    int? elapsedMs,
    int? reps,
  }) {
    return RepTimerState(
      status: status ?? this.status,
      eccentricSeconds: eccentricSeconds ?? this.eccentricSeconds,
      concentricSeconds: concentricSeconds ?? this.concentricSeconds,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      reps: reps ?? this.reps,
    );
  }
}

class RepTimerNotifier extends Notifier<RepTimerState> {
  Ticker? _ticker;
  int _baseElapsedMs = 0;
  int _baseReps = 0;

  @override
  RepTimerState build() {
    ref.onDispose(() => _ticker?.dispose());
    return const RepTimerState();
  }

  void setEccentric(int seconds) {
    if (state.status != TimerStatus.idle) return;
    state = state.copyWith(eccentricSeconds: seconds.clamp(1, 10).toInt());
  }

  void setConcentric(int seconds) {
    if (state.status != TimerStatus.idle) return;
    state = state.copyWith(concentricSeconds: seconds.clamp(1, 10).toInt());
  }

  void start() {
    if (state.status != TimerStatus.idle) return;
    _run(0, 0);
  }

  void pause() {
    if (state.status != TimerStatus.running) return;
    _ticker?.stop();
    state = state.copyWith(status: TimerStatus.paused);
  }

  void resume() {
    if (state.status != TimerStatus.paused) return;
    _run(state.elapsedMs, state.reps);
  }

  void quit() {
    _ticker?.stop();
    state = state.copyWith(status: TimerStatus.idle, elapsedMs: 0, reps: 0);
  }

  void _run(int elapsedMs, int reps) {
    _baseElapsedMs = elapsedMs;
    _baseReps = reps;
    _ticker?.dispose();
    _ticker = Ticker(_onTick)..start();
    state = state.copyWith(
      status: TimerStatus.running,
      elapsedMs: elapsedMs,
      reps: reps,
    );
  }

  void _onTick(Duration elapsed) {
    final total = _baseElapsedMs + elapsed.inMilliseconds;
    final previous = state;
    final next = previous.copyWith(
      elapsedMs: total % previous.cycleMs,
      reps: _baseReps + total ~/ previous.cycleMs,
    );

    if (ref.read(userProfileProvider).timerVibration) {
      if (next.reps != previous.reps) {
        Haptics.medium();
      } else if (next.phase != previous.phase) {
        Haptics.light();
      }
    }
    state = next;
  }
}

final repTimerProvider =
    NotifierProvider<RepTimerNotifier, RepTimerState>(RepTimerNotifier.new);
