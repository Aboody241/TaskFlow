<?php

namespace Tests\Feature;

use App\Enums\TaskPriority;
use App\Enums\TaskStatus;
use App\Models\Project;
use App\Models\Task;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class TaskFilterAndPaginationTest extends TestCase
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

    public function test_search_matches_task_title_case_insensitively(): void
    {
        Task::factory()->create([
            'user_id' => $this->user->id,
            'title' => 'Learn Flutter State Management',
        ]);

        Task::factory()->create([
            'user_id' => $this->user->id,
            'title' => 'Design Database Schema',
        ]);

        $response = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/tasks?search=flutter');

        $response->assertStatus(200)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Learn Flutter State Management');

        $responseUpper = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/tasks?search=FLUTTER');

        $responseUpper->assertStatus(200)
            ->assertJsonCount(1, 'data');
    }

    public function test_status_and_priority_filters(): void
    {
        Task::factory()->create([
            'user_id' => $this->user->id,
            'status' => TaskStatus::Todo,
            'priority' => TaskPriority::High,
        ]);

        Task::factory()->create([
            'user_id' => $this->user->id,
            'status' => TaskStatus::Completed,
            'priority' => TaskPriority::Low,
        ]);

        $responseStatus = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/tasks?status=todo');
        $responseStatus->assertStatus(200)->assertJsonCount(1, 'data');

        $responsePriority = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/tasks?priority=high');
        $responsePriority->assertStatus(200)->assertJsonCount(1, 'data');
    }

    public function test_multiple_filters_can_be_combined(): void
    {
        Task::factory()->create([
            'user_id' => $this->user->id,
            'title' => 'Backend API Testing',
            'status' => TaskStatus::InProgress,
            'priority' => TaskPriority::High,
        ]);

        Task::factory()->create([
            'user_id' => $this->user->id,
            'title' => 'Backend API Docs',
            'status' => TaskStatus::Todo,
            'priority' => TaskPriority::High,
        ]);

        $response = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/tasks?search=Backend&status=in_progress&priority=high');

        $response->assertStatus(200)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Backend API Testing');
    }

    public function test_project_filter(): void
    {
        $project = Project::factory()->create(['user_id' => $this->user->id]);

        Task::factory()->create([
            'user_id' => $this->user->id,
            'project_id' => $project->id,
            'title' => 'Inside Project',
        ]);

        Task::factory()->create([
            'user_id' => $this->user->id,
            'project_id' => null,
            'title' => 'Independent Task',
        ]);

        // Filter by project id
        $responseProject = $this->withHeaders($this->authHeaders())
            ->getJson("/api/v1/tasks?project_id={$project->id}");
        $responseProject->assertStatus(200)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Inside Project');

        // Filter independent tasks
        $responseIndependent = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/tasks?project_id=null');
        $responseIndependent->assertStatus(200)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Independent Task');
    }

    public function test_overdue_filter_excludes_completed_tasks(): void
    {
        // Overdue and pending
        Task::factory()->create([
            'user_id' => $this->user->id,
            'title' => 'Pending Overdue',
            'status' => TaskStatus::Todo,
            'due_date' => now()->subDay(),
        ]);

        // Past due date but completed -> should NOT be overdue
        Task::factory()->create([
            'user_id' => $this->user->id,
            'title' => 'Completed Past Due',
            'status' => TaskStatus::Completed,
            'due_date' => now()->subDay(),
        ]);

        // Future due date -> should NOT be overdue
        Task::factory()->create([
            'user_id' => $this->user->id,
            'title' => 'Future Task',
            'status' => TaskStatus::Todo,
            'due_date' => now()->addDay(),
        ]);

        $response = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/tasks?overdue=true');

        $response->assertStatus(200)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Pending Overdue');
    }

    public function test_sorting_by_due_date_priority_and_created_at(): void
    {
        $task1 = Task::factory()->create([
            'user_id' => $this->user->id,
            'priority' => TaskPriority::Low,
            'due_date' => now()->addDays(5),
            'created_at' => now()->subDays(2),
        ]);

        $task2 = Task::factory()->create([
            'user_id' => $this->user->id,
            'priority' => TaskPriority::High,
            'due_date' => now()->addDays(1),
            'created_at' => now()->subDay(),
        ]);

        // Sort by priority desc (high first)
        $priorityDesc = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/tasks?sort=priority&direction=desc');
        $priorityDesc->assertStatus(200)
            ->assertJsonPath('data.0.id', $task2->id);

        // Sort by due_date asc (earliest first)
        $dueDateAsc = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/tasks?sort=due_date&direction=asc');
        $dueDateAsc->assertStatus(200)
            ->assertJsonPath('data.0.id', $task2->id);
    }

    public function test_pagination_defaults_to_20_and_caps_at_100(): void
    {
        Task::factory()->count(25)->create(['user_id' => $this->user->id]);

        $responseDefault = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/tasks');

        $responseDefault->assertStatus(200)
            ->assertJsonCount(20, 'data')
            ->assertJsonPath('meta.per_page', 20)
            ->assertJsonPath('meta.total', 25);

        // Request over cap
        $responseCapped = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/tasks?per_page=150');

        $responseCapped->assertStatus(422)
            ->assertJsonValidationErrors(['per_page']);
    }
}
