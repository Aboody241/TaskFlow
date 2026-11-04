<?php

namespace App\Actions\Projects;

use App\Enums\ProjectTasksAction;
use App\Models\Project;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class DeleteProjectAction
{
    /**
     * Delete a project and handle its tasks according to the specified action.
     */
    public function execute(User $user, Project $project, ProjectTasksAction|string $action): void
    {
        $taskAction = $action instanceof ProjectTasksAction ? $action : ProjectTasksAction::from($action);

        DB::transaction(function () use ($user, $project, $taskAction) {
            if ($taskAction === ProjectTasksAction::Keep) {
                $user->tasks()
                    ->where('project_id', $project->id)
                    ->update(['project_id' => null]);
            } elseif ($taskAction === ProjectTasksAction::Delete) {
                $user->tasks()
                    ->where('project_id', $project->id)
                    ->delete();
            }

            $project->delete();
        });
    }
}

