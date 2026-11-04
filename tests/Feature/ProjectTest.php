<?php

namespace Tests\Feature;

use App\Actions\Projects\DeleteProjectAction;
use App\Models\Project;
use App\Models\Task;
use App\Models\User;
use Exception;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

class ProjectTest extends TestCase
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

    public function test_user_can_create_project(): void
    {
        $response = $this->withHeaders($this->authHeaders())
            ->postJson('/api/v1/projects', [
                'name' => 'Backend Development',
                'description' => 'Build TaskFlow backend in Laravel',
            ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Project created successfully',
                'data' => [
                    'name' => 'Backend Development',
                    'description' => 'Build TaskFlow backend in Laravel',
                ],
            ]);

        $this->assertDatabaseHas('projects', [
            'user_id' => $this->user->id,
            'name' => 'Backend Development',
        ]);
    }

    public function test_user_can_list_their_projects(): void
    {
        Project::factory()->count(3)->create(['user_id' => $this->user->id]);

        $response = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/projects');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
            ])
            ->assertJsonCount(3, 'data')
            ->assertJsonStructure([
                'data',
                'meta' => ['current_page', 'per_page', 'total'],
                'links',
            ]);
    }

    public function test_user_can_view_project_details(): void
    {
        $project = Project::factory()->create([
            'user_id' => $this->user->id,
            'name' => 'Mobile Project',
        ]);

        Task::factory()->count(2)->forProject($project)->create();
        Task::factory()->forProject($project)->completed()->create();

        $response = $this->withHeaders($this->authHeaders())
            ->getJson("/api/v1/projects/{$project->id}");

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'id' => $project->id,
                    'name' => 'Mobile Project',
                    'tasks_count' => 3,
                    'completed_tasks_count' => 1,
                    'completion_percentage' => 33.33,
                ],
            ]);
    }

    public function test_user_can_update_project(): void
    {
        $project = Project::factory()->create(['user_id' => $this->user->id]);

        $response = $this->withHeaders($this->authHeaders())
            ->putJson("/api/v1/projects/{$project->id}", [
                'name' => 'Updated Project Name',
                'description' => 'Updated description',
            ]);

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'id' => $project->id,
                    'name' => 'Updated Project Name',
                ],
            ]);

        $this->assertDatabaseHas('projects', [
            'id' => $project->id,
            'name' => 'Updated Project Name',
        ]);
    }

    public function test_project_name_is_required_and_respects_max_length(): void
    {
        $response = $this->withHeaders($this->authHeaders())
            ->postJson('/api/v1/projects', [
                'name' => '',
            ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['name']);

        $responseLong = $this->withHeaders($this->authHeaders())
            ->postJson('/api/v1/projects', [
                'name' => Str::repeat('a', 151),
            ]);

        $responseLong->assertStatus(422)
            ->assertJsonValidationErrors(['name']);
    }

    public function test_delete_with_tasks_action_keep_detaches_tasks(): void
    {
        $project = Project::factory()->create(['user_id' => $this->user->id]);
        $task1 = Task::factory()->forProject($project)->create();
        $task2 = Task::factory()->forProject($project)->create();

        $response = $this->withHeaders($this->authHeaders())
            ->deleteJson("/api/v1/projects/{$project->id}", [
                'tasks_action' => 'keep',
            ]);

        $response->assertStatus(204);

        $this->assertDatabaseMissing('projects', ['id' => $project->id]);

        $task1->refresh();
        $task2->refresh();
        $this->assertNull($task1->project_id);
        $this->assertNull($task2->project_id);
    }

    public function test_delete_with_tasks_action_delete_deletes_tasks(): void
    {
        $project = Project::factory()->create(['user_id' => $this->user->id]);
        $task1 = Task::factory()->forProject($project)->create();
        $task2 = Task::factory()->forProject($project)->create();

        $response = $this->withHeaders($this->authHeaders())
            ->deleteJson("/api/v1/projects/{$project->id}", [
                'tasks_action' => 'delete',
            ]);

        $response->assertStatus(204);

        $this->assertDatabaseMissing('projects', ['id' => $project->id]);
        $this->assertDatabaseMissing('tasks', ['id' => $task1->id]);
        $this->assertDatabaseMissing('tasks', ['id' => $task2->id]);
    }

    public function test_missing_or_invalid_tasks_action_returns_422(): void
    {
        $project = Project::factory()->create(['user_id' => $this->user->id]);

        // Missing tasks_action
        $response = $this->withHeaders($this->authHeaders())
            ->deleteJson("/api/v1/projects/{$project->id}", []);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['tasks_action']);

        // Invalid tasks_action
        $responseInvalid = $this->withHeaders($this->authHeaders())
            ->deleteJson("/api/v1/projects/{$project->id}", [
                'tasks_action' => 'archive',
            ]);

        $responseInvalid->assertStatus(422)
            ->assertJsonValidationErrors(['tasks_action']);
    }

    public function test_failed_deletion_operation_rolls_back_all_changes(): void
    {
        $project = Project::factory()->create(['user_id' => $this->user->id]);
        $task = Task::factory()->forProject($project)->create();

        // Bind an action that fails mid-transaction
        $this->mock(DeleteProjectAction::class, function ($mock) {
            $mock->shouldReceive('execute')
                ->andThrow(new Exception('Simulated database failure'));
        });

        $response = $this->withHeaders($this->authHeaders())
            ->deleteJson("/api/v1/projects/{$project->id}", [
                'tasks_action' => 'delete',
            ]);

        $response->assertStatus(500);

        // Project and task should still exist
        $this->assertDatabaseHas('projects', ['id' => $project->id]);
        $this->assertDatabaseHas('tasks', ['id' => $task->id]);
    }
}
