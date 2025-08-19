<?php
// Simple PHP server for parking service
header('Content-Type: application/json');

$requestUri = $_SERVER['REQUEST_URI'];
$requestMethod = $_SERVER['REQUEST_METHOD'];

// Basic routing
switch ($requestUri) {
    case '/':
    case '/health':
        echo json_encode([
            'service' => 'Mobypark parking Service',
            'status' => 'healthy',
            'version' => '1.0.0',
            'timestamp' => date('c')
        ]);
        break;
        
    case '/api/parkings/search':
        if ($requestMethod === 'GET') {
            echo json_encode(['message' => 'Search parkings endpoint - coming soon']);
        } else {
            http_response_code(405);
            echo json_encode(['error' => 'Method not allowed']);
        }
        break;
        
    case '/api/parkings':
        if ($requestMethod === 'GET') {
            echo json_encode(['message' => 'List parkings endpoint - coming soon']);
        } else if ($requestMethod === 'POST') {
            echo json_encode(['message' => 'Create parking endpoint - coming soon']);
        } else {
            http_response_code(405);
            echo json_encode(['error' => 'Method not allowed']);
        }
        break;
        
    default:
        http_response_code(404);
        echo json_encode([
            'error' => 'Not Found',
            'service' => 'parking-service'
        ]);
}
