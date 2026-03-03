import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/database_service.dart';
import '../../../../core/utils/correlation_engine.dart';
import '../../domain/entities/insight.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../datasources/analytics_local_datasource.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final AnalyticsLocalDatasource localDatasource;
  AnalyticsRepositoryImpl({required this.localDatasource});

  AppDatabase get _db => DatabaseService.instance;
  static const int _correlationMin = 5;

  @override
  Future<Either<Failure, List<Insight>>> getInsights() async {
    try {
      return Right(await localDatasource.getInsights());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Insight?>> getInsightById(String id) async {
    try {
      final list = await localDatasource.getInsights();
      final match = list.where((i) => i.id == id).toList();
      return Right(match.isEmpty ? null : match.first);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> refreshInsights() async {
    try {
      await localDatasource.clearInsights();

      final now  = DateTime.now();
      final from = now.subtract(const Duration(days: 30));

      final sleepRows = await (_db.select(_db.sleepEntries)
            ..where((t) => t.bedtime.isBetweenValues(from, now)))
          .get();
      final stressRows = await (_db.select(_db.stressEntries)
            ..where((t) => t.date.isBetweenValues(from, now)))
          .get();
      final focusRows = await (_db.select(_db.focusSessions)
            ..where((t) => t.startTime.isBetweenValues(from, now)))
          .get();
      final journalRows = await (_db.select(_db.journalEntries)
            ..where((t) => t.date.isBetweenValues(from, now)))
          .get();

      final insights   = <Insight>[];
      final sleepByDay = _sleepHoursByDay(sleepRows);
      final stressByDay = _valueByDay(
          stressRows.map((r) => MapEntry(r.date, r.level.toDouble())));
      final moodByDay = _valueByDay(
          journalRows.map((r) => MapEntry(r.date, r.moodIndex.toDouble())));
      final focusByDay = <String, double>{};
      for (final f in focusRows) {
        final k = _dayKey(f.startTime);
        focusByDay[k] = (focusByDay[k] ?? 0) + 1;
      }

      final moodLabels = ['Very Low', 'Low', 'Neutral', 'Good', 'Great'];

      // ══════════════════════════════════════════════════════════════════════
      // FREE INSIGHTS — available from day 1
      // ══════════════════════════════════════════════════════════════════════

      if (sleepRows.isNotEmpty) {
        final avg = sleepRows
                .map((r) => r.wakeTime.difference(r.bedtime).inMinutes / 60.0)
                .reduce((a, b) => a + b) /
            sleepRows.length;
        final best = sleepRows
            .map((r) => r.wakeTime.difference(r.bedtime).inMinutes / 60.0)
            .reduce((a, b) => a > b ? a : b);
        insights.add(Insight(
          id: const Uuid().v4(),
          category: InsightCategory.sleepProductivity,
          headline: 'Your average sleep: ${avg.toStringAsFixed(1)} hours',
          detail:
              'Based on ${sleepRows.length} night${sleepRows.length == 1 ? '' : 's'} logged. '
              'Your best night was ${best.toStringAsFixed(1)} hours. '
              '${avg >= 7 ? 'You\'re hitting the recommended 7-8 hours. Keep it up!' : 'Most adults need 7-9 hours. Try an earlier bedtime.'}',
          correlation: (avg / 9).clamp(0.0, 1.0),
          calculatedAt: now,
          isPro: false,
        ));
      }

      if (stressRows.isNotEmpty) {
        final avg = stressRows.map((r) => r.level).reduce((a, b) => a + b) /
            stressRows.length;
        final high = stressRows.where((r) => r.level >= 7).length;
        final label = avg >= 7 ? 'high' : avg >= 4 ? 'moderate' : 'low';
        insights.add(Insight(
          id: const Uuid().v4(),
          category: InsightCategory.stressSleep,
          headline: 'Your average stress this month is $label',
          detail:
              'Based on ${stressRows.length} check-in${stressRows.length == 1 ? '' : 's'}. '
              '30-day average: ${avg.toStringAsFixed(1)}/10. '
              '${high > 0 ? 'You had $high high-stress day${high == 1 ? '' : 's'} (7+/10). ' : ''}'
              '${avg >= 7 ? 'Consider a short daily breathing exercise.' : avg >= 4 ? 'Keep logging to spot patterns.' : 'Great stress management!'}',
          correlation: avg / 10,
          calculatedAt: now,
          isPro: false,
        ));
      }

      if (journalRows.isNotEmpty) {
        final avgMood = journalRows
                .map((r) => r.moodIndex.toDouble())
                .reduce((a, b) => a + b) /
            journalRows.length;
        final moodLabel = moodLabels[avgMood.round().clamp(0, 4)];
        final lowDays = journalRows.where((r) => r.moodIndex <= 1).length;
        insights.add(Insight(
          id: const Uuid().v4(),
          category: InsightCategory.moodSleep,
          headline: 'Your average mood this month: $moodLabel',
          detail:
              'Based on ${journalRows.length} journal entr${journalRows.length == 1 ? 'y' : 'ies'}. '
              '${lowDays > 0 ? 'You had $lowDays low-mood day${lowDays == 1 ? '' : 's'} this month. ' : ''}'
              'Keep logging daily — patterns between mood, sleep and stress become clear over time.',
          correlation: avgMood / 4,
          calculatedAt: now,
          isPro: false,
        ));
      }

      if (focusRows.isNotEmpty) {
        final totalSessions = focusRows.length;
        final totalMins = focusRows
            .map((r) => r.endTime.difference(r.startTime).inMinutes)
            .reduce((a, b) => a + b);
        insights.add(Insight(
          id: const Uuid().v4(),
          category: InsightCategory.focusMood,
          headline:
              '$totalSessions focus session${totalSessions == 1 ? '' : 's'} completed this month',
          detail:
              'You\'ve focused for $totalMins minutes — ${(totalMins / 60).toStringAsFixed(1)} hours '
              'of deep work this month. '
              '${totalSessions >= 20 ? 'Excellent consistency!' : 'Try to hit at least 1 session per day for best results.'}',
          correlation: (totalSessions / 30).clamp(0.0, 1.0),
          calculatedAt: now,
          isPro: false,
        ));
      }

      // ══════════════════════════════════════════════════════════════════════
      // PRO INSIGHTS — always added so free users can see what they're missing.
      // If enough data exists, show real calculated detail.
      // If not enough data yet, show a compelling teaser with locked detail.
      // ══════════════════════════════════════════════════════════════════════

      // ── Sleep vs Stress ──────────────────────────────────────────────────
      {
        final hasSufficientData = sleepRows.length >= _correlationMin &&
            stressRows.length >= _correlationMin;
        double r = 0;
        String headline =
            'Does your sleep affect how stressed you feel next day?';
        String detail =
            'Keep logging sleep and stress check-ins to unlock this insight. '
            'We need ${_correlationMin - sleepRows.length.clamp(0, _correlationMin)} more sleep nights '
            'and ${_correlationMin - stressRows.length.clamp(0, _correlationMin)} more stress check-ins.';

        if (hasSufficientData) {
          final paired = _pair(sleepByDay, stressByDay);
          if (paired.length >= _correlationMin) {
            final calc = CorrelationEngine.pearson(
              paired.map((p) => p[0]).toList(),
              paired.map((p) => p[1]).toList(),
            );
            if (calc != null && calc.abs() >= 0.3) {
              r = calc;
              final stressLow = _avgMetricOnLow(sleepByDay, stressByDay, threshold: 6.0);
              final stressHigh = _avgMetricOnHigh(sleepByDay, stressByDay, threshold: 7.0);
              headline = calc < 0
                  ? 'More sleep = less stress for you'
                  : 'High stress is cutting your sleep short';
              detail = calc < 0
                  ? 'When you sleep under 6 hours your average stress is '
                    '${stressLow.toStringAsFixed(1)}/10, vs '
                    '${stressHigh.toStringAsFixed(1)}/10 after 7+ hours. '
                    'Try a "wind down" alarm 30 minutes before your target sleep time.'
                  : 'On high-stress days (7+/10) your sleep averages '
                    '${stressLow.toStringAsFixed(1)} hours vs your calm-day '
                    'average of ${stressHigh.toStringAsFixed(1)} hours. '
                    'Try a 10-minute journal session before bed on stressful nights.';
            } else if (calc != null) {
              headline = 'Sleep and stress are not strongly linked for you';
              detail =
                  'Your data shows no strong pattern between sleep duration and stress. '
                  'Your stress levels may be driven by other factors worth exploring.';
            }
          }
        }
        insights.add(Insight(
          id: const Uuid().v4(),
          category: InsightCategory.stressSleep,
          headline: headline,
          detail: detail,
          correlation: r.abs().clamp(0.0, 1.0),
          calculatedAt: now,
          isPro: true,
        ));
      }

      // ── Sleep vs Mood ────────────────────────────────────────────────────
      {
        final hasSufficientData = sleepRows.length >= _correlationMin &&
            journalRows.length >= _correlationMin;
        double r = 0;
        String headline = 'How does your sleep affect your mood?';
        String detail =
            'Log sleep and journal entries to unlock this insight. '
            'We need ${_correlationMin - sleepRows.length.clamp(0, _correlationMin)} more sleep nights '
            'and ${_correlationMin - journalRows.length.clamp(0, _correlationMin)} more journal entries.';

        if (hasSufficientData) {
          final paired = _pair(sleepByDay, moodByDay);
          if (paired.length >= _correlationMin) {
            final calc = CorrelationEngine.pearson(
              paired.map((p) => p[0]).toList(),
              paired.map((p) => p[1]).toList(),
            );
            if (calc != null && calc.abs() >= 0.3) {
              r = calc;
              final moodGood = _avgMetricOnHigh(sleepByDay, moodByDay, threshold: 7.0);
              final moodPoor = _avgMetricOnLow(sleepByDay, moodByDay, threshold: 6.0);
              headline = 'Your mood is better on days after longer sleep';
              detail =
                  'After 7+ hours your mood is typically "${moodLabels[moodGood.round().clamp(0, 4)]}" '
                  '— vs "${moodLabels[moodPoor.round().clamp(0, 4)]}" after under 6 hours. '
                  'Even one extra hour shifts your emotional baseline for the whole next day. '
                  'Try going to bed 45 minutes earlier three nights this week.';
            } else if (calc != null) {
              headline = 'Sleep duration doesn\'t strongly affect your mood';
              detail =
                  'Your mood stays fairly consistent regardless of sleep hours. '
                  'Other factors like stress or activity levels may have more influence on how you feel.';
            }
          }
        }
        insights.add(Insight(
          id: const Uuid().v4(),
          category: InsightCategory.moodSleep,
          headline: headline,
          detail: detail,
          correlation: r.abs().clamp(0.0, 1.0),
          calculatedAt: now,
          isPro: true,
        ));
      }

      // ── Focus vs Mood ────────────────────────────────────────────────────
      {
        final hasSufficientData = focusRows.length >= _correlationMin &&
            journalRows.length >= _correlationMin;
        double r = 0;
        String headline = 'Does completing focus sessions improve your mood?';
        String detail =
            'Log focus sessions and journal entries to unlock this insight. '
            'We need ${_correlationMin - focusRows.length.clamp(0, _correlationMin)} more focus sessions '
            'and ${_correlationMin - journalRows.length.clamp(0, _correlationMin)} more journal entries.';

        if (hasSufficientData) {
          final paired = _pair(focusByDay, moodByDay);
          if (paired.length >= _correlationMin) {
            final calc = CorrelationEngine.pearson(
              paired.map((p) => p[0]).toList(),
              paired.map((p) => p[1]).toList(),
            );
            if (calc != null && calc.abs() >= 0.3) {
              r = calc;
              headline = calc > 0
                  ? 'Getting things done lifts your mood'
                  : 'Low-focus days are dragging your mood down';
              detail = calc > 0
                  ? 'Your data shows a clear link between completing focus sessions '
                    'and reporting better mood later that day. Even 1–2 sessions '
                    'appears to shift your mood score upward. On low days, start '
                    'with just one 25-minute session on something small.'
                  : 'On days with fewer focus sessions your mood dips noticeably. '
                    'Protecting even one focus block tends to break the cycle — '
                    'try scheduling your first session before 10 AM.';
            } else if (calc != null) {
              headline = 'Focus sessions don\'t strongly affect your mood';
              detail =
                  'Interestingly, your mood doesn\'t seem to shift much based on '
                  'how many focus sessions you complete. Your emotional state may '
                  'be influenced more by sleep or stress levels.';
            }
          }
        }
        insights.add(Insight(
          id: const Uuid().v4(),
          category: InsightCategory.focusMood,
          headline: headline,
          detail: detail,
          correlation: r.abs().clamp(0.0, 1.0),
          calculatedAt: now,
          isPro: true,
        ));
      }

      // ── Stress vs Focus ──────────────────────────────────────────────────
      {
        final hasSufficientData = stressRows.length >= _correlationMin &&
            focusRows.length >= _correlationMin;
        double r = 0;
        String headline = 'Does stress reduce your ability to focus?';
        String detail =
            'Log stress and focus sessions to unlock this insight. '
            'We need ${_correlationMin - stressRows.length.clamp(0, _correlationMin)} more stress check-ins '
            'and ${_correlationMin - focusRows.length.clamp(0, _correlationMin)} more focus sessions.';

        if (hasSufficientData) {
          final paired = _pair(stressByDay, focusByDay);
          if (paired.length >= _correlationMin) {
            final calc = CorrelationEngine.pearson(
              paired.map((p) => p[0]).toList(),
              paired.map((p) => p[1]).toList(),
            );
            if (calc != null && calc.abs() >= 0.3) {
              r = calc;
              final focusHighStress = _avgMetricOnHigh(stressByDay, focusByDay, threshold: 7.0);
              final focusLowStress  = _avgMetricOnLow(stressByDay, focusByDay, threshold: 4.0);
              headline = calc < 0
                  ? 'High stress is killing your focus'
                  : 'You focus well even under pressure';
              detail = calc < 0
                  ? 'On high-stress days (7+/10) you average '
                    '${focusHighStress.toStringAsFixed(1)} focus sessions, vs '
                    '${focusLowStress.toStringAsFixed(1)} on calm days. '
                    'Try a 5-minute breathing exercise before your first focus block on tense days.'
                  : 'Your focus sessions stay consistent even when stress is high — '
                    '${focusHighStress.toStringAsFixed(1)} sessions on stressed days vs '
                    '${focusLowStress.toStringAsFixed(1)} on calm days. '
                    'Your ability to compartmentalise is a real strength.';
            } else if (calc != null) {
              headline = 'Your focus stays consistent regardless of stress';
              detail =
                  'Stress doesn\'t appear to significantly impact how many focus '
                  'sessions you complete. You seem to maintain good focus habits '
                  'even on difficult days.';
            }
          }
        }
        insights.add(Insight(
          id: const Uuid().v4(),
          category: InsightCategory.focusMood,
          headline: headline,
          detail: detail,
          correlation: r.abs().clamp(0.0, 1.0),
          calculatedAt: now,
          isPro: true,
        ));
      }

      // ── Stress vs Mood ───────────────────────────────────────────────────
      {
        final hasSufficientData = stressRows.length >= _correlationMin &&
            journalRows.length >= _correlationMin;
        double r = 0;
        String headline = 'How much does stress impact your mood?';
        String detail =
            'Log stress and journal entries to unlock this insight. '
            'We need ${_correlationMin - stressRows.length.clamp(0, _correlationMin)} more stress check-ins '
            'and ${_correlationMin - journalRows.length.clamp(0, _correlationMin)} more journal entries.';

        if (hasSufficientData) {
          final paired = _pair(stressByDay, moodByDay);
          if (paired.length >= _correlationMin) {
            final calc = CorrelationEngine.pearson(
              paired.map((p) => p[0]).toList(),
              paired.map((p) => p[1]).toList(),
            );
            if (calc != null && calc.abs() >= 0.3) {
              r = calc;
              final moodHighStress = _avgMetricOnHigh(stressByDay, moodByDay, threshold: 7.0);
              final moodLowStress  = _avgMetricOnLow(stressByDay, moodByDay, threshold: 4.0);
              headline = calc < 0
                  ? 'Stress is your biggest mood drain'
                  : 'Your mood stays resilient under stress';
              detail = calc < 0
                  ? 'On high-stress days your mood averages '
                    '"${moodLabels[moodHighStress.round().clamp(0, 4)]}", vs '
                    '"${moodLabels[moodLowStress.round().clamp(0, 4)]}" on calmer days. '
                    'Try identifying your #1 stress source each morning and making a small plan to address it.'
                  : 'Your mood holds up well even on stressful days — averaging '
                    '"${moodLabels[moodHighStress.round().clamp(0, 4)]}" regardless of stress level. '
                    'Keep your current coping strategies in place.';
            } else if (calc != null) {
              headline = 'Stress and mood are not strongly linked for you';
              detail =
                  'Your mood doesn\'t seem to drop significantly on high-stress days. '
                  'You appear to have good emotional resilience. Sleep quality may '
                  'be a stronger mood driver for you than stress.';
            }
          }
        }
        insights.add(Insight(
          id: const Uuid().v4(),
          category: InsightCategory.moodSleep,
          headline: headline,
          detail: detail,
          correlation: r.abs().clamp(0.0, 1.0),
          calculatedAt: now,
          isPro: true,
        ));
      }

      // ── Sleep consistency ────────────────────────────────────────────────
      {
        final hasSufficientData = sleepRows.length >= _correlationMin;
        String headline = 'Is your sleep schedule consistent?';
        String detail =
            'Log ${_correlationMin - sleepRows.length.clamp(0, _correlationMin)} more nights '
            'of sleep to unlock your bedtime consistency score.';
        double correlation = 0.5;

        if (hasSufficientData) {
          final bedtimeHours = sleepRows
              .map((r) => r.bedtime.hour + r.bedtime.minute / 60.0)
              .toList();
          final avg =
              bedtimeHours.reduce((a, b) => a + b) / bedtimeHours.length;
          final variance = bedtimeHours
                  .map((h) => (h - avg) * (h - avg))
                  .reduce((a, b) => a + b) /
              bedtimeHours.length;
          final isConsistent = variance < 1.0;
          correlation = isConsistent ? 0.8 : 0.4;
          headline = isConsistent
              ? 'Your sleep schedule is very consistent ✓'
              : 'Your bedtime varies a lot — this affects sleep quality';
          detail = isConsistent
              ? 'Your bedtime varies by less than an hour across the last 30 days. '
                'A consistent schedule regulates your circadian rhythm, making it '
                'easier to fall asleep and wake up refreshed. Keep it up!'
              : 'Your bedtime shifts by over an hour from night to night. '
                'This "social jet lag" reduces deep sleep quality even when total '
                'hours look fine. Try anchoring your bedtime within a 30-minute '
                'window — even on weekends.';
        }
        insights.add(Insight(
          id: const Uuid().v4(),
          category: InsightCategory.sleepProductivity,
          headline: headline,
          detail: detail,
          correlation: correlation,
          calculatedAt: now,
          isPro: true,
        ));
      }

      for (final insight in insights) {
        await localDatasource.saveInsight(insight);
      }
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  String _dayKey(DateTime dt) => '${dt.year}-${dt.month}-${dt.day}';

  Map<String, double> _sleepHoursByDay(List<DbSleepEntry> rows) => {
        for (final r in rows)
          _dayKey(r.bedtime):
              r.wakeTime.difference(r.bedtime).inMinutes / 60.0,
      };

  Map<String, double> _valueByDay(
      Iterable<MapEntry<DateTime, double>> entries) {
    final map = <String, double>{};
    for (final e in entries) map[_dayKey(e.key)] = e.value;
    return map;
  }

  List<List<double>> _pair(Map<String, double> a, Map<String, double> b) {
    final result = <List<double>>[];
    for (final k in a.keys) {
      if (b.containsKey(k)) result.add([a[k]!, b[k]!]);
    }
    return result;
  }

  double _avgMetricOnLow(
    Map<String, double> primary,
    Map<String, double> metric, {
    required double threshold,
  }) {
    final values = <double>[];
    for (final k in primary.keys) {
      if (primary[k]! < threshold && metric.containsKey(k)) {
        values.add(metric[k]!);
      }
    }
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  double _avgMetricOnHigh(
    Map<String, double> primary,
    Map<String, double> metric, {
    required double threshold,
  }) {
    final values = <double>[];
    for (final k in primary.keys) {
      if (primary[k]! >= threshold && metric.containsKey(k)) {
        values.add(metric[k]!);
      }
    }
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }

}