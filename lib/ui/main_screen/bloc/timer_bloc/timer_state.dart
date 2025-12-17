part of 'timer_bloc.dart';

enum TimerMode { work, shortBreak, longBreak }

@immutable
sealed class TimerState {
  final int duration;
  final TimerMode mode;
  final int workSessionsCompleted;
  final int streak;

  const TimerState(this.duration, this.mode, this.workSessionsCompleted, this.streak);

  TimerState copyWith({int? duration, TimerMode? mode, int? workSessionsCompleted, int? streak});
}

final class TimerInitial extends TimerState {
  const TimerInitial(super.duration, super.mode, super.workSessionsCompleted, super.streak);

  @override
  TimerInitial copyWith({int? duration, TimerMode? mode, int? workSessionsCompleted, int? streak}) {
    return TimerInitial(
      duration ?? this.duration,
      mode ?? this.mode,
      workSessionsCompleted ?? this.workSessionsCompleted,
      streak ?? this.streak,
    );
  }
}

final class TimerRunInProgress extends TimerState {
  const TimerRunInProgress(super.duration, super.mode, super.workSessionsCompleted, super.streak);

  @override
  TimerRunInProgress copyWith({int? duration, TimerMode? mode, int? workSessionsCompleted, int? streak}) {
    return TimerRunInProgress(
      duration ?? this.duration,
      mode ?? this.mode,
      workSessionsCompleted ?? this.workSessionsCompleted,
      streak ?? this.streak,
    );
  }
}

final class TimerRunPause extends TimerState {
  const TimerRunPause(super.duration, super.mode, super.workSessionsCompleted, super.streak);

  @override
  TimerRunPause copyWith({int? duration, TimerMode? mode, int? workSessionsCompleted, int? streak}) {
    return TimerRunPause(
      duration ?? this.duration,
      mode ?? this.mode,
      workSessionsCompleted ?? this.workSessionsCompleted,
      streak ?? this.streak,
    );
  }
}

final class TimerRunComplete extends TimerState {
  const TimerRunComplete(TimerMode mode, int workSessionsCompleted, int streak) 
      : super(0, mode, workSessionsCompleted, streak);

  @override
  TimerRunComplete copyWith({int? duration, TimerMode? mode, int? workSessionsCompleted, int? streak}) {
    return TimerRunComplete(
      mode ?? this.mode,
      workSessionsCompleted ?? this.workSessionsCompleted,
      streak ?? this.streak,
    );
  }
}