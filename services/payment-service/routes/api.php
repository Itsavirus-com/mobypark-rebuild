<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/health', function () {
    return response()->json([
        'status' => 'healthy',
        'service' => 'payment-service',
        'timestamp' => now()->toISOString()
    ]);
});

Route::prefix('payments')->group(function () {
    Route::post('process', function () {
        return response()->json(['message' => 'Process payment endpoint - coming soon']);
    });
    
    Route::post('refund', function () {
        return response()->json(['message' => 'Process refund endpoint - coming soon']);
    });
    
    Route::get('history', function () {
        return response()->json(['message' => 'Payment history endpoint - coming soon']);
    });
});

Route::post('webhooks/adyen', function () {
    return response()->json(['notificationResponse' => '[accepted]']);
});
