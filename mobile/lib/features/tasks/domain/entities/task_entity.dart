import 'package:equatable/equatable.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';

enum TaskStatus {
  todo('todo', 'To Do'),
  inProgress('in_progress', 'In Progress'),
  completed('completed', 'Completed');

  const TaskStatus(this.value, this.label);
  final String value;
  final String label;

  static TaskStatus fromString(String? val) {
    switch (val) {
      case 'in_progress':
        return TaskStatus.inProgress;
      case 'completed':
        return TaskStatus.completed;
      case 'todo':
      default:
        return TaskStatus.todo;
    }
  }
}

enum TaskPriority {
  low('low', 'Low'),
  medium('medium', 'Medium'),
  high('high', 'High');

  const TaskPriority(this.value, this.label);
  final String value;
  final String label;

  static TaskPriority fromString(String? val) {
    switch (val) {
      case 'high':
        return TaskPriority.high;
      case 'low':
        return TaskPriority.low;
      case 'medium':
      default:
        return TaskPriority.medium;
    }
  }
}

/// Domain entity representing a task.
class TaskEntity extends Equatable {
  const TaskEntity({
    required this.id,
    required this.title,
    this.projectId,
    this.description,
    this.status = TaskStatus.todo,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.isOverdue = false,
    this.project,
    this.createdAt,
    this.updatedAt,
    this.isFromCache = false,
  });

  final String id;
  final String? projectId;
  final String title;
  final String? description;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime? dueDate;
  final bool isOverdue;
  final ProjectEntity? project;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isFromCache;

  bool get isCompleted => status == TaskStatus.completed;

  TaskEntity copyWith({
    String? id,
    String? projectId,
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    bool? isOverdue,
    ProjectEntity? project,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFromCache,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      isOverdue: isOverdue ?? this.isOverdue,
      project: project ?? this.project,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  @override
  List<Object?> get props => [
    id,
    projectId,
    title,
    description,
    status,
    priority,
    dueDate,
    isOverdue,
    project,
    createdAt,
    updatedAt,
    isFromCache,
  ];
}
