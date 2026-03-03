import 'package:equatable/equatable.dart';

class SleepEntry extends Equatable {
  final String id;
  final DateTime bedtime;
  final DateTime wakeTime;
  final double qualityScore; // 1.0 – 5.0
  final bool fromHealthKit;
  final DateTime createdAt;

  const SleepEntry({
    required this.id,
    required this.bedtime,
    required this.wakeTime,
    required this.qualityScore,
    required this.fromHealthKit,
    required this.createdAt,
  });

  Duration get duration => wakeTime.difference(bedtime);
  double get durationHours => duration.inMinutes / 60;

  @override
  List<Object?> get props =>
      [id, bedtime, wakeTime, qualityScore, fromHealthKit, createdAt];
}
