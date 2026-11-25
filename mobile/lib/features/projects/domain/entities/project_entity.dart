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
    this.isFromCache = false,
  });

  final String id;
  final String name;
  final String? description;
  final int tasksCount;
  final int completedTasksCount;
  final double completionPercentage;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isFromCache;

  ProjectEntity copyWith({
    String? id,
    String? name,
    String? description,
    int? tasksCount,
    int? completedTasksCount,
    double? completionPercentage,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFromCache,
  }) {
    return ProjectEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      tasksCount: tasksCount ?? this.tasksCount,
      completedTasksCount: completedTasksCount ?? this.completedTasksCount,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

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
    isFromCache,
  ];
}
