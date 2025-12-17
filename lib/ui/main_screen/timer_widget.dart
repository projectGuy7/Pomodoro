import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pomodoro/ui/main_screen/bloc/timer_bloc/timer_bloc.dart';

class TimerWidget extends StatelessWidget {
  const TimerWidget({super.key});

  String _formatDuration(int seconds) {
    final minutes = (seconds / 60).floor().toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  String _getModeLabel(TimerMode mode) {
    return switch (mode) {
      TimerMode.work => "Work",
      TimerMode.shortBreak => "Break",
      TimerMode.longBreak => "Long Break",
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerBloc, TimerState>(
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildScoreCard(state),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildModeToggle(state),
                    const SizedBox(height: 40),
                    _buildTimerDisplay(state),
                    const SizedBox(height: 40),
                    _buildControlButtons(context, state),
                    const SizedBox(height: 20),
                    Text(
                      "Sessions Completed: ${state.workSessionsCompleted}",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 10),
                    _buildProgressDots(state.workSessionsCompleted),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScoreCard(TimerState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF6C63FF),
            child: Text(
              "${state.streak}",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 15),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Daily Streak", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("Updated from cloud", style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeToggle(TimerState state) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          _modeButton("Work", active: state.mode == TimerMode.work),
          _modeButton("Break", active: state.mode == TimerMode.shortBreak),
          _modeButton("Long", active: state.mode == TimerMode.longBreak),
        ],
      ),
    );
  }

  Widget _modeButton(String text, {bool active = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: active ? const Color(0xFF6C63FF) : Colors.grey,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimerDisplay(TimerState state) {
    int maxDuration = switch (state.mode) {
      TimerMode.work => 1500,
      TimerMode.shortBreak => 300,
      TimerMode.longBreak => 900,
    };
    double progress = state.duration / maxDuration;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 220,
          height: 220,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 8,
            backgroundColor: Colors.grey.shade100,
            color: state.mode == TimerMode.work ? const Color(0xFF6C63FF) : Colors.teal,
            strokeCap: StrokeCap.round,
          ),
        ),
        Column(
          children: [
            Text(
              _formatDuration(state.duration),
              style: const TextStyle(fontSize: 60, fontWeight: FontWeight.w500, color: Color(0xFF1A1C1E)),
            ),
            Text(
              _getModeLabel(state.mode),
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildControlButtons(BuildContext context, TimerState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (state is TimerInitial || state is TimerRunPause || state is TimerRunComplete)
          _circleIconButton(
            Icons.play_arrow_rounded,
            color: const Color(0xFF6C63FF),
            isLarge: true,
            onPressed: () {
              if (state is TimerRunPause) {
                context.read<TimerBloc>().add(TimerResumed());
              } else {
                context.read<TimerBloc>().add(TimerStarted(duration: state.duration));
              }
            },
          )
        else
          _circleIconButton(
            Icons.pause_rounded,
            color: const Color(0xFF6C63FF),
            isLarge: true,
            onPressed: () => context.read<TimerBloc>().add(TimerPaused()),
          ),
        const SizedBox(width: 20),
        _circleIconButton(
          Icons.refresh_rounded,
          onPressed: () => context.read<TimerBloc>().add(TimerReset()),
        ),
      ],
    );
  }

  Widget _circleIconButton(IconData icon, {Color? color, bool isLarge = false, VoidCallback? onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.all(isLarge ? 20 : 15),
        decoration: BoxDecoration(
          color: color ?? Colors.grey.shade100,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color != null ? Colors.white : Colors.black87, size: isLarge ? 35 : 25),
      ),
    );
  }

  Widget _buildProgressDots(int completed) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        bool isFilled = index < completed;
        
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: isFilled ? const Color(0xFF6C63FF) : Colors.grey.shade300,
            shape: BoxShape.circle,
            boxShadow: isFilled ? [
              BoxShadow(
                color: const Color(0xFF6C63FF).withOpacity(0.4),
                blurRadius: 4,
              )
            ] : null,
          ),
        );
      }),
    );
  }
}