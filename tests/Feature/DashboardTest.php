<?php

namespace Tests\Feature;

use App\Enums\TaskStatus;
use App\Models\Task;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DashboardTest extends TestCase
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

    public function test_zero_tasks_returns_zero_percent_without_division_errors(): void
    {
        $response = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/dashboard');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'total_tasks' => 0,
                    'completed_tasks' => 0,
                    'in_progress_tasks' => 0,
                    'todo_tasks' => 0,
                    'overdue_tasks' => 0,
                    'completion_percentage' => 0,
                    'upcoming_tasks' => [],
                ],
            ]);
    }

    public function test_dashboard_counts_match_authenticated_user_records(): void
    {
        // 2 Todo
        Task::factory()->count(2)->create([
            'user_id' => $this->user->id,
            'status' => TaskStatus::Todo,
        ]);

        // 1 In Progress
        Task::factory()->create([
            'user_id' => $this->user->id,
            'status' => TaskStatus::InProgress,
        ]);

        // 1 Completed
        Task::factory()->create([
            'user_id' => $this->user->id,
            'status' => TaskStatus::Completed,
        ]);

        // 1 Overdue (Todo with past due date)
        Task::factory()->create([
            'user_id' => $this->user->id,
            'status' => TaskStatus::Todo,
            'due_date' => now()->subDays(2),
        ]);

        // Total tasks = 5, Completed = 1, completion_percentage = 20
        $response = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/dashboard');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'total_tasks' => 5,
                    'completed_tasks' => 1,
                    'in_progress_tasks' => 1,
                    'todo_tasks' => 3, // 2 standard + 1 overdue
                    'overdue_tasks' => 1,
                    'completion_percentage' => 20,
                ],
            ]);
    }

    public function test_completed_tasks_are_never_counted_as_overdue(): void
    {
        // Completed task with past due date
        Task::factory()->create([
            'user_id' => $this->user->id,
            'status' => TaskStatus::Completed,
            'due_date' => now()->subDays(3),
        ]);

        $response = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/dashboard');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'total_tasks' => 1,
                    'completed_tasks' => 1,
                    'overdue_tasks' => 0,
                    'completion_percentage' => 100,
                ],
            ]);
    }

    public function test_upcoming_tasks_are_bounded_and_ordered(): void
    {
        // Create 7 upcoming tasks with different dates
        for ($i = 1; $i <= 7; $i++) {
            Task::factory()->create([
                'user_id' => $this->user->id,
                'title' => "Upcoming {$i}",
                'status' => TaskStatus::Todo,
                'due_date' => now()->addDays(8 - $i), // Reverse order so $i=7 is nearest
            ]);
        }

        $response = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/dashboard');

        $response->assertStatus(200)
            ->assertJsonCount(5, 'data.upcoming_tasks')
            ->assertJsonPath('data.upcoming_tasks.0.title', 'Upcoming 7');
    }

    public function test_dashboard_excludes_other_users_data(): void
    {
        $otherUser = User::factory()->create();

        Task::factory()->count(4)->create([
            'user_id' => $otherUser->id,
            'status' => TaskStatus::Completed,
            'due_date' => now()->addDay(),
        ]);

        $response = $this->withHeaders($this->authHeaders())
            ->getJson('/api/v1/dashboard');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'total_tasks' => 0,
                    'completed_tasks' => 0,
                    'upcoming_tasks' => [],
                ],
            ]);
    }
}
