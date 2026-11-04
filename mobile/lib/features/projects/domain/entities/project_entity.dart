import 'package:equatable/equatable.dart';

/// Domain entity representing a user project.
class ProjectEntity extends Equatable {
  const ProjectEntity({
    required this.id,
    required this.name,
    this.description,
    this.tasksCount = 0,
    this.completedTasksCount = 0,
    this.completionPercentage = 0.0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String? description;
  final int tasksCount;
  final int completedTasksCount;
  final double completionPercentage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    tasksCount,
    completedTasksCount,
    completionPercentage,
    createdAt,
    updatedAt,
  ];
}
