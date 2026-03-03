import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';

class SleepSummaryCard extends StatelessWidget {
  final double averageHours;
  const SleepSummaryCard({super.key, required this.averageHours});

  @override
  Widget build(BuildContext context) {
    final isOnTarget = averageHours >= AppConstants.sleepTargetHours;
    final color      = isOnTarget ? AppTheme.focusColor : AppTheme.stressColor;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.bedtime_rounded, color: AppTheme.sleepColor, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('7-Day Average',
                      style: Theme.of(context).textTheme.labelMedium),
                  Text(
                    '${averageHours.toStringAsFixed(1)}h',
                    style: Theme.of(context)
                        .textTheme
                        .metricValue
                        .copyWith(color: AppTheme.sleepColor),
                  ),
                ],
              ),
            ),
            Chip(
              label: Text(isOnTarget ? 'On Track' : 'Below Target'),
              backgroundColor: color.withOpacity(0.1),
              labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
              side: BorderSide.none,
            ),
          ],
        ),
      ),
    );
  }
}
