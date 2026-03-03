import 'package:equatable/equatable.dart';

enum InsightCategory { sleepProductivity, stressSleep, moodSleep, focusMood }

class Insight extends Equatable {
  final String id;
  final InsightCategory category;
  final String headline;
  final String detail;
  final double correlation;
  final DateTime calculatedAt;
  final bool isPro;

  const Insight({
    required this.id,
    required this.category,
    required this.headline,
    required this.detail,
    required this.correlation,
    required this.calculatedAt,
    required this.isPro,
  });

  @override
  List<Object?> get props =>
      [id, category, headline, detail, correlation, calculatedAt, isPro];
}
