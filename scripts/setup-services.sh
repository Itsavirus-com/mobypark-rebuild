#!/bin/bash

# Setup script for Mobypark microservices
set -e

SERVICES=(
    "auth-service"
    "booking-service" 
    "payment-service"
    "parking-service"
    "provider-service"
    "notification-service"
    "user-service"
)

BASE_DIR="/Users/rafli/Documents/Itsavirus/mobypark-rebuild"

echo "Setting up Mobypark microservices..."

for service in "${SERVICES[@]}"; do
    echo "Setting up $service..."
    
    SERVICE_DIR="$BASE_DIR/services/$service"
    
    # Create basic Laravel structure
    mkdir -p "$SERVICE_DIR"/{app,bootstrap/cache,config,database/{factories,migrations,seeders},public,resources/{lang,views},routes,storage/{app,framework/{cache,sessions,testing,views},logs},tests/{Feature,Unit}}
    
    # Copy Dockerfile if it doesn't exist
    if [ ! -f "$SERVICE_DIR/Dockerfile.dev" ]; then
        cp "$BASE_DIR/services/auth-service/Dockerfile.dev" "$SERVICE_DIR/"
    fi
    
    # Create docker directory and supervisor config
    mkdir -p "$SERVICE_DIR/docker"
    cp "$BASE_DIR/services/auth-service/docker/supervisord.conf" "$SERVICE_DIR/docker/"
    
    # Create composer.json for each service
    cat > "$SERVICE_DIR/composer.json" <<EOF
{
    "name": "mobypark/$service",
    "type": "project",
    "description": "Mobypark $(echo $service | sed 's/-/ /g' | sed 's/\b\w/\u&/g') Microservice",
    "keywords": ["mobypark", "$(echo $service | sed 's/-service//')", "laravel", "microservice"],
    "license": "MIT",
    "require": {
        "php": "^8.3",
        "laravel/framework": "^11.0",
        "laravel/octane": "^2.0",
        "laravel/lighthouse": "^6.0",
        "predis/predis": "^2.0",
        "php-amqplib/php-amqplib": "^3.0",
        "guzzlehttp/guzzle": "^7.2",
        "laravel/tinker": "^2.8"
    },
    "require-dev": {
        "fakerphp/faker": "^1.9.1",
        "laravel/pint": "^1.0",
        "laravel/sail": "^1.18",
        "mockery/mockery": "^1.4.4",
        "nunomaduro/collision": "^8.0",
        "phpunit/phpunit": "^11.0",
        "spatie/laravel-ignition": "^2.0"
    },
    "autoload": {
        "psr-4": {
            "App\\\\": "app/",
            "Database\\\\Factories\\\\": "database/factories/",
            "Database\\\\Seeders\\\\": "database/seeders/"
        }
    },
    "autoload-dev": {
        "psr-4": {
            "Tests\\\\": "tests/"
        }
    },
    "scripts": {
        "post-autoload-dump": [
            "Illuminate\\\\Foundation\\\\ComposerScripts::postAutoloadDump",
            "@php artisan package:discover --ansi"
        ],
        "post-update-cmd": [
            "@php artisan vendor:publish --tag=laravel-assets --ansi --force"
        ],
        "post-root-package-install": [
            "@php -r \\"file_exists('.env') || copy('.env.example', '.env');\\""
        ],
        "post-create-project-cmd": [
            "@php artisan key:generate --ansi"
        ]
    },
    "extra": {
        "laravel": {
            "dont-discover": []
        }
    },
    "config": {
        "optimize-autoloader": true,
        "preferred-install": "dist",
        "sort-packages": true,
        "allow-plugins": {
            "pestphp/pest-plugin": true,
            "php-http/discovery": true
        }
    },
    "minimum-stability": "stable",
    "prefer-stable": true
}
EOF

    # Create basic .env.example
    cat > "$SERVICE_DIR/.env.example" <<EOF
APP_NAME="Mobypark $(echo $service | sed 's/-/ /g' | sed 's/\b\w/\u&/g')"
APP_ENV=local
APP_KEY=
APP_DEBUG=true
APP_URL=http://localhost

LOG_CHANNEL=stack
LOG_DEPRECATIONS_CHANNEL=null
LOG_LEVEL=debug

DB_CONNECTION=pgsql
DB_HOST=postgres
DB_PORT=5432
DB_DATABASE=${service//-/_}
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

JWT_SECRET=your-256-bit-secret
JWT_ALGO=HS256
JWT_TTL=1440

OCTANE_SERVER=swoole
EOF

    echo "✓ $service structure created"
done

echo "✅ All microservices setup complete!"
echo ""
echo "Next steps:"
echo "1. Run 'chmod +x scripts/setup-services.sh' to make this script executable"
echo "2. Run 'docker-compose build' to build all services"
echo "3. Run 'docker-compose up -d' to start all services"