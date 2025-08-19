<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/health', function () {
    return response()->json([
        'status' => 'healthy',
        'service' => 'auth-service',
        'timestamp' => now()->toISOString()
    ]);
});

Route::middleware('auth:sanctum')->get('/user', function (Request $request) {
    return $request->user();
});

// Authentication routes
Route::prefix('auth')->group(function () {
    Route::post('register', function () {
        return response()->json(['message' => 'Register endpoint - coming soon']);
    });
    
    Route::post('login', function () {
        return response()->json(['message' => 'Login endpoint - coming soon']);
    });
    
    Route::post('logout', function () {
        return response()->json(['message' => 'Logout endpoint - coming soon']);
    });
    
    Route::post('refresh', function () {
        return response()->json(['message' => 'Token refresh endpoint - coming soon']);
    });
});
