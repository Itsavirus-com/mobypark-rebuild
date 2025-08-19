<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/health', function () {
    return response()->json([
        'status' => 'healthy',
        'service' => 'booking-service',
        'timestamp' => now()->toISOString()
    ]);
});

Route::prefix('bookings')->group(function () {
    Route::get('/', function () {
        return response()->json(['message' => 'List bookings endpoint - coming soon']);
    });
    
    Route::post('/', function () {
        return response()->json(['message' => 'Create booking endpoint - coming soon']);
    });
    
    Route::get('{id}', function ($id) {
        return response()->json(['message' => 'Get booking endpoint - coming soon', 'id' => $id]);
    });
    
    Route::put('{id}/cancel', function ($id) {
        return response()->json(['message' => 'Cancel booking endpoint - coming soon', 'id' => $id]);
    });
});
