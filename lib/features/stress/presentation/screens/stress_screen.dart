import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/stress_entry.dart';
import '../providers/stress_provider.dart';

class StressScreen extends ConsumerWidget {
  const StressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state    = ref.watch(stressFormProvider);
    final notifier = ref.read(stressFormProvider.notifier);

    ref.listen<StressFormState>(stressFormProvider, (_, next) {
      if (next.saved) {
        // ✅ Reset form to defaults after save
        notifier.reset();
        ref.invalidate(recentStressEntriesProvider);
        ref.invalidate(weeklyAverageStressProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stress level logged!')),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Stress Check-In')),
      // ✅ Pull-to-refresh
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(recentStressEntriesProvider);
          ref.invalidate(weeklyAverageStressProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Weekly average banner
            ref.watch(weeklyAverageStressProvider).when(
              data: (avg) => avg > 0
                  ? _WeeklyBanner(avg: avg)
                  : const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 12),

            // Stress meter card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'How stressed are you right now?',
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      '${state.level}',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: _levelColor(state.level),
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      _levelLabel(state.level),
                      style: TextStyle(
                        color: _levelColor(state.level),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Slider(
                      value: state.level.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      activeColor: _levelColor(state.level),
                      label: state.level.toString(),
                      onChanged: (v) => notifier.setLevel(v.round()),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Calm', style: Theme.of(context).textTheme.labelSmall),
                        Text('Overwhelmed', style: Theme.of(context).textTheme.labelSmall),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Notes field — uses a key tied to saved state so it resets visually
            TextField(
              key: ValueKey(state.saved),
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: "What's on your mind? (optional)",
                label: Text('Notes'),
              ),
              onChanged: notifier.setNotes,
            ),
            const SizedBox(height: 12),

            if (state.failure != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  state.failure!.message,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),

            FilledButton(
              onPressed: state.isLoading ? null : notifier.save,
              child: state.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Log Stress Level'),
            ),
            const SizedBox(height: 24),

            // Recent history
            ref.watch(recentStressEntriesProvider).when(
              data: (entries) => entries.isEmpty
                  ? const SizedBox.shrink()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('This Week',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        ...entries.map((e) => _StressHistoryTile(entry: e)),
                      ],
                    ),
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Color _levelColor(int level) {
    if (level <= 3) return AppTheme.focusColor;
    if (level <= 6) return AppTheme.journalColor;
    return AppTheme.stressColor;
  }

  String _levelLabel(int level) {
    if (level <= 2) return 'Very Calm';
    if (level <= 4) return 'Mild Stress';
    if (level <= 6) return 'Moderate';
    if (level <= 8) return 'High Stress';
    return 'Overwhelmed';
  }
}

class _WeeklyBanner extends StatelessWidget {
  final double avg;
  const _WeeklyBanner({required this.avg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.stressColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.stressColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.favorite_rounded, color: AppTheme.stressColor, size: 20),
          const SizedBox(width: 8),
          Text(
            '7-day avg stress: ${avg.toStringAsFixed(1)}/10',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.stressColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _StressHistoryTile extends StatelessWidget {
  final StressEntry entry;
  const _StressHistoryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final level = entry.level;
    final color = level <= 3
        ? AppTheme.focusColor
        : level <= 6
            ? AppTheme.journalColor
            : AppTheme.stressColor;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Text(
            '$level',
            style: TextStyle(color: color, fontWeight: FontWeight.w800),
          ),
        ),
        title: Text(
          _formatDate(entry.date),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        subtitle: entry.notes != null
            ? Text(entry.notes!, maxLines: 1, overflow: TextOverflow.ellipsis)
            : null,
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now  = DateTime.now();
    final diff = now.difference(dt).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${dt.day}/${dt.month}';
  }
}