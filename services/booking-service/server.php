<?php
// Simple PHP server for booking service
header('Content-Type: application/json');

$requestUri = $_SERVER['REQUEST_URI'];
$requestMethod = $_SERVER['REQUEST_METHOD'];

// Basic routing
switch ($requestUri) {
    case '/':
    case '/health':
        echo json_encode([
            'service' => 'Mobypark booking Service',
            'status' => 'healthy',
            'version' => '1.0.0',
            'timestamp' => date('c')
        ]);
        break;
        
    case '/api/bookings':
        if ($requestMethod === 'GET') {
            echo json_encode(['message' => 'List bookings endpoint - coming soon']);
        } else if ($requestMethod === 'POST') {
            echo json_encode(['message' => 'Create booking endpoint - coming soon']);
        } else {
            http_response_code(405);
            echo json_encode(['error' => 'Method not allowed']);
        }
        break;
        
    default:
        http_response_code(404);
        echo json_encode([
            'error' => 'Not Found',
            'service' => 'booking-service'
        ]);
}
