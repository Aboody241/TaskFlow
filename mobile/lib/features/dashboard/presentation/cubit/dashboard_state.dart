import 'package:equatable/equatable.dart';
import 'package:mobile/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  const DashboardLoaded({
    required this.dashboard,
    this.inProgressTasks = const [],
    this.isFromCache = false,
  });

  final DashboardEntity dashboard;
  final List<TaskEntity> inProgressTasks;
  final bool isFromCache;

  @override
  List<Object?> get props => [dashboard, inProgressTasks, isFromCache];
}

class DashboardError extends DashboardState {
  const DashboardError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
