import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/haptics.dart';
import '../../../../shared/storage/presentation/providers/storage_providers.dart';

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
    this.remainingMs = 90000,
  });

  final TimerStatus status;
  final int durationSeconds;
  final int remainingMs;

  int get totalMs => durationSeconds * 1000;

  /// Remaining fraction, 1.0 -> 0.0.
  double get progress =>
      totalMs == 0 ? 0 : (remainingMs / totalMs).clamp(0.0, 1.0).toDouble();

  CountdownState copyWith({
    TimerStatus? status,
    int? durationSeconds,
    int? remainingMs,
  }) {
    return CountdownState(
      status: status ?? this.status,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      remainingMs: remainingMs ?? this.remainingMs,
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
    // Last used duration (data is preloaded before the app starts).
    final saved = (ref.read(appDataProvider).value?.profile.lastTimerSeconds ?? 90)
        .clamp(1, maxSeconds)
        .toInt();
    return CountdownState(durationSeconds: saved, remainingMs: saved * 1000);
  }

  void setDuration(int seconds) {
    if (state.status != TimerStatus.idle) return;
    final value = seconds.clamp(0, maxSeconds).toInt();
    state = state.copyWith(durationSeconds: value, remainingMs: value * 1000);

    final data = ref.read(appDataProvider);
    if (value > 0 &&
        data.hasValue &&
        data.requireValue.profile.lastTimerSeconds != value) {
      ref
          .read(appDataProvider.notifier)
          .updateProfile((p) => p.copyWith(lastTimerSeconds: value));
    }
  }

  void start() {
    if (state.totalMs == 0) return;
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

  void quit() {
    _ticker?.stop();
    state = state.copyWith(
      status: TimerStatus.idle,
      remainingMs: state.totalMs,
    );
  }

  /// Re-aligns with the saved session (app reopened, notification button).
  void restore({
    required bool running,
    required int durationSeconds,
    required int remainingMs,
  }) {
    _ticker?.stop();
    state = state.copyWith(durationSeconds: durationSeconds);
    if (remainingMs <= 0) {
      state = state.copyWith(status: TimerStatus.finished, remainingMs: 0);
    } else if (running) {
      _run(remainingMs);
    } else {
      state = state.copyWith(
        status: TimerStatus.paused,
        remainingMs: remainingMs,
      );
    }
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
    _ticker?.stop();
    // The end signal is handled by TimerPlatformSync.
    state = state.copyWith(status: TimerStatus.finished, remainingMs: 0);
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

  /// Elapsed time at each lap (added from the notification), oldest first.
  final List<int> laps;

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
    _tickFrom(state.elapsedMs);
    state = state.copyWith(status: TimerStatus.running);
  }

  void _tickFrom(int elapsedMs) {
    _baseMs = elapsedMs;
    _ticker?.dispose();
    _ticker = Ticker(
      (elapsed) => state = state.copyWith(
        elapsedMs: _baseMs + elapsed.inMilliseconds,
      ),
    )..start();
  }

  void pause() {
    if (state.status != TimerStatus.running) return;
    _ticker?.stop();
    state = state.copyWith(status: TimerStatus.paused);
  }

  void reset() {
    _ticker?.stop();
    state = const StopwatchState();
  }

  /// Re-aligns with the saved session (app reopened, notification button).
  void restore({
    required bool running,
    required int elapsedMs,
    required List<int> laps,
  }) {
    _ticker?.stop();
    if (running) _tickFrom(elapsedMs);
    state = StopwatchState(
      status: running ? TimerStatus.running : TimerStatus.paused,
      elapsedMs: elapsedMs,
      laps: laps,
    );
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

    if (next.reps != previous.reps) {
      Haptics.medium();
    } else if (next.phase != previous.phase) {
      Haptics.light();
    }
    state = next;
  }
}

final repTimerProvider =
    NotifierProvider<RepTimerNotifier, RepTimerState>(RepTimerNotifier.new);
