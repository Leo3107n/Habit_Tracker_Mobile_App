import 'package:equatable/equatable.dart';
import '../../core/enums/habit_frequency.dart';

class HabitEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String categoryId;
  final String colorHex;
  final String iconName;
  final HabitFrequency frequency;
  final DateTime createdAt;
  final bool isArchived;

  const HabitEntity({
    required this.id,
    required this.title,
    this.description = '',
    required this.categoryId,
    required this.colorHex,
    required this.iconName,
    required this.frequency,
    required this.createdAt,
    this.isArchived = false,
  });

  @override
  List<Object?> get props => [
    id, title, description, categoryId, colorHex, iconName, frequency, createdAt, isArchived
  ];
}