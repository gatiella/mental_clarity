import 'package:equatable/equatable.dart';

class FocusSession extends Equatable {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final int plannedMinutes;
  final bool completed;
  final String? tag; // e.g., "Deep Work", "Reading"
  final DateTime createdAt;

  const FocusSession({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.plannedMinutes,
    required this.completed,
    this.tag,
    required this.createdAt,
  });

  int get actualMinutes => endTime.difference(startTime).inMinutes;

  @override
  List<Object?> get props =>
      [id, startTime, endTime, plannedMinutes, completed, tag, createdAt];
}
