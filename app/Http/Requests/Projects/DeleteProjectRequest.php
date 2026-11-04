<?php

namespace App\Http\Requests\Projects;

use App\Enums\ProjectTasksAction;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class DeleteProjectRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'tasks_action' => ['required', 'string', Rule::enum(ProjectTasksAction::class)],
        ];
    }
}

