<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/health', function () {
    return response()->json([
        'status' => 'healthy',
        'service' => 'parking-service',
        'timestamp' => now()->toISOString()
    ]);
});

Route::get('parkings/search', function () {
    return response()->json(['message' => 'Search parkings endpoint - coming soon']);
});

Route::prefix('parkings')->group(function () {
    Route::get('/', function () {
        return response()->json(['message' => 'List parkings endpoint - coming soon']);
    });
    
    Route::post('/', function () {
        return response()->json(['message' => 'Create parking endpoint - coming soon']);
    });
    
    Route::get('{id}', function ($id) {
        return response()->json(['message' => 'Get parking endpoint - coming soon', 'id' => $id]);
    });
    
    Route::get('{id}/availability', function ($id) {
        return response()->json(['message' => 'Check availability endpoint - coming soon', 'id' => $id]);
    });
});
