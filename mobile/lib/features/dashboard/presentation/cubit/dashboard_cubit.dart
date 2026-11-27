import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({required this.dashboardRepository, this.taskRepository})
    : super(const DashboardInitial());

  final DashboardRepository dashboardRepository;
  final TaskRepository? taskRepository;

  Future<void> loadDashboard() async {
    emit(const DashboardLoading());

    try {
      final dashboard = await dashboardRepository.getDashboard();

      List<TaskEntity> inProgressTasks = [];
      if (taskRepository != null) {
        try {
          inProgressTasks = await taskRepository!.getTasks(
            status: 'in_progress',
          );
        } catch (_) {
          // Fall back to upcoming tasks filtered if separate query fails
          inProgressTasks = dashboard.upcomingTasks
              .where((t) => t.status == TaskStatus.inProgress)
              .toList();
        }

        // Also include non-completed tasks not assigned to any project
        try {
          final independentTasks = await taskRepository!.getTasks(
            projectId: 'independent',
          );
          final existingIds = inProgressTasks.map((t) => t.id).toSet();
          for (final task in independentTasks) {
            if (!task.isCompleted && !existingIds.contains(task.id)) {
              inProgressTasks = [...inProgressTasks, task];
              existingIds.add(task.id);
            }
          }
        } catch (_) {
          // Ignore if independent query is unavailable or unstubbed
        }
      } else {
        inProgressTasks = dashboard.upcomingTasks
            .where(
              (t) =>
                  t.status == TaskStatus.inProgress ||
                  (t.projectId == null && !t.isCompleted),
            )
            .toList();
      }

      final isFromCache =
          dashboard.isFromCache || inProgressTasks.any((t) => t.isFromCache);

      emit(
        DashboardLoaded(
          dashboard: dashboard,
          inProgressTasks: inProgressTasks,
          isFromCache: isFromCache,
        ),
      );
    } on NetworkException catch (e) {
      emit(DashboardError(e.message));
    } on AuthException catch (e) {
      emit(DashboardError(e.message));
    } on ServerException catch (e) {
      emit(DashboardError(e.message));
    } catch (e) {
      emit(DashboardError('Failed to load dashboard: ${e.toString()}'));
    }
  }
}
