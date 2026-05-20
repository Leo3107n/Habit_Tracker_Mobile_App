import '../../domain/entities/habit_entity.dart';
import '../../core/enums/habit_frequency.dart';

class HabitModel {
  final String id;
  final String title;
  final String description;
  final String categoryId;
  final String colorHex;
  final String iconName;
  final int frequencyIndex;
  final int createdAtMs; // stored as milliseconds since epoch
  final int isArchived;  // SQLite has no bool — 0/1

  const HabitModel({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.colorHex,
    required this.iconName,
    required this.frequencyIndex,
    required this.createdAtMs,
    required this.isArchived,
  });

  // ── SQLite ─────────────────────────────────────────────────────────────────

  factory HabitModel.fromMap(Map<String, dynamic> map) {
    return HabitModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      categoryId: map['category_id'] as String,
      colorHex: map['color_hex'] as String,
      iconName: map['icon_name'] as String,
      frequencyIndex: map['frequency_index'] as int,
      createdAtMs: map['created_at_ms'] as int,
      isArchived: map['is_archived'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category_id': categoryId,
      'color_hex': colorHex,
      'icon_name': iconName,
      'frequency_index': frequencyIndex,
      'created_at_ms': createdAtMs,
      'is_archived': isArchived,
    };
  }

  // ── Domain mapping ─────────────────────────────────────────────────────────

  factory HabitModel.fromEntity(HabitEntity entity) {
    return HabitModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      categoryId: entity.categoryId,
      colorHex: entity.colorHex,
      iconName: entity.iconName,
      frequencyIndex: entity.frequency.index,
      createdAtMs: entity.createdAt.millisecondsSinceEpoch,
      isArchived: entity.isArchived ? 1 : 0,
    );
  }

  HabitEntity toEntity() {
    return HabitEntity(
      id: id,
      title: title,
      description: description,
      categoryId: categoryId,
      colorHex: colorHex,
      iconName: iconName,
      frequency: HabitFrequency.values[frequencyIndex],
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
      isArchived: isArchived == 1,
    );
  }
}
