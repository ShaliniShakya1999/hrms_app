<?php

use App\Http\Controllers\Api\v1\AttendanceController;
use App\Http\Controllers\Api\v1\AuthController;
use App\Http\Controllers\Api\v1\EmployeeController;
use App\Http\Controllers\Api\v1\LeaveController;
use App\Http\Controllers\Api\v1\PayrollController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes - Version 1
|--------------------------------------------------------------------------
*/

Route::prefix('v1')->group(function () {
    // Guest authentication routes
    Route::post('/auth/login', [AuthController::class, 'login']);

    // Sanctum authenticated routes
    Route::middleware('auth:sanctum')->group(function () {
        // Auth profile & token management
        Route::get('/auth/me', [AuthController::class, 'me']);
        Route::post('/auth/logout', [AuthController::class, 'logout']);
        Route::post('/auth/refresh', [AuthController::class, 'refresh']);

        // Employee Management APIs
        Route::apiResource('employees', EmployeeController::class);

        // Attendance Management APIs
        Route::get('/attendance', [AttendanceController::class, 'index']);
        Route::post('/attendance/clock-in', [AttendanceController::class, 'clockIn']);
        Route::post('/attendance/{id}/clock-out', [AttendanceController::class, 'clockOut']);

        // Leave Management APIs
        Route::get('/leaves', [LeaveController::class, 'index']);
        Route::post('/leaves', [LeaveController::class, 'store']);
        Route::post('/leaves/{id}/approve', [LeaveController::class, 'approve']);
        Route::post('/leaves/{id}/reject', [LeaveController::class, 'reject']);

        // Payroll APIs
        Route::get('/payrolls', [PayrollController::class, 'index']);
        Route::post('/payrolls', [PayrollController::class, 'store']);
    });
});
