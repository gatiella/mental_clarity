import 'package:equatable/equatable.dart';

enum MoodEmoji { terrible, bad, neutral, good, great }

extension MoodEmojiExt on MoodEmoji {
  String get emoji => ['😞', '😕', '😐', '😊', '😄'][index];
  String get label => ['Terrible', 'Bad', 'Neutral', 'Good', 'Great'][index];
  int get score => index + 1; // 1–5
}

class JournalEntry extends Equatable {
  final String id;
  final DateTime date;
  final MoodEmoji mood;
  final String? body;
  final List<String> tags; // e.g., ['work', 'family']
  final DateTime createdAt;

  const JournalEntry({
    required this.id,
    required this.date,
    required this.mood,
    this.body,
    required this.tags,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, date, mood, body, tags, createdAt];
}
