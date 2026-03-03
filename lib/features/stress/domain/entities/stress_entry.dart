import 'package:equatable/equatable.dart';

class StressEntry extends Equatable {
  final String id;
  final DateTime date;
  final int level; // 1–10
  final String? notes;
  final double? hrvMs; // heart-rate variability from wearable
  final DateTime createdAt;

  const StressEntry({
    required this.id,
    required this.date,
    required this.level,
    this.notes,
    this.hrvMs,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, date, level, notes, hrvMs, createdAt];
}
