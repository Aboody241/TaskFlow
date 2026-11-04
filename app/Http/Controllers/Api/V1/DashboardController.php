<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\TaskStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\TaskResource;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    use ApiResponse;

    /**
     * Return dashboard statistics and upcoming tasks for the authenticated user.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $stats = $user->tasks()
            ->selectRaw("
                COUNT(*) as total,
                COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed,
                COUNT(CASE WHEN status = 'in_progress' THEN 1 END) as in_progress,
                COUNT(CASE WHEN status = 'todo' THEN 1 END) as todo,
                COUNT(CASE WHEN status != 'completed' AND due_date IS NOT NULL AND due_date < ? THEN 1 END) as overdue
            ", [now()])
            ->first();

        $totalTasks = (int) ($stats->total ?? 0);
        $completedTasks = (int) ($stats->completed ?? 0);
        $inProgressTasks = (int) ($stats->in_progress ?? 0);
        $todoTasks = (int) ($stats->todo ?? 0);
        $overdueTasks = (int) ($stats->overdue ?? 0);

        $completionPercentage = $totalTasks > 0
            ? round(($completedTasks / $totalTasks) * 100, 2)
            : 0;

        $upcomingTasks = $user->tasks()
            ->with('project')
            ->where('status', '!=', TaskStatus::Completed->value)
            ->whereNotNull('due_date')
            ->where('due_date', '>=', now())
            ->orderBy('due_date', 'asc')
            ->limit(5)
            ->get();

        return $this->successResponse([
            'total_tasks' => $totalTasks,
            'completed_tasks' => $completedTasks,
            'in_progress_tasks' => $inProgressTasks,
            'todo_tasks' => $todoTasks,
            'overdue_tasks' => $overdueTasks,
            'completion_percentage' => $completionPercentage,
            'upcoming_tasks' => TaskResource::collection($upcomingTasks),
        ], 'Dashboard data retrieved successfully');
    }
}

