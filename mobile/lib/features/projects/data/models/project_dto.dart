import 'package:mobile/features/projects/domain/entities/project_entity.dart';

class ProjectDto {
  const ProjectDto({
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

  factory ProjectDto.fromJson(Map<String, dynamic> json) {
    return ProjectDto(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      tasksCount: (json['tasks_count'] as num?)?.toInt() ?? 0,
      completedTasksCount:
          (json['completed_tasks_count'] as num?)?.toInt() ?? 0,
      completionPercentage:
          (json['completion_percentage'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (description != null) 'description': description,
    };
  }

  Map<String, dynamic> toCacheJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'tasks_count': tasksCount,
      'completed_tasks_count': completedTasksCount,
      'completion_percentage': completionPercentage,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  ProjectEntity toEntity({bool isFromCache = false}) {
    return ProjectEntity(
      id: id,
      name: name,
      description: description,
      tasksCount: tasksCount,
      completedTasksCount: completedTasksCount,
      completionPercentage: completionPercentage,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isFromCache: isFromCache,
    );
  }
}
