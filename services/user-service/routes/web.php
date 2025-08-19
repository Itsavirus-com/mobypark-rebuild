<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'service' => 'Mobypark user Service',
        'status' => 'running',
        'version' => '1.0.0'
    ]);
});
