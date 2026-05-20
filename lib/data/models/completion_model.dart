import '../../domain/entities/completion_entity.dart';

class CompletionModel {
  final String id;
  final String habitId;
  final int completedAtMs; // milliseconds since epoch
  final String? note;

  const CompletionModel({
    required this.id,
    required this.habitId,
    required this.completedAtMs,
    this.note,
  });

  // ── SQLite ─────────────────────────────────────────────────────────────────

  factory CompletionModel.fromMap(Map<String, dynamic> map) {
    return CompletionModel(
      id: map['id'] as String,
      habitId: map['habit_id'] as String,
      completedAtMs: map['completed_at_ms'] as int,
      note: map['note'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habit_id': habitId,
      'completed_at_ms': completedAtMs,
      'note': note,
    };
  }

  // ── Domain mapping ─────────────────────────────────────────────────────────

  factory CompletionModel.fromEntity(CompletionEntity entity) {
    return CompletionModel(
      id: entity.id,
      habitId: entity.habitId,
      completedAtMs: entity.completedAt.millisecondsSinceEpoch,
      note: entity.note,
    );
  }

  CompletionEntity toEntity() {
    return CompletionEntity(
      id: id,
      habitId: habitId,
      completedAt: DateTime.fromMillisecondsSinceEpoch(completedAtMs),
      note: note,
    );
  }
}
