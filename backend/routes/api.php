<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\DashboardController;
use App\Http\Controllers\Api\V1\ProjectController;
use App\Http\Controllers\Api\V1\TaskController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    // Public authentication routes with rate limiting
    Route::prefix('auth')->middleware('throttle:10,1')->group(function () {
        Route::post('register', [AuthController::class, 'register']);
        Route::post('login', [AuthController::class, 'login']);
        Route::post('forgot-password', [AuthController::class, 'forgotPassword']);
        Route::post('reset-password', [AuthController::class, 'resetPassword']);
        Route::get('reset-password/{token}', fn () => response()->json(['message' => 'Password reset handler']))->name('password.reset');
    });

    // Authenticated routes
    Route::middleware('auth:sanctum')->group(function () {
        // Authenticated user session
        Route::prefix('auth')->group(function () {
            Route::post('logout', [AuthController::class, 'logout']);
            Route::get('me', [AuthController::class, 'me']);
            Route::patch('me', [AuthController::class, 'updateProfile']);
            Route::post('change-password', [AuthController::class, 'changePassword']);
        });

        // Projects
        Route::apiResource('projects', ProjectController::class)->parameters([
            'projects' => 'id',
        ]);

        // Tasks
        Route::patch('tasks/{id}/status', [TaskController::class, 'updateStatus']);
        Route::apiResource('tasks', TaskController::class)->parameters([
            'tasks' => 'id',
        ]);

        // Dashboard
        Route::get('dashboard', [DashboardController::class, 'index']);
    });
});
