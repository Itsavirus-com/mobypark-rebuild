#!/bin/bash

# Create Laravel microservices script
set -e

SERVICES=(
    "auth-service:8081"
    "booking-service:8082" 
    "payment-service:8083"
    "parking-service:8084"
    "provider-service:8085"
    "notification-service:8086"
    "user-service:8087"
)

BASE_DIR="/Users/rafli/Documents/Itsavirus/mobypark-rebuild"

echo "Creating Laravel microservices..."

for service_info in "${SERVICES[@]}"; do
    IFS=':' read -r service port <<< "$service_info"
    service_name=$(echo $service | sed 's/-service//')
    service_title=$(echo $service_name | sed 's/\b\w/\u&/g')
    db_name=$(echo $service | sed 's/-/_/g')
    
    echo "Creating $service..."
    
    SERVICE_DIR="$BASE_DIR/services/$service"
    
    # Create basic Laravel structure
    mkdir -p "$SERVICE_DIR"/{app/{Http/Controllers,Models,Services,Jobs,Events,Listeners},config,database/{migrations,seeders,factories},resources/views,routes,tests/{Feature,Unit}}
    
    # Create .env.example
    cat > "$SERVICE_DIR/.env.example" <<EOF
APP_NAME="Mobypark $service_title Service"
APP_ENV=local
APP_KEY=
APP_DEBUG=true
APP_URL=http://localhost:$port

LOG_CHANNEL=stack
LOG_DEPRECATIONS_CHANNEL=null
LOG_LEVEL=debug

DB_CONNECTION=pgsql
DB_HOST=postgres
DB_PORT=5432
DB_DATABASE=$db_name
DB_USERNAME=mobypark
DB_PASSWORD=secret

BROADCAST_DRIVER=log
CACHE_DRIVER=redis
FILESYSTEM_DISK=local
QUEUE_CONNECTION=rabbitmq
SESSION_DRIVER=redis
SESSION_LIFETIME=120

REDIS_HOST=redis
REDIS_PASSWORD=secret
REDIS_PORT=6379

RABBITMQ_HOST=rabbitmq
RABBITMQ_PORT=5672
RABBITMQ_USER=mobypark
RABBITMQ_PASS=secret
RABBITMQ_VHOST=mobypark

JWT_SECRET=your-256-bit-secret-key-change-in-production
JWT_ALGO=HS256
JWT_TTL=1440

OCTANE_SERVER=swoole
EOF

    # Create artisan command
    cat > "$SERVICE_DIR/artisan" <<'EOF'
#!/usr/bin/env php
<?php

define('LARAVEL_START', microtime(true));

// Register the Composer autoloader...
require __DIR__.'/vendor/autoload.php';

// Bootstrap Laravel and handle the command...
$app = require_once __DIR__.'/bootstrap/app.php';

$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);

$status = $kernel->handle(
    $input = new Symfony\Component\Console\Input\ArgvInput,
    new Symfony\Component\Console\Output\ConsoleOutput
);

$kernel->terminate($input, $status);

exit($status);
EOF
    chmod +x "$SERVICE_DIR/artisan"
    
    # Create bootstrap/app.php
    mkdir -p "$SERVICE_DIR/bootstrap"
    cat > "$SERVICE_DIR/bootstrap/app.php" <<'EOF'
<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware) {
        $middleware->api(prepend: [
            Laravel\Sanctum\Http\Middleware\EnsureFrontendRequestsAreStateful::class,
        ]);

        $middleware->alias([
            'verified' => Illuminate\Auth\Middleware\EnsureEmailIsVerified::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions) {
        //
    })->create();
EOF

    # Create public/index.php
    mkdir -p "$SERVICE_DIR/public"
    cat > "$SERVICE_DIR/public/index.php" <<'EOF'
<?php

use Illuminate\Http\Request;

define('LARAVEL_START', microtime(true));

// Determine if the application is in maintenance mode...
if (file_exists($maintenance = __DIR__.'/../storage/framework/maintenance.php')) {
    require $maintenance;
}

// Register the Composer autoloader...
require __DIR__.'/../vendor/autoload.php';

// Bootstrap Laravel and handle the request...
(require_once __DIR__.'/../bootstrap/app.php')
    ->handleRequest(Request::capture());
EOF

    # Create routes
    cat > "$SERVICE_DIR/routes/web.php" <<EOF
<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'service' => 'Mobypark $service_title Service',
        'status' => 'running',
        'version' => '1.0.0'
    ]);
});
EOF

    # Create API routes specific to each service
    case $service in
        "auth-service")
            cat > "$SERVICE_DIR/routes/api.php" <<'EOF'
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
EOF
            ;;
        "booking-service")
            cat > "$SERVICE_DIR/routes/api.php" <<'EOF'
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
EOF
            ;;
        "payment-service")
            cat > "$SERVICE_DIR/routes/api.php" <<'EOF'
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
EOF
            ;;
        "parking-service")
            cat > "$SERVICE_DIR/routes/api.php" <<'EOF'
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
EOF
            ;;
        *)
            # Generic API routes for other services
            cat > "$SERVICE_DIR/routes/api.php" <<EOF
<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/health', function () {
    return response()->json([
        'status' => 'healthy',
        'service' => '$service',
        'timestamp' => now()->toISOString()
    ]);
});
EOF
            ;;
    esac
    
    # Create console routes
    cat > "$SERVICE_DIR/routes/console.php" <<'EOF'
<?php

use Illuminate\Support\Facades\Schedule;

Schedule::command('inspire')->hourly();
EOF
    
    echo "✓ $service structure created"
done

echo "✅ All Laravel microservices created!"
echo ""
echo "Next steps:"
echo "1. Run 'chmod +x scripts/create-laravel-services.sh'"
echo "2. Build the Docker containers with 'make build'"
echo "3. Install dependencies in containers"