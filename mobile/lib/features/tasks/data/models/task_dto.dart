import 'package:mobile/features/projects/data/models/project_dto.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

class TaskDto {
  const TaskDto({
    required this.id,
    required this.title,
    this.projectId,
    this.description,
    this.status = 'todo',
    this.priority = 'medium',
    this.dueDate,
    this.isOverdue = false,
    this.project,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? projectId;
  final String title;
  final String? description;
  final String status;
  final String priority;
  final DateTime? dueDate;
  final bool isOverdue;
  final ProjectDto? project;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory TaskDto.fromJson(Map<String, dynamic> json) {
    return TaskDto(
      id: json['id'] as String? ?? '',
      projectId: json['project_id'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      status: json['status'] as String? ?? 'todo',
      priority: json['priority'] as String? ?? 'medium',
      dueDate: json['due_date'] != null
          ? DateTime.tryParse(json['due_date'].toString())
          : null,
      isOverdue: json['is_overdue'] as bool? ?? false,
      project: json['project'] != null && json['project'] is Map
          ? ProjectDto.fromJson(
              Map<String, dynamic>.from(json['project'] as Map),
            )
          : null,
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
      'title': title,
      if (description != null) 'description': description,
      if (projectId != null) 'project_id': projectId,
      'status': status,
      'priority': priority,
      if (dueDate != null) 'due_date': dueDate!.toIso8601String(),
    };
  }

  Map<String, dynamic> toCacheJson() {
    return {
      'id': id,
      'project_id': projectId,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'due_date': dueDate?.toIso8601String(),
      'is_overdue': isOverdue,
      'project': project?.toCacheJson(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  TaskEntity toEntity({bool isFromCache = false}) {
    return TaskEntity(
      id: id,
      projectId: projectId,
      title: title,
      description: description,
      status: TaskStatus.fromString(status),
      priority: TaskPriority.fromString(priority),
      dueDate: dueDate,
      isOverdue: isOverdue,
      project: project?.toEntity(isFromCache: isFromCache),
      createdAt: createdAt,
      updatedAt: updatedAt,
      isFromCache: isFromCache,
    );
  }
}
