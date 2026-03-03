import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/sleep_provider.dart';

class SleepLogScreen extends ConsumerWidget {
  const SleepLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state    = ref.watch(sleepFormProvider);
    final notifier = ref.read(sleepFormProvider.notifier);

    ref.listen<SleepFormState>(sleepFormProvider, (_, next) {
      if (next.saved) {
        notifier.reset();
        ref.invalidate(recentSleepEntriesProvider);
        ref.invalidate(weeklyAverageSleepProvider);
        if (context.mounted) context.pop();
      }
    });

    // Validation: wake time must be after bedtime
    final duration   = state.wakeTime.difference(state.bedtime);
    final isValid    = duration.inMinutes > 0;
    final isTooBig   = duration.inHours > 24;
    final canSave    = isValid && !isTooBig && !state.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Log Sleep')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bedtime picker
            _TimeTile(
              label: 'Bedtime',
              time: state.bedtime,
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(state.bedtime),
                );
                if (picked != null) {
                  final now = DateTime.now();
                  // Smart date: if picked hour is after current hour, it was
                  // last night; otherwise use today
                  final isLastNight = picked.hour > now.hour ||
                      (picked.hour == now.hour && picked.minute > now.minute);
                  final date = isLastNight
                      ? now.subtract(const Duration(days: 1))
                      : now;
                  notifier.setBedtime(DateTime(
                    date.year, date.month, date.day,
                    picked.hour, picked.minute,
                  ));
                }
              },
            ),
            const SizedBox(height: 12),

            // Wake time picker
            _TimeTile(
              label: 'Wake Time',
              time: state.wakeTime,
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(state.wakeTime),
                );
                if (picked != null) {
                  final now = DateTime.now();
                  notifier.setWakeTime(DateTime(
                    now.year, now.month, now.day,
                    picked.hour, picked.minute,
                  ));
                }
              },
            ),
            const SizedBox(height: 24),

            // Duration display — shows error if invalid
            _durationWidget(context, state, isValid, isTooBig),
            const SizedBox(height: 16),

            // Quality slider
            Text('Sleep Quality',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Row(
              children: [
                const Text('Poor'),
                Expanded(
                  child: Slider(
                    value: state.qualityScore,
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: _qualityLabel(state.qualityScore),
                    onChanged: notifier.setQuality,
                  ),
                ),
                const Text('Great'),
              ],
            ),

            const Spacer(),

            if (state.failure != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  state.failure!.message,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.error),
                ),
              ),

            FilledButton(
              onPressed: canSave ? notifier.save : null,
              child: state.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Save Sleep Entry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _durationWidget(
      BuildContext context, SleepFormState state, bool isValid, bool isTooBig) {
    if (!isValid) {
      return Center(
        child: Text(
          'Wake time must be after bedtime',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );
    }
    if (isTooBig) {
      return Center(
        child: Text(
          'Duration over 24h — check your times',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );
    }
    final diff = state.wakeTime.difference(state.bedtime);
    final h = diff.inHours;
    final m = diff.inMinutes.remainder(60);
    final label = '${h}h ${m}m';
    return Center(
      child: Text(
        label,
        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  String _qualityLabel(double score) {
    switch (score.round()) {
      case 1:  return 'Very Poor';
      case 2:  return 'Poor';
      case 3:  return 'Fair';
      case 4:  return 'Good';
      case 5:  return 'Excellent';
      default: return 'Fair';
    }
  }
}

class _TimeTile extends StatelessWidget {
  final String label;
  final DateTime time;
  final VoidCallback onTap;

  const _TimeTile({
    required this.label,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Theme.of(context)
          .colorScheme
          .surfaceContainerHighest
          .withOpacity(0.5),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      title: Text(label),
      trailing: Text(
        TimeOfDay.fromDateTime(time).format(context),
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      onTap: onTap,
    );
  }
}