<?php
// Simple PHP server for auth service
header('Content-Type: application/json');

$requestUri = $_SERVER['REQUEST_URI'];
$requestMethod = $_SERVER['REQUEST_METHOD'];

// Basic routing
switch ($requestUri) {
    case '/':
    case '/health':
        echo json_encode([
            'service' => 'Mobypark auth Service',
            'status' => 'healthy',
            'version' => '1.0.0',
            'timestamp' => date('c')
        ]);
        break;
        
    case '/api/auth/register':
        if ($requestMethod === 'POST') {
            echo json_encode(['message' => 'Register endpoint - coming soon']);
        } else {
            http_response_code(405);
            echo json_encode(['error' => 'Method not allowed']);
        }
        break;
        
    case '/api/auth/login':
        if ($requestMethod === 'POST') {
            echo json_encode(['message' => 'Login endpoint - coming soon']);
        } else {
            http_response_code(405);
            echo json_encode(['error' => 'Method not allowed']);
        }
        break;
        
    default:
        http_response_code(404);
        echo json_encode([
            'error' => 'Not Found',
            'service' => 'auth-service'
        ]);
}
