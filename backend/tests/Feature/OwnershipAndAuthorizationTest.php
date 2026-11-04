<?php

namespace Tests\Feature;

use App\Models\Project;
use App\Models\Task;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class OwnershipAndAuthorizationTest extends TestCase
{
    use RefreshDatabase;

    private User $userA;

    private string $tokenA;

    private User $userB;

    private string $tokenB;

    protected function setUp(): void
    {
        parent::setUp();

        $this->userA = User::factory()->create();
        $this->tokenA = $this->userA->createToken('token-a')->plainTextToken;

        $this->userB = User::factory()->create();
        $this->tokenB = $this->userB->createToken('token-b')->plainTextToken;
    }

    private function authHeaders(string $token): array
    {
        return ['Authorization' => "Bearer {$token}"];
    }

    public function test_user_a_cannot_view_user_b_project(): void
    {
        $projectB = Project::factory()->create(['user_id' => $this->userB->id]);

        $response = $this->withHeaders($this->authHeaders($this->tokenA))
            ->getJson("/api/v1/projects/{$projectB->id}");

        $response->assertStatus(404)
            ->assertJson([
                'success' => false,
                'message' => 'Resource not found.',
            ]);
    }

    public function test_user_a_cannot_update_user_b_project(): void
    {
        $projectB = Project::factory()->create(['user_id' => $this->userB->id]);

        $response = $this->withHeaders($this->authHeaders($this->tokenA))
            ->putJson("/api/v1/projects/{$projectB->id}", [
                'name' => 'Hijacked Name',
            ]);

        $response->assertStatus(404);
    }

    public function test_user_a_cannot_delete_user_b_project(): void
    {
        $projectB = Project::factory()->create(['user_id' => $this->userB->id]);

        $response = $this->withHeaders($this->authHeaders($this->tokenA))
            ->deleteJson("/api/v1/projects/{$projectB->id}", [
                'tasks_action' => 'keep',
            ]);

        $response->assertStatus(404);

        $this->assertDatabaseHas('projects', ['id' => $projectB->id]);
    }

    public function test_user_a_cannot_view_user_b_task(): void
    {
        $taskB = Task::factory()->create(['user_id' => $this->userB->id]);

        $response = $this->withHeaders($this->authHeaders($this->tokenA))
            ->getJson("/api/v1/tasks/{$taskB->id}");

        $response->assertStatus(404)
            ->assertJson([
                'success' => false,
                'message' => 'Resource not found.',
            ]);
    }

    public function test_user_a_cannot_update_user_b_task(): void
    {
        $taskB = Task::factory()->create(['user_id' => $this->userB->id]);

        $response = $this->withHeaders($this->authHeaders($this->tokenA))
            ->putJson("/api/v1/tasks/{$taskB->id}", [
                'title' => 'Hijacked Title',
            ]);

        $response->assertStatus(404);
    }

    public function test_user_a_cannot_update_status_of_user_b_task(): void
    {
        $taskB = Task::factory()->create(['user_id' => $this->userB->id]);

        $response = $this->withHeaders($this->authHeaders($this->tokenA))
            ->patchJson("/api/v1/tasks/{$taskB->id}/status", [
                'status' => 'completed',
            ]);

        $response->assertStatus(404);
    }

    public function test_user_a_cannot_delete_user_b_task(): void
    {
        $taskB = Task::factory()->create(['user_id' => $this->userB->id]);

        $response = $this->withHeaders($this->authHeaders($this->tokenA))
            ->deleteJson("/api/v1/tasks/{$taskB->id}");

        $response->assertStatus(404);

        $this->assertDatabaseHas('tasks', ['id' => $taskB->id]);
    }

    public function test_user_a_cannot_list_user_b_projects_or_tasks(): void
    {
        Project::factory()->count(2)->create(['user_id' => $this->userB->id]);
        Task::factory()->count(2)->create(['user_id' => $this->userB->id]);

        $projectsResponse = $this->withHeaders($this->authHeaders($this->tokenA))
            ->getJson('/api/v1/projects');

        $projectsResponse->assertStatus(200)
            ->assertJsonCount(0, 'data');

        $tasksResponse = $this->withHeaders($this->authHeaders($this->tokenA))
            ->getJson('/api/v1/tasks');

        $tasksResponse->assertStatus(200)
            ->assertJsonCount(0, 'data');
    }
}
