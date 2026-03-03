import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../subscription/presentation/providers/subscription_provider.dart';
import '../../domain/entities/insight.dart';
import '../providers/analytics_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(insightsProvider);
    final isPro = ref.watch(isProProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Recalculate',
            onPressed: () async {
              final repo = ref.read(analyticsRepositoryProvider);
              await repo.refreshInsights();
              ref.invalidate(insightsProvider);
            },
          ),
        ],
      ),
      body: insightsAsync.when(
        data: (insights) => insights.isEmpty
            ? const _EmptyInsights()
            : RefreshIndicator(
                onRefresh: () async {
                  final repo = ref.read(analyticsRepositoryProvider);
                  await repo.refreshInsights();
                  ref.invalidate(insightsProvider);
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // ── Header ──────────────────────────────────────────────
                    Text('Your Insights',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      'Based on the last 30 days of your data',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),

                    // ── Pro/Free summary bar ─────────────────────────────────
                    _InsightSummaryBar(insights: insights, isPro: isPro),
                    const SizedBox(height: 16),

                    // ── Upgrade banner (free users only) ────────────────────
                    if (!isPro) ...[
                      _UpgradeBanner(
                        lockedCount: insights.where((i) => i.isPro).length,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // ── Insight cards ────────────────────────────────────────
                    ...insights.map((i) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InsightCard(insight: i, isPro: isPro),
                        )),
                  ],
                ),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 8),
              Text('$e'),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Insight Summary Bar ──────────────────────────────────────────────────────

class _InsightSummaryBar extends StatelessWidget {
  final List<Insight> insights;
  final bool isPro;
  const _InsightSummaryBar({required this.insights, required this.isPro});

  @override
  Widget build(BuildContext context) {
    final freeCount   = insights.where((i) => !i.isPro).length;
    final proCount    = insights.where((i) => i.isPro).length;
    final unlockedPro = isPro ? proCount : 0;
    final lockedPro   = isPro ? 0 : proCount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _SummaryChip(
            count: freeCount,
            label: 'Free',
            color: AppTheme.focusColor,
            icon: Icons.lock_open_rounded,
          ),
          Container(width: 1, height: 32,
              color: Theme.of(context).colorScheme.outlineVariant),
          _SummaryChip(
            count: unlockedPro,
            label: 'Pro Unlocked',
            color: AppTheme.analyticsColor,
            icon: Icons.workspace_premium_rounded,
          ),
          Container(width: 1, height: 32,
              color: Theme.of(context).colorScheme.outlineVariant),
          _SummaryChip(
            count: lockedPro,
            label: 'Pro Locked',
            color: Colors.grey,
            icon: Icons.lock_rounded,
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final IconData icon;
  const _SummaryChip({
    required this.count,
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
            ),
          ],
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

// ─── Upgrade Banner ───────────────────────────────────────────────────────────

class _UpgradeBanner extends StatelessWidget {
  final int lockedCount;
  const _UpgradeBanner({required this.lockedCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.analyticsColor.withOpacity(0.15),
            AppTheme.focusColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.analyticsColor.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_rounded,
                  color: AppTheme.analyticsColor, size: 20),
              const SizedBox(width: 8),
              Text(
                '$lockedCount insights locked',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.analyticsColor,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Upgrade to Pro to unlock detailed breakdowns with personalised recommendations.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => context.push(AppRoutes.paywall),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.analyticsColor,
              ),
              child: const Text('Upgrade to Pro',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyInsights extends StatelessWidget {
  const _EmptyInsights();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.insights_outlined,
                size: 72, color: AppTheme.analyticsColor.withOpacity(0.4)),
            const SizedBox(height: 16),
            Text('No insights yet',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            const _RequirementRow(
              icon: Icons.bedtime_rounded,
              color: AppTheme.sleepColor,
              label: '5+ nights of sleep logged',
            ),
            const SizedBox(height: 6),
            const _RequirementRow(
              icon: Icons.favorite_rounded,
              color: AppTheme.stressColor,
              label: '5+ stress check-ins',
            ),
            const SizedBox(height: 6),
            const _RequirementRow(
              icon: Icons.auto_stories_rounded,
              color: AppTheme.journalColor,
              label: '5+ journal entries',
            ),
            const SizedBox(height: 16),
            Text(
              'Keep logging daily and insights will appear automatically.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  const _RequirementRow({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

// ─── Insight Card ─────────────────────────────────────────────────────────────

class InsightCard extends StatelessWidget {
  final Insight insight;
  final bool isPro;
  const InsightCard({super.key, required this.insight, required this.isPro});

  @override
  Widget build(BuildContext context) {
    final color    = _categoryColor(insight.category);
    final icon     = _categoryIcon(insight.category);
    final isLocked = insight.isPro && !isPro;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.12),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    insight.headline,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                // ── Pro / Free badge ────────────────────────────────────
                _TierBadge(isPro: insight.isPro, isLocked: isLocked),
              ],
            ),
            const SizedBox(height: 12),
            _CorrelationBar(r: insight.correlation, color: color),
            const SizedBox(height: 12),
            if (isLocked)
              _ProDetailLocked(color: color)
            else
              Text(
                insight.detail,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
          ],
        ),
      ),
    );
  }

  Color _categoryColor(InsightCategory c) {
    switch (c) {
      case InsightCategory.sleepProductivity: return AppTheme.focusColor;
      case InsightCategory.stressSleep:       return AppTheme.stressColor;
      case InsightCategory.moodSleep:         return AppTheme.journalColor;
      case InsightCategory.focusMood:         return AppTheme.analyticsColor;
    }
  }

  IconData _categoryIcon(InsightCategory c) {
    switch (c) {
      case InsightCategory.sleepProductivity: return Icons.bedtime_rounded;
      case InsightCategory.stressSleep:       return Icons.favorite_rounded;
      case InsightCategory.moodSleep:         return Icons.mood_rounded;
      case InsightCategory.focusMood:         return Icons.timer_rounded;
    }
  }
}

// ─── Tier Badge ───────────────────────────────────────────────────────────────

class _TierBadge extends StatelessWidget {
  final bool isPro;
  final bool isLocked;
  const _TierBadge({required this.isPro, required this.isLocked});

  @override
  Widget build(BuildContext context) {
    if (!isPro) {
      // Free insight
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppTheme.focusColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_open_rounded, size: 10, color: AppTheme.focusColor),
            const SizedBox(width: 3),
            Text('Free',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.focusColor,
                      fontWeight: FontWeight.w700,
                    )),
          ],
        ),
      );
    }

    if (isLocked) {
      // Pro insight, user not subscribed
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_rounded, size: 10, color: Colors.grey),
            const SizedBox(width: 3),
            Text('Pro',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.grey,
                      fontWeight: FontWeight.w700,
                    )),
          ],
        ),
      );
    }

    // Pro insight, user is subscribed
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.analyticsColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium_rounded,
              size: 10, color: AppTheme.analyticsColor),
          const SizedBox(width: 3),
          Text('Pro',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.analyticsColor,
                    fontWeight: FontWeight.w700,
                  )),
        ],
      ),
    );
  }
}

// ─── Correlation Bar ──────────────────────────────────────────────────────────

class _CorrelationBar extends StatelessWidget {
  final double r;
  final Color color;
  const _CorrelationBar({required this.r, required this.color});

  @override
  Widget build(BuildContext context) {
    final strength = r.abs();
    final label = strength >= 0.7
        ? 'Strong'
        : strength >= 0.5
            ? 'Moderate'
            : 'Mild';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Correlation strength',
                style: Theme.of(context).textTheme.labelSmall),
            Text('$label · ${(strength * 100).round()}%',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: strength,
            backgroundColor: color.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}

// ─── Pro Detail Locked ────────────────────────────────────────────────────────

class _ProDetailLocked extends StatelessWidget {
  final Color color;
  const _ProDetailLocked({required this.color});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(AppRoutes.paywall),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_rounded, size: 16, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Upgrade to Pro to see the full breakdown',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: color),
          ],
        ),
      ),
    );
  }
}