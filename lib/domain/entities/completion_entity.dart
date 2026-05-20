import 'package:equatable/equatable.dart';

/// Represents a single completion event for a habit on a given date.
class CompletionEntity extends Equatable {
  final String id;
  final String habitId;
  final DateTime completedAt; // full timestamp
  final String? note;

  const CompletionEntity({
    required this.id,
    required this.habitId,
    required this.completedAt,
    this.note,
  });

  /// Date-only key for grouping: `yyyy-MM-dd`.
  String get dateKey {
    final d = completedAt;
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  CompletionEntity copyWith({
    String? id,
    String? habitId,
    DateTime? completedAt,
    String? note,
  }) {
    return CompletionEntity(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      completedAt: completedAt ?? this.completedAt,
      note: note ?? this.note,
    );
  }

  @override
  List<Object?> get props => [id, habitId, completedAt, note];
}
