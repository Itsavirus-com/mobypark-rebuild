#!/bin/bash

# Create simple PHP servers for all microservices
set -e

SERVICES=(
    "auth-service:auth:8081"
    "booking-service:booking:8082" 
    "payment-service:payment:8083"
    "parking-service:parking:8084"
    "provider-service:provider:8085"
    "notification-service:notification:8086"
    "user-service:user:8087"
)

BASE_DIR="/Users/rafli/Documents/Itsavirus/mobypark-rebuild"

echo "Creating simple PHP servers for microservices..."

for service_info in "${SERVICES[@]}"; do
    IFS=':' read -r service name port <<< "$service_info"
    
    echo "Creating simple server for $service..."
    
    SERVICE_DIR="$BASE_DIR/services/$service"
    
    # Create simple PHP server
    cat > "$SERVICE_DIR/server.php" <<EOF
<?php
// Simple PHP server for $name service
header('Content-Type: application/json');

\$requestUri = \$_SERVER['REQUEST_URI'];
\$requestMethod = \$_SERVER['REQUEST_METHOD'];

// Basic routing
switch (\$requestUri) {
    case '/':
    case '/health':
        echo json_encode([
            'service' => 'Mobypark $(echo $name | sed 's/\b\w/\u&/g') Service',
            'status' => 'healthy',
            'version' => '1.0.0',
            'timestamp' => date('c')
        ]);
        break;
EOF

    # Add service-specific routes
    case $service in
        "auth-service")
            cat >> "$SERVICE_DIR/server.php" <<'EOF'
        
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
EOF
            ;;
        "booking-service")
            cat >> "$SERVICE_DIR/server.php" <<'EOF'
        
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
EOF
            ;;
        "payment-service")
            cat >> "$SERVICE_DIR/server.php" <<'EOF'
        
    case '/api/payments/process':
        if ($requestMethod === 'POST') {
            echo json_encode(['message' => 'Process payment endpoint - coming soon']);
        } else {
            http_response_code(405);
            echo json_encode(['error' => 'Method not allowed']);
        }
        break;
        
    case '/api/webhooks/adyen':
        if ($requestMethod === 'POST') {
            echo json_encode(['notificationResponse' => '[accepted]']);
        } else {
            http_response_code(405);
            echo json_encode(['error' => 'Method not allowed']);
        }
        break;
EOF
            ;;
        "parking-service")
            cat >> "$SERVICE_DIR/server.php" <<'EOF'
        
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
EOF
            ;;
    esac
    
    # Close the switch statement
    cat >> "$SERVICE_DIR/server.php" <<EOF
        
    default:
        http_response_code(404);
        echo json_encode([
            'error' => 'Not Found',
            'service' => '$name-service'
        ]);
}
EOF

    # Create simple Dockerfile
    cat > "$SERVICE_DIR/Dockerfile.simple" <<EOF
# Simplest possible PHP service
FROM php:8.3-cli-alpine

# Set working directory
WORKDIR /app

# Copy server file
COPY server.php .

# Expose port
EXPOSE 8000

# Run simple PHP server
CMD ["php", "-S", "0.0.0.0:8000", "server.php"]
EOF

    echo "✓ $service simple server created"
done

echo "✅ All simple servers created!"