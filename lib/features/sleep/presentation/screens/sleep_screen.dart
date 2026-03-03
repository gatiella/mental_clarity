import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../providers/sleep_provider.dart';
import '../widgets/sleep_summary_card.dart';
import '../widgets/sleep_chart_card.dart';

class SleepScreen extends ConsumerWidget {
  const SleepScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avgAsync = ref.watch(weeklyAverageSleepProvider);
    final entriesAsync = ref.watch(recentSleepEntriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AppRoutes.sleepLog),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(recentSleepEntriesProvider);
          ref.invalidate(weeklyAverageSleepProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Weekly average tile
            avgAsync.when(
              data: (avg) => SleepSummaryCard(averageHours: avg),
              loading: () => const _LoadingCard(height: 120),
              error: (e, _) => _ErrorCard(message: e.toString()),
            ),
            const SizedBox(height: 16),

            // 7-day bar chart
            entriesAsync.when(
              data: (entries) => SleepChartCard(entries: entries),
              loading: () => const _LoadingCard(height: 220),
              error: (e, _) => _ErrorCard(message: e.toString()),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  final double height;
  const _LoadingCard({required this.height});

  @override
  Widget build(BuildContext context) => Card(
        child: SizedBox(
          height: height,
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
}

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
      );
}
