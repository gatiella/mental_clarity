import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mental_clarity_dashboard/features/dashboard/presentation/providers/dashboard_provider.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/services/database_service.dart';
import '../../../../core/services/export_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../subscription/presentation/providers/subscription_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isPro    = ref.watch(isProProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // ── Subscription ──────────────────────────────────────────────────
          const _SectionHeader('Subscription'),
          if (isPro)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.analyticsColor.withOpacity(0.1),
                child: const Icon(Icons.check_circle_rounded,
                    color: AppTheme.analyticsColor),
              ),
              title: const Text('Pro Active'),
              subtitle: const Text('Thank you for your support!'),
              trailing: TextButton(
                onPressed: () => context.push(AppRoutes.paywall),
                child: const Text('Manage'),
              ),
            )
          else
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0x1A8B5CF6),
                child: Icon(Icons.workspace_premium_rounded,
                    color: AppTheme.analyticsColor),
              ),
              title: const Text('Upgrade to Pro'),
              subtitle: const Text('Monthly or yearly · via PayPal'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.paywall),
            ),

          // ── Sleep Goal ────────────────────────────────────────────────────
          const _SectionHeader('Sleep Goal'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Target sleep duration',
                        style: Theme.of(context).textTheme.bodyMedium),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.sleepColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${settings.sleepGoalHours.toStringAsFixed(1)}h',
                        style: const TextStyle(
                          color: AppTheme.sleepColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: settings.sleepGoalHours,
                  min: 5.0,
                  max: 10.0,
                  divisions: 10, // 0.5h steps
                  activeColor: AppTheme.sleepColor,
                  label: '${settings.sleepGoalHours.toStringAsFixed(1)}h',
                  onChanged: (v) async {
                    await notifier.setSleepGoal(
                        (v * 2).round() / 2); // snap to 0.5h
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('5h',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            )),
                    Text(
                      settings.sleepGoalHours >= 7 && settings.sleepGoalHours <= 9
                          ? '✓ Within recommended range'
                          : settings.sleepGoalHours < 7
                              ? '⚠ Below recommended 7-9h'
                              : '⚠ Above recommended 7-9h',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: settings.sleepGoalHours >= 7 &&
                                    settings.sleepGoalHours <= 9
                                ? Colors.green
                                : Colors.orange,
                          ),
                    ),
                    Text('10h',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            )),
                  ],
                ),
              ],
            ),
          ),

          // ── Data Sync ─────────────────────────────────────────────────────
          const _SectionHeader('Data Sync'),
          SwitchListTile(
            secondary: const Icon(Icons.health_and_safety_outlined),
            title: const Text('Sync with Health Connect'),
            subtitle: const Text('Automatically import sleep data'),
            value: settings.healthSyncEnabled,
            onChanged: (v) async {
              await notifier.setHealthSync(v);
              if (v && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        'Health sync enabled. Pull to refresh on Sleep screen to sync.'),
                  ),
                );
              }
            },
          ),

          // ── Notifications ─────────────────────────────────────────────────
          const _SectionHeader('Notifications'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Daily Check-In Reminder'),
            subtitle: const Text('9:00 PM · personalised to your data'),
            value: settings.dailyReminderEnabled,
            onChanged: (v) async {
              if (v) {
                final granted =
                    await NotificationService.instance.requestPermission();
                if (!granted && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Notification permission denied. Enable in system settings.')),
                  );
                  return;
                }
                // Use smart body based on their recent data
                final body = ref.read(smartNotificationBodyProvider).valueOrNull
                    ?? 'Log your sleep, stress, and mood to unlock insights 🌙';
                await NotificationService.instance.scheduleDailyReminder(
                    hour: 21, minute: 0, body: body);
              } else {
                await NotificationService.instance.cancelDailyReminder();
              }
              await notifier.setDailyReminder(v);
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.insights_outlined),
            title: const Text('Weekly Insight Summary'),
            subtitle: const Text('Sunday mornings · your weekly report'),
            value: settings.weeklyInsightEnabled,
            onChanged: (v) async {
              await notifier.setWeeklyInsight(v);
              if (v) {
                // Schedule with real data
                final summary = ref.read(weeklySummaryProvider).valueOrNull;
                if (summary != null) {
                  await NotificationService.instance.scheduleWeeklySummary(
                    avgSleep: summary.avgSleep.toStringAsFixed(1),
                    avgStress: summary.avgStress.toStringAsFixed(1),
                    sessions: summary.focusSessions,
                  );
                }
              } else {
                await NotificationService.instance.cancelWeeklySummary();
              }
            },
          ),

          // ── Data management ───────────────────────────────────────────────
          const _SectionHeader('Data'),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('Export My Data'),
            subtitle: const Text('CSV format, share anywhere'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () async {
              try {
                await ExportService.exportAllDataToCsv();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Export failed: $e')),
                  );
                }
              }
            },
          ),
          ListTile(
            leading: Icon(Icons.delete_outline,
                color: Theme.of(context).colorScheme.error),
            title: Text('Clear All Data',
                style:
                    TextStyle(color: Theme.of(context).colorScheme.error)),
            onTap: () => _confirmClear(context, ref),
          ),

          // ── About ─────────────────────────────────────────────────────────
          const _SectionHeader('About'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About Mental Clarity'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(AppRoutes.about),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(AppRoutes.privacy),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(AppRoutes.terms),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text(
            'This will permanently delete all your sleep, stress, focus, and journal entries. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await DatabaseService.instance.clearAll();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All data cleared.')),
                );
              }
            },
            child: const Text('Clear Everything'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                letterSpacing: 1.2,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
        ),
      );
}