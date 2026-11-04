<?php

namespace Tests\Feature;

use App\Enums\TaskStatus;
use App\Models\Project;
use App\Models\Task;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

class TaskTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    private string $token;

    protected function setUp(): void
    {
        parent::setUp();

        $this->user = User::factory()->create();
        $this->token = $this->user->createToken('test-token')->plainTextToken;
    }

    private function authHeaders(): array
    {
        return ['Authorization' => "Bearer {$this->token}"];
    }

    public function test_user_can_create_independent_task(): void
    {
        $response = $this->withHeaders($this->authHeaders())
            ->postJson('/api/v1/tasks', [
                'title' => 'Complete assignment',
                'description' => 'Write clean tests',
            ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Task created successfully',
                'data' => [
                    'title' => 'Complete assignment',
                    'description' => 'Write clean tests',
                    'status' => 'todo',
                    'priority' => 'medium',
                    'project_id' => null,
                ],
            ]);

        $this->assertDatabaseHas('tasks', [
            'user_id' => $this->user->id,
            'title' => 'Complete assignment',
            'project_id' => null,
        ]);
    }

    public function test_user_can_create_task_inside_an_owned_project(): void
    {
        $project = Project::factory()->create(['user_id' => $this->user->id]);

        $response = $this->withHeaders($this->authHeaders())
            ->postJson('/api/v1/tasks', [
                'title' => 'Project task',
                'project_id' => $project->id,
                'status' => 'in_progress',
                'priority' => 'high',
                'due_date' => now()->addDays(5)->toIso8601String(),
            ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'data' => [
                    'title' => 'Project task',
                    'project_id' => $project->id,
                    'status' => 'in_progress',
                    'priority' => 'high',
                ],
            ]);

        $this->assertDatabaseHas('tasks', [
            'user_id' => $this->user->id,
            'project_id' => $project->id,
            'title' => 'Project task',
        ]);
    }

    public function test_user_cannot_attach_task_to_another_users_project(): void
    {
        $anotherUser = User::factory()->create();
        $otherProject = Project::factory()->create(['user_id' => $anotherUser->id]);

        $response = $this->withHeaders($this->authHeaders())
            ->postJson('/api/v1/tasks', [
                'title' => 'Malicious task',
                'project_id' => $otherProject->id,
            ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['project_id']);
    }

    public function test_task_validation_rules_and_invalid_enum_rejection(): void
    {
        // Missing title
        $response = $this->withHeaders($this->authHeaders())
            ->postJson('/api/v1/tasks', [
                'title' => '',
            ]);
        $response->assertStatus(422)->assertJsonValidationErrors(['title']);

        // Title too long
        $response = $this->withHeaders($this->authHeaders())
            ->postJson('/api/v1/tasks', [
                'title' => Str::repeat('a', 201),
            ]);
        $response->assertStatus(422)->assertJsonValidationErrors(['title']);

        // Invalid status enum
        $response = $this->withHeaders($this->authHeaders())
            ->postJson('/api/v1/tasks', [
                'title' => 'Task',
                'status' => 'invalid_status',
            ]);
        $response->assertStatus(422)->assertJsonValidationErrors(['status']);

        // Invalid priority enum
        $response = $this->withHeaders($this->authHeaders())
            ->postJson('/api/v1/tasks', [
                'title' => 'Task',
                'priority' => 'urgent',
            ]);
        $response->assertStatus(422)->assertJsonValidationErrors(['priority']);

        // Invalid due_date format
        $response = $this->withHeaders($this->authHeaders())
            ->postJson('/api/v1/tasks', [
                'title' => 'Task',
                'due_date' => 'not-a-date',
            ]);
        $response->assertStatus(422)->assertJsonValidationErrors(['due_date']);
    }

    public function test_user_can_view_task_details(): void
    {
        $task = Task::factory()->create([
            'user_id' => $this->user->id,
            'title' => 'Detailed Task',
        ]);

        $response = $this->withHeaders($this->authHeaders())
            ->getJson("/api/v1/tasks/{$task->id}");

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'id' => $task->id,
                    'title' => 'Detailed Task',
                ],
            ]);
    }

    public function test_user_can_update_task(): void
    {
        $task = Task::factory()->create(['user_id' => $this->user->id]);

        $response = $this->withHeaders($this->authHeaders())
            ->putJson("/api/v1/tasks/{$task->id}", [
                'title' => 'Updated Task Title',
                'description' => 'Updated Description',
                'status' => 'in_progress',
                'priority' => 'high',
            ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'title' => 'Updated Task Title',
                    'status' => 'in_progress',
                    'priority' => 'high',
                ],
            ]);

        $this->assertDatabaseHas('tasks', [
            'id' => $task->id,
            'title' => 'Updated Task Title',
            'status' => 'in_progress',
            'priority' => 'high',
        ]);
    }

    public function test_user_can_update_task_status(): void
    {
        $task = Task::factory()->create([
            'user_id' => $this->user->id,
            'status' => TaskStatus::Todo,
        ]);

        $response = $this->withHeaders($this->authHeaders())
            ->patchJson("/api/v1/tasks/{$task->id}/status", [
                'status' => 'completed',
            ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'id' => $task->id,
                    'status' => 'completed',
                ],
            ]);

        $task->refresh();
        $this->assertEquals(TaskStatus::Completed, $task->status);
    }

    public function test_user_can_delete_task(): void
    {
        $task = Task::factory()->create(['user_id' => $this->user->id]);

        $response = $this->withHeaders($this->authHeaders())
            ->deleteJson("/api/v1/tasks/{$task->id}");

        $response->assertStatus(204);

        $this->assertDatabaseMissing('tasks', ['id' => $task->id]);
    }
}
