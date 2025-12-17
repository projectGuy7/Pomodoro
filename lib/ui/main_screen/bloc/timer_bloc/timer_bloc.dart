import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';

part 'timer_event.dart';
part 'timer_state.dart';

class TimerBloc extends Bloc<TimerEvent, TimerState> {
  static const int _workDuration = 1500;
  static const int _shortBreak = 300;
  static const int _longBreak = 900;

  StreamSubscription<int>? _timerSubscription;
  StreamSubscription<DocumentSnapshot>? _streakSubscription;

  TimerBloc() : super(const TimerInitial(_workDuration, TimerMode.work, 0, 0)) {
    _setupStreakListener();

    on<TimerStarted>(_onStarted);
    on<TimerPaused>(_onPaused);
    on<TimerResumed>(_onResumed);
    on<TimerReset>(_onReset);
    on<_TimerTicked>(_onTicked);
    on<_StreakUpdated>(_onStreakUpdated);
  }

  void _setupStreakListener() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _streakSubscription = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .listen((snapshot) {
        if (snapshot.exists) {
          final data = snapshot.data() as Map<String, dynamic>;
          final streak = data['streak'] ?? 0;
          add(_StreakUpdated(streak: streak));
        }
      });
    }
  }

  @override
  Future<void> close() {
    _timerSubscription?.cancel();
    _streakSubscription?.cancel();
    return super.close();
  }

  void _onStreakUpdated(_StreakUpdated event, Emitter<TimerState> emit) {
    emit(state.copyWith(streak: event.streak));
  }

  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    emit(TimerRunInProgress(event.duration, state.mode, state.workSessionsCompleted, state.streak));
    _timerSubscription?.cancel();
    _timerSubscription = _tick(event.duration).listen(
      (duration) => add(_TimerTicked(duration: duration)),
    );
  }

  void _onPaused(TimerPaused event, Emitter<TimerState> emit) {
    if (state is TimerRunInProgress) {
      _timerSubscription?.pause();
      emit(TimerRunPause(state.duration, state.mode, state.workSessionsCompleted, state.streak));
    }
  }

  void _onResumed(TimerResumed event, Emitter<TimerState> emit) {
    if (state is TimerRunPause) {
      _timerSubscription?.resume();
      emit(TimerRunInProgress(state.duration, state.mode, state.workSessionsCompleted, state.streak));
    }
  }

  void _onReset(TimerReset event, Emitter<TimerState> emit) {
    _timerSubscription?.cancel();
    emit(TimerInitial(_workDuration, TimerMode.work, 0, state.streak));
  }

  void _onTicked(_TimerTicked event, Emitter<TimerState> emit) {
    if (event.duration > 0) {
      emit(TimerRunInProgress(event.duration, state.mode, state.workSessionsCompleted, state.streak));
    } else {
      _timerSubscription?.cancel();
      emit(TimerRunComplete(state.mode, state.workSessionsCompleted, state.streak));
      _determineNextSession(emit);
    }
  }

  void _determineNextSession(Emitter<TimerState> emit) {
    if (state.mode == TimerMode.work) {
      final newCount = state.workSessionsCompleted + 1;
      if (newCount % 4 == 0) {
        _updateStreakInFirestore();
        emit(TimerInitial(_longBreak, TimerMode.longBreak, newCount, state.streak));
      } else {
        emit(TimerInitial(_shortBreak, TimerMode.shortBreak, newCount, state.streak));
      }
    } else if (state.mode == TimerMode.longBreak) {
      emit(TimerInitial(_workDuration, TimerMode.work, 0, state.streak));
    } else {
      emit(TimerInitial(_workDuration, TimerMode.work, state.workSessionsCompleted, state.streak));
    }
  }

  Future<void> _updateStreakInFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final today = DateTime.now().toIso8601String().split('T')[0];

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        transaction.set(docRef, {'streak': 1, 'last_streak_date': today});
        return;
      }
      final lastDate = snapshot.data()?['last_streak_date'] as String?;
      if (lastDate != today) {
        transaction.update(docRef, {
          'streak': FieldValue.increment(1),
          'last_streak_date': today,
        });
      }
    });
  }

  Stream<int> _tick(int ticks) {
    return Stream.periodic(const Duration(seconds: 1), (x) => ticks - x - 1).take(ticks);
  }
}