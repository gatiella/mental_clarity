import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/focus_provider.dart';

class FocusScreen extends ConsumerWidget {
  const FocusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen safely for completed session changes
    ref.listen<PomodoroState>(pomodoroProvider, (prev, next) {
      if (prev?.completedPomodoros != next.completedPomodoros) {
        ref.invalidate(todaySessionCountProvider);
        ref.invalidate(todayFocusMinutesProvider);
      }
    });

    final state = ref.watch(pomodoroProvider);
    final notifier = ref.read(pomodoroProvider.notifier);

    final mins = state.secondsRemaining ~/ 60;
    final secs = state.secondsRemaining % 60;

    final phaseLabel = _phaseLabel(state.phase);
    final phaseColor = _phaseColor(state.phase);

    return Scaffold(
      appBar: AppBar(title: const Text('Focus')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // =======================
              // Stats Row
              // =======================
              Row(
                children: [
                  ref.watch(todaySessionCountProvider).when(
                        data: (count) => Expanded(
                          child: _StatTile(
                            label: 'Sessions today',
                            value: '$count',
                            color: phaseColor,
                          ),
                        ),
                        loading: () =>
                            const Expanded(child: SizedBox.shrink()),
                        error: (_, __) =>
                            const Expanded(child: SizedBox.shrink()),
                      ),
                  const SizedBox(width: 12),
                  ref.watch(todayFocusMinutesProvider).when(
                        data: (m) => Expanded(
                          child: _StatTile(
                            label: 'Minutes focused',
                            value: '$m',
                            color: phaseColor,
                          ),
                        ),
                        loading: () =>
                            const Expanded(child: SizedBox.shrink()),
                        error: (_, __) =>
                            const Expanded(child: SizedBox.shrink()),
                      ),
                ],
              ),
              const SizedBox(height: 16),

              // =======================
              // Main Content
              // =======================
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // ✅ FIX
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Phase Label
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Text(
                          phaseLabel,
                          key: ValueKey(state.phase),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color: phaseColor,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Timer Circle
                      Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: phaseColor, width: 5),
                          color: phaseColor.withOpacity(0.06),
                        ),
                        child: Center(
                          child: Text(
                            '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                  color: phaseColor,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),

                     // Controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton.outlined(
                            iconSize: 22,
                            icon: const Icon(Icons.restart_alt_rounded),
                            onPressed: notifier.reset,
                            tooltip: 'Reset',
                          ),
                          const SizedBox(width: 20),

                          Flexible(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: phaseColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 16,
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: notifier.toggle,
                              icon: Icon(
                                state.isRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                              label: Text(
                                state.isRunning ? 'Pause' : 'Start',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),

                          const SizedBox(width: 20),
                          IconButton.outlined(
                            iconSize: 22,
                            icon: const Icon(Icons.skip_next_rounded),
                            onPressed: notifier.skipPhase,
                            tooltip: 'Skip to next phase',
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Pomodoro Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (i) {
                          final filled =
                              i < state.completedPomodoros % 4;
                          return Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 4),
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: filled
                                  ? phaseColor
                                  : phaseColor.withOpacity(0.2),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 16),

                      // Phase Hint
                      Text(
                        _phaseHint(state.phase),
                        style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _phaseLabel(PomodoroPhase phase) {
    switch (phase) {
      case PomodoroPhase.work:
        return 'Deep Work';
      case PomodoroPhase.shortBreak:
        return 'Short Break';
      case PomodoroPhase.longBreak:
        return 'Long Break';
    }
  }

  String _phaseHint(PomodoroPhase phase) {
    switch (phase) {
      case PomodoroPhase.work:
        return 'Stay focused — distractions off';
      case PomodoroPhase.shortBreak:
        return 'Step away, stretch, breathe';
      case PomodoroPhase.longBreak:
        return 'Well earned — take a proper break';
    }
  }

  Color _phaseColor(PomodoroPhase phase) {
    switch (phase) {
      case PomodoroPhase.work:
        return AppTheme.focusColor;
      case PomodoroPhase.shortBreak:
        return AppTheme.sleepColor;
      case PomodoroPhase.longBreak:
        return AppTheme.analyticsColor;
    }
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style:
                Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
          ),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
