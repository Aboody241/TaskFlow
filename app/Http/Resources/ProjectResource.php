<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProjectResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $tasksCount = $this->tasks_count ?? ($this->relationLoaded('tasks') ? $this->tasks->count() : null);
        $completedTasksCount = $this->completed_tasks_count ?? (
            $this->relationLoaded('tasks')
                ? $this->tasks->where('status.value', 'completed')->count()
                : null
        );

        $completionPercentage = 0;
        if ($tasksCount !== null && $tasksCount > 0 && $completedTasksCount !== null) {
            $completionPercentage = round(($completedTasksCount / $tasksCount) * 100, 2);
        }

        return [
            'id' => $this->id,
            'name' => $this->name,
            'description' => $this->description,
            'tasks_count' => $this->when($tasksCount !== null, $tasksCount),
            'completed_tasks_count' => $this->when($completedTasksCount !== null, $completedTasksCount),
            'completion_percentage' => $this->when($tasksCount !== null, $completionPercentage),
            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }
}

