<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ProjectController;
use App\Http\Controllers\Api\SubmissionController;
use App\Http\Controllers\Api\CommentController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
| Student Research Management System API Routes
| DPA 2012 Compliant with Role-Based Access Control
*/

// Public routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Protected routes (require authentication)
Route::middleware('auth:sanctum')->group(function () {
    
    // Authentication routes
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'user']);
    Route::post('/change-password', [AuthController::class, 'changePassword']);
    Route::put('/profile', [AuthController::class, 'updateProfile']);

    // Project routes
    Route::get('/projects', [ProjectController::class, 'index']);
    Route::get('/projects/{id}', [ProjectController::class, 'show']);
    
    // Student-only project routes
    Route::middleware('role:student')->group(function () {
        Route::post('/projects', [ProjectController::class, 'store']);
        Route::put('/projects/{id}', [ProjectController::class, 'update']);
    });

    // Teacher and Admin project routes
    Route::middleware('role:teacher,admin')->group(function () {
        Route::post('/projects/{id}/status', [ProjectController::class, 'updateStatus']);
        Route::post('/submissions/{id}/status', [SubmissionController::class, 'updateStatus']);
    });

    // Admin-only project routes
    Route::middleware('role:admin')->group(function () {
        Route::post('/projects/{id}/assign-teacher', [ProjectController::class, 'assignTeacher']);
        Route::delete('/projects/{id}', [ProjectController::class, 'destroy']);
    });

    // Submission routes
    Route::get('/projects/{projectId}/submissions', [SubmissionController::class, 'index']);
    Route::post('/projects/{projectId}/submissions', [SubmissionController::class, 'store']);
    Route::get('/submissions/{id}/download', [SubmissionController::class, 'download']);
    Route::delete('/submissions/{id}', [SubmissionController::class, 'destroy']);

    // Comment routes
    Route::get('/projects/{projectId}/comments', [CommentController::class, 'index']);
    Route::post('/projects/{projectId}/comments', [CommentController::class, 'store']);
    Route::put('/comments/{id}', [CommentController::class, 'update']);
    Route::delete('/comments/{id}', [CommentController::class, 'destroy']);
});
