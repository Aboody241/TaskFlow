<?php

namespace App\Http\Controllers\Api\V1;

use App\Actions\Projects\DeleteProjectAction;
use App\Enums\TaskStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Projects\DeleteProjectRequest;
use App\Http\Requests\Projects\StoreProjectRequest;
use App\Http\Requests\Projects\UpdateProjectRequest;
use App\Http\Resources\ProjectResource;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class ProjectController extends Controller
{
    use ApiResponse;

    /**
     * Display a paginated listing of the user's projects.
     */
    public function index(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->input('per_page', 20), 1), 100);

        $projects = $request->user()->projects()
            ->withCount([
                'tasks',
                'tasks as completed_tasks_count' => function ($query) {
                    $query->where('status', TaskStatus::Completed->value);
                },
            ])
            ->latest()
            ->paginate($perPage);

        return $this->paginatedResponse($projects, ProjectResource::class, 'Projects retrieved successfully');
    }

    /**
     * Store a newly created project.
     */
    public function store(StoreProjectRequest $request): JsonResponse
    {
        $project = $request->user()->projects()->create($request->validated());

        return $this->successResponse(
            new ProjectResource($project),
            'Project created successfully',
            201
        );
    }

    /**
     * Display the specified project.
     */
    public function show(Request $request, string $id): JsonResponse
    {
        $project = $request->user()->projects()
            ->withCount([
                'tasks',
                'tasks as completed_tasks_count' => function ($query) {
                    $query->where('status', TaskStatus::Completed->value);
                },
            ])
            ->findOrFail($id);

        return $this->successResponse(
            new ProjectResource($project),
            'Project retrieved successfully'
        );
    }

    /**
     * Update the specified project.
     */
    public function update(UpdateProjectRequest $request, string $id): JsonResponse
    {
        $project = $request->user()->projects()->findOrFail($id);
        $project->update($request->validated());

        return $this->successResponse(
            new ProjectResource($project),
            'Project updated successfully'
        );
    }

    /**
     * Remove the specified project and handle its tasks atomically.
     */
    public function destroy(DeleteProjectRequest $request, string $id, DeleteProjectAction $deleteAction): Response
    {
        $project = $request->user()->projects()->findOrFail($id);

        $deleteAction->execute(
            $request->user(),
            $project,
            $request->validated('tasks_action')
        );

        return response()->noContent();
    }
}

