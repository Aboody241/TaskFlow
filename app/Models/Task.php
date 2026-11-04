<?php

namespace App\Models;

use App\Enums\TaskPriority;
use App\Enums\TaskStatus;
use Database\Factories\TaskFactory;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Task extends Model
{
    /** @use HasFactory<TaskFactory> */
    use HasFactory, HasUuids;

    protected $fillable = [
        'user_id',
        'project_id',
        'title',
        'description',
        'status',
        'priority',
        'due_date',
    ];

    protected function casts(): array
    {
        return [
            'status' => TaskStatus::class,
            'priority' => TaskPriority::class,
            'due_date' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class);
    }

    protected function isOverdue(): Attribute
    {
        return Attribute::make(
            get: fn () => $this->status !== TaskStatus::Completed
                && $this->due_date !== null
                && $this->due_date->isPast()
        );
    }

    public function scopeOverdue(Builder $query, bool $overdue = true): Builder
    {
        if ($overdue) {
            return $query->where('status', '!=', TaskStatus::Completed->value)
                ->whereNotNull('due_date')
                ->where('due_date', '<', now());
        }

        return $query->where(function (Builder $q) {
            $q->where('status', TaskStatus::Completed->value)
                ->orWhereNull('due_date')
                ->orWhere('due_date', '>=', now());
        });
    }
}

