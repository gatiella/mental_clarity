import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mental_clarity_dashboard/features/journal/domain/entities/journal_entry.dart';
import 'package:mental_clarity_dashboard/features/settings/presentation/providers/settings_provider.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../focus/presentation/providers/focus_provider.dart';
import '../../../journal/presentation/providers/journal_provider.dart';
import '../../../sleep/presentation/providers/sleep_provider.dart';
import '../../../stress/presentation/providers/stress_provider.dart';
import '../../../subscription/presentation/providers/subscription_provider.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sleepAvg     = ref.watch(weeklyAverageSleepProvider);
    final stressAvg    = ref.watch(weeklyAverageStressProvider);
    final sessionCount = ref.watch(todaySessionCountProvider);
    final hasSleep     = ref.watch(hasSleepTodayProvider);
    final hasStress    = ref.watch(hasStressTodayProvider);
    final hasJournal   = ref.watch(hasJournalTodayProvider);
    final isPro        = ref.watch(isProProvider);
    final streak       = ref.watch(streakProvider);
    final summary      = ref.watch(weeklySummaryProvider);
    final lastNight    = ref.watch(lastNightSleepProvider);
    final settings     = ref.watch(settingsProvider);

    final entriesAsync = ref.watch(recentJournalEntriesProvider);
    final lastMood = entriesAsync.valueOrNull?.isNotEmpty == true
        ? entriesAsync.value!.first.mood.emoji
        : '—';

    final doneCount = [
      hasSleep.valueOrNull ?? false,
      hasStress.valueOrNull ?? false,
      hasJournal.valueOrNull ?? false,
    ].where((v) => v).length;

    // Fire streak milestone notification when streak hits 7/14/30
    streak.whenData((s) {
      if (s == 7 || s == 14 || s == 30) {
        NotificationService.instance.showStreakMilestone(s);
      }
    });

    // Fire sleep goal achieved notification if last night hit goal
    lastNight.whenData((hours) {
      if (hours != null && hours >= settings.sleepGoalHours) {
        NotificationService.instance.showSleepGoalAchieved(hours);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mental Clarity'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'Analytics',
            onPressed: () => context.go(AppRoutes.analytics),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.go(AppRoutes.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(weeklyAverageSleepProvider);
          ref.invalidate(weeklyAverageStressProvider);
          ref.invalidate(todaySessionCountProvider);
          ref.invalidate(hasSleepTodayProvider);
          ref.invalidate(hasStressTodayProvider);
          ref.invalidate(hasJournalTodayProvider);
          ref.invalidate(recentJournalEntriesProvider);
          ref.invalidate(streakProvider);
          ref.invalidate(weeklySummaryProvider);
          ref.invalidate(lastNightSleepProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Greeting + progress ring ───────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greeting(),
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Here's how you're doing.",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                _DailyProgressBadge(doneCount: doneCount),
              ],
            ),
            const SizedBox(height: 16),

            // ── Streak + Sleep goal row ────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _StreakCard(streakAsync: streak),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SleepGoalCard(
                    lastNightAsync: lastNight,
                    goal: settings.sleepGoalHours,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Quick stats ────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Icons.bedtime_rounded,
                    color: AppTheme.sleepColor,
                    value: sleepAvg.when(
                      data: (v) => '${v.toStringAsFixed(1)}h',
                      loading: () => '…',
                      error: (_, __) => '—',
                    ),
                    label: 'Avg Sleep',
                    onTap: () => context.go(AppRoutes.sleep),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    icon: Icons.favorite_rounded,
                    color: AppTheme.stressColor,
                    value: stressAvg.when(
                      data: (v) => v > 0 ? v.toStringAsFixed(1) : '—',
                      loading: () => '…',
                      error: (_, __) => '—',
                    ),
                    label: 'Avg Stress',
                    onTap: () => context.push(AppRoutes.stress),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    icon: Icons.timer_outlined,
                    color: AppTheme.focusColor,
                    value: sessionCount.when(
                      data: (v) => '$v',
                      loading: () => '…',
                      error: (_, __) => '—',
                    ),
                    label: 'Sessions',
                    onTap: () => context.go(AppRoutes.focus),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    icon: Icons.mood_rounded,
                    color: AppTheme.journalColor,
                    value: lastMood,
                    label: 'Mood',
                    onTap: () => context.go(AppRoutes.journal),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Weekly summary ─────────────────────────────────────────────
            _WeeklySummaryCard(summaryAsync: summary),
            const SizedBox(height: 16),

            // ── Today's checklist ──────────────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Today's Check-In",
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        if (doneCount == 3)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_rounded,
                                    size: 12, color: Colors.green),
                                SizedBox(width: 4),
                                Text('All done!',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.green,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _CheckInTile(
                      icon: Icons.bedtime_rounded,
                      color: AppTheme.sleepColor,
                      label: 'Log last night\'s sleep',
                      doneAsync: hasSleep,
                      onTap: () => context.push(AppRoutes.sleepLog),
                    ),
                    _CheckInTile(
                      icon: Icons.favorite_rounded,
                      color: AppTheme.stressColor,
                      label: 'Rate your stress level',
                      doneAsync: hasStress,
                      onTap: () => context.push(AppRoutes.stress),
                    ),
                    _CheckInTile(
                      icon: Icons.auto_stories_rounded,
                      color: AppTheme.journalColor,
                      label: 'Write a journal entry',
                      doneAsync: hasJournal,
                      onTap: () => context.push(AppRoutes.journalEntry),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Pro upsell / Pro active ────────────────────────────────────
            if (!isPro) _ProUpsellCard(),
            if (isPro) _ProActiveBanner(),
            const SizedBox(height: 16),

            // ── Quick-start Pomodoro ───────────────────────────────────────
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.go(AppRoutes.focus),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.focusColor.withOpacity(0.8),
                      AppTheme.focusColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_rounded,
                        color: Colors.white, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Start a Focus Session',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  )),
                          Text('25-min Pomodoro timer',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                      color: Colors.white.withOpacity(0.85))),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        color: Colors.white, size: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning 🌤';
    if (hour < 17) return 'Good afternoon ☀️';
    return 'Good evening 🌙';
  }
}

// ─── Streak Card ──────────────────────────────────────────────────────────────

class _StreakCard extends StatelessWidget {
  final AsyncValue<int> streakAsync;
  const _StreakCard({required this.streakAsync});

  @override
  Widget build(BuildContext context) {
    final streak = streakAsync.valueOrNull ?? 0;
    final color = streak >= 7
        ? Colors.orange
        : streak >= 3
            ? AppTheme.focusColor
            : Theme.of(context).colorScheme.outlineVariant;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(streak >= 7 ? '🔥' : streak >= 3 ? '✨' : '💤',
                  style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 4),
              Text(
                '$streak',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Day streak',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            streak == 0
                ? 'Log all 3 today!'
                : streak == 1
                    ? 'Keep it going!'
                    : streak >= 7
                        ? 'You\'re on fire!'
                        : '$streak days strong',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

// ─── Sleep Goal Card ──────────────────────────────────────────────────────────

class _SleepGoalCard extends StatelessWidget {
  final AsyncValue<double?> lastNightAsync;
  final double goal;
  const _SleepGoalCard({required this.lastNightAsync, required this.goal});

  @override
  Widget build(BuildContext context) {
    final hours = lastNightAsync.valueOrNull;
    final achieved = hours != null && hours >= goal;
    final progress = hours != null ? (hours / goal).clamp(0.0, 1.0) : 0.0;
    final color = achieved
        ? Colors.green
        : hours != null
            ? AppTheme.sleepColor
            : Theme.of(context).colorScheme.outlineVariant;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(achieved ? '🌙' : '😴',
                  style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 4),
              Text(
                hours != null ? '${hours.toStringAsFixed(1)}h' : '—',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            achieved
                ? 'Goal hit! ✓'
                : hours != null
                    ? '${(goal - hours).toStringAsFixed(1)}h to goal'
                    : 'Goal: ${goal.toStringAsFixed(1)}h',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

// ─── Weekly Summary Card ──────────────────────────────────────────────────────

class _WeeklySummaryCard extends StatelessWidget {
  final AsyncValue<WeeklySummary> summaryAsync;
  const _WeeklySummaryCard({required this.summaryAsync});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('This Week',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text('Last 7 days',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                        )),
              ],
            ),
            const SizedBox(height: 12),
            summaryAsync.when(
              loading: () => const Center(
                  child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              )),
              error: (_, __) => const Text('Could not load summary'),
              data: (summary) => Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryMetric(
                          icon: Icons.bedtime_rounded,
                          color: AppTheme.sleepColor,
                          label: 'Avg Sleep',
                          value: summary.avgSleep > 0
                              ? '${summary.avgSleep.toStringAsFixed(1)}h'
                              : '—',
                          delta: summary.sleepVsLastWeek,
                          deltaUnit: 'h',
                          higherIsBetter: true,
                        ),
                      ),
                      Expanded(
                        child: _SummaryMetric(
                          icon: Icons.favorite_rounded,
                          color: AppTheme.stressColor,
                          label: 'Avg Stress',
                          value: summary.avgStress > 0
                              ? '${summary.avgStress.toStringAsFixed(1)}/10'
                              : '—',
                          delta: summary.stressVsLastWeek,
                          deltaUnit: '',
                          higherIsBetter: false,
                        ),
                      ),
                      Expanded(
                        child: _SummaryMetric(
                          icon: Icons.auto_stories_rounded,
                          color: AppTheme.journalColor,
                          label: 'Mood',
                          value: summary.avgMood > 0
                              ? _moodLabel(summary.avgMood)
                              : '—',
                          delta: null,
                          deltaUnit: '',
                          higherIsBetter: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today_rounded,
                            size: 14,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant),
                        const SizedBox(width: 6),
                        Text(
                          'Logged ${summary.daysLogged}/7 days this week',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _moodLabel(double avg) {
    const labels = ['Very Low', 'Low', 'Neutral', 'Good', 'Great'];
    return labels[avg.round().clamp(0, 4)];
  }
}

class _SummaryMetric extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final double? delta;
  final String deltaUnit;
  final bool higherIsBetter;

  const _SummaryMetric({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.delta,
    required this.deltaUnit,
    required this.higherIsBetter,
  });

  @override
  Widget build(BuildContext context) {
    final d = delta;
    final improved = d == null
        ? null
        : higherIsBetter
            ? d > 0.1
            : d < -0.1;
    final worsened = d == null
        ? null
        : higherIsBetter
            ? d < -0.1
            : d > 0.1;

    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 4),
        Text(value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                )),
        Text(label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
        if (d != null && d.abs() > 0.1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                improved == true
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 10,
                color: improved == true ? Colors.green : Colors.red,
              ),
              Text(
                '${d.abs().toStringAsFixed(1)}$deltaUnit',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: improved == true
                      ? Colors.green
                      : worsened == true
                          ? Colors.red
                          : Colors.grey,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

// ─── Daily Progress Badge ─────────────────────────────────────────────────────

class _DailyProgressBadge extends StatelessWidget {
  final int doneCount;
  const _DailyProgressBadge({required this.doneCount});

  @override
  Widget build(BuildContext context) {
    final color = doneCount == 3
        ? Colors.green
        : doneCount > 0
            ? AppTheme.focusColor
            : Theme.of(context).colorScheme.outlineVariant;
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                value: doneCount / 3,
                strokeWidth: 4,
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .outlineVariant
                    .withOpacity(0.3),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            Text(
              '$doneCount/3',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text('Today',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
      ],
    );
  }
}

// ─── Pro Upsell Card ──────────────────────────────────────────────────────────

class _ProUpsellCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.paywall),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            AppTheme.analyticsColor.withOpacity(0.12),
            AppTheme.focusColor.withOpacity(0.08),
          ]),
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: AppTheme.analyticsColor.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.analyticsColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.workspace_premium_rounded,
                  color: AppTheme.analyticsColor, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Unlock deeper insights',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.analyticsColor,
                          )),
                  const SizedBox(height: 2),
                  Text(
                    'See how sleep, stress, mood & focus affect each other — with personalised tips.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded,
                color: AppTheme.analyticsColor),
          ],
        ),
      ),
    );
  }
}

// ─── Pro Active Banner ────────────────────────────────────────────────────────

class _ProActiveBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.workspace_premium_rounded,
              color: Colors.green, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Pro active — all insights unlocked',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          GestureDetector(
            onTap: () => context.go(AppRoutes.analytics),
            child: Text(
              'View →',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stat Tile ────────────────────────────────────────────────────────────────

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;
  final VoidCallback? onTap;

  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: color,
                    )),
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: color),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ─── Check-in Tile ────────────────────────────────────────────────────────────

class _CheckInTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final AsyncValue<bool> doneAsync;
  final VoidCallback onTap;

  const _CheckInTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.doneAsync,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final done = doneAsync.valueOrNull ?? false;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              decoration: done ? TextDecoration.lineThrough : null,
              color: done
                  ? Theme.of(context).colorScheme.onSurfaceVariant
                  : null,
            ),
      ),
      trailing: doneAsync.isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(
              done
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: done
                  ? AppTheme.focusColor
                  : Theme.of(context).colorScheme.outlineVariant,
            ),
      onTap: done ? null : onTap,
    );
  }
}