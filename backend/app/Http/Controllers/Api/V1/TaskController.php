<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\TaskPriority;
use App\Enums\TaskStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Tasks\StoreTaskRequest;
use App\Http\Requests\Tasks\TaskIndexRequest;
use App\Http\Requests\Tasks\UpdateTaskRequest;
use App\Http\Requests\Tasks\UpdateTaskStatusRequest;
use App\Http\Resources\TaskResource;
use App\Traits\ApiResponse;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class TaskController extends Controller
{
    use ApiResponse;

    /**
     * Display a paginated listing of the user's tasks.
     */
    public function index(TaskIndexRequest $request): JsonResponse
    {
        $perPage = min(max((int) $request->input('per_page', 20), 1), 100);

        $query = $request->user()->tasks()->with('project');

        // Search: case-insensitive partial match on title
        if ($search = $request->input('search')) {
            $query->whereRaw('LOWER(title) LIKE ?', ['%'.strtolower($search).'%']);
        }

        // Status filter
        if ($status = $request->input('status')) {
            $query->where('status', $status);
        }

        // Priority filter
        if ($priority = $request->input('priority')) {
            $query->where('priority', $priority);
        }

        // Project filter (supports specific UUID or 'null'/'independent')
        if ($request->has('project_id')) {
            $projectId = $request->input('project_id');
            if ($projectId === 'null' || $projectId === 'independent' || $projectId === '') {
                $query->whereNull('project_id');
            } else {
                $query->where('project_id', $projectId);
            }
        }

        // Overdue filter
        if ($request->has('overdue')) {
            $isOverdue = filter_var($request->input('overdue'), FILTER_VALIDATE_BOOLEAN, FILTER_NULL_ON_FAILURE);
            if ($isOverdue === true) {
                $query->where('status', '!=', TaskStatus::Completed->value)
                    ->whereNotNull('due_date')
                    ->where('due_date', '<', now());
            } elseif ($isOverdue === false) {
                $query->where(function (Builder $q) {
                    $q->where('status', TaskStatus::Completed->value)
                        ->orWhereNull('due_date')
                        ->orWhere('due_date', '>=', now());
                });
            }
        }

        // Sorting
        $sort = $request->input('sort', 'created_at');
        $direction = strtolower($request->input('direction', 'desc')) === 'asc' ? 'asc' : 'desc';

        if ($sort === 'due_date') {
            $query->orderByRaw("due_date {$direction} NULLS LAST");
        } elseif ($sort === 'priority') {
            $query->orderByRaw(
                "CASE priority WHEN 'high' THEN 3 WHEN 'medium' THEN 2 WHEN 'low' THEN 1 ELSE 0 END {$direction}"
            );
        } else {
            $query->orderBy('created_at', $direction);
        }

        $tasks = $query->paginate($perPage);

        return $this->paginatedResponse($tasks, TaskResource::class, 'Tasks retrieved successfully');
    }

    /**
     * Store a newly created task.
     */
    public function store(StoreTaskRequest $request): JsonResponse
    {
        $task = $request->user()->tasks()->create([
            'project_id' => $request->input('project_id'),
            'title' => $request->input('title'),
            'description' => $request->input('description'),
            'status' => $request->input('status', TaskStatus::Todo->value),
            'priority' => $request->input('priority', TaskPriority::Medium->value),
            'due_date' => $request->input('due_date'),
        ]);

        $task->load('project');

        return $this->successResponse(
            new TaskResource($task),
            'Task created successfully',
            201
        );
    }

    /**
     * Display the specified task.
     */
    public function show(Request $request, string $id): JsonResponse
    {
        $task = $request->user()->tasks()->with('project')->findOrFail($id);

        return $this->successResponse(
            new TaskResource($task),
            'Task retrieved successfully'
        );
    }

    /**
     * Update the specified task.
     */
    public function update(UpdateTaskRequest $request, string $id): JsonResponse
    {
        $task = $request->user()->tasks()->findOrFail($id);
        $task->update($request->validated());
        $task->load('project');

        return $this->successResponse(
            new TaskResource($task),
            'Task updated successfully'
        );
    }

    /**
     * Update task status.
     */
    public function updateStatus(UpdateTaskStatusRequest $request, string $id): JsonResponse
    {
        $task = $request->user()->tasks()->findOrFail($id);
        $task->update(['status' => $request->validated('status')]);
        $task->load('project');

        return $this->successResponse(
            new TaskResource($task),
            'Task status updated successfully'
        );
    }

    /**
     * Remove the specified task.
     */
    public function destroy(Request $request, string $id): Response
    {
        $task = $request->user()->tasks()->findOrFail($id);
        $task->delete();

        return response()->noContent();
    }
}
