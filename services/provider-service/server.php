<?php
// Simple PHP server for provider service
header('Content-Type: application/json');

$requestUri = $_SERVER['REQUEST_URI'];
$requestMethod = $_SERVER['REQUEST_METHOD'];

// Basic routing
switch ($requestUri) {
    case '/':
    case '/health':
        echo json_encode([
            'service' => 'Mobypark provider Service',
            'status' => 'healthy',
            'version' => '1.0.0',
            'timestamp' => date('c')
        ]);
        break;
        
    default:
        http_response_code(404);
        echo json_encode([
            'error' => 'Not Found',
            'service' => 'provider-service'
        ]);
}
