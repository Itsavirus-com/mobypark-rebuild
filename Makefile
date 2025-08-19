# Mobypark Development Makefile
# =============================================================================

.PHONY: help build up down restart logs shell test clean install setup

# Default target
help: ## Show this help message
	@echo "Mobypark Development Environment"
	@echo "================================"
	@echo ""
	@echo "Available commands:"
	@awk 'BEGIN {FS = ":.*##"; printf ""} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

# Environment Setup
setup: ## Initial project setup (copy .env, etc.)
	@echo "Setting up Mobypark development environment..."
	@if [ ! -f .env ]; then cp .env.example .env; echo "✓ Created .env file"; fi
	@echo "✓ Environment setup complete"
	@echo ""
	@echo "Next steps:"
	@echo "1. Edit .env file with your configuration"
	@echo "2. Run 'make install' to install dependencies"
	@echo "3. Run 'make up' to start all services"

install: ## Install all dependencies
	@echo "Installing dependencies..."
	@echo "Note: This requires Docker to be running"
	@docker-compose run --rm auth-service composer install
	@docker-compose run --rm booking-service composer install  
	@docker-compose run --rm payment-service composer install
	@docker-compose run --rm parking-service composer install
	@docker-compose run --rm provider-service composer install
	@docker-compose run --rm notification-service composer install
	@docker-compose run --rm user-service composer install
	@docker-compose run --rm customer-web npm install
	@docker-compose run --rm admin-dashboard npm install
	@echo "✓ All dependencies installed"

# Docker Management
build: ## Build all Docker containers
	@echo "Building Docker containers..."
	@docker-compose build

up: ## Start all services in background
	@echo "Starting Mobypark services..."
	@echo "⚠️  Note: First run may take several minutes to download images"
	@echo ""
	@echo "Starting infrastructure services first..."
	@docker-compose -f docker-compose.infrastructure.yml up -d --remove-orphans
	@echo "✓ Infrastructure services started"
	@echo ""
	@echo "Services are available at:"
	@echo "  API Gateway:     http://localhost:8000"
	@echo "  Kong Admin:      http://localhost:8001"
	@echo "  PostgreSQL:      localhost:5432 (mobypark/secret)"
	@echo "  Redis:           localhost:6379 (password: secret)"
	@echo "  RabbitMQ:        http://localhost:15672 (mobypark/secret)"
	@echo "  MailHog:         http://localhost:8025"

up-infra: ## Start only infrastructure services (DB, Redis, RabbitMQ, Kong)
	@echo "Starting infrastructure services..."
	@docker-compose -f docker-compose.infrastructure.yml up -d
	@echo "✓ Infrastructure services started"

up-build: ## Build and start all services
	@echo "Building and starting services..."
	@docker-compose up -d --build

down: ## Stop all services
	@echo "Stopping all services..."
	@docker-compose down

restart: ## Restart all services
	@echo "Restarting all services..."
	@docker-compose restart

# Service Management
services: ## Show status of all services
	@docker-compose ps

logs: ## Show logs from all services
	@docker-compose logs -f

logs-api: ## Show logs from API services only
	@docker-compose logs -f auth-service booking-service payment-service parking-service provider-service notification-service user-service

logs-web: ## Show logs from web applications only  
	@docker-compose logs -f customer-web admin-dashboard

# Database Management
db-migrate: ## Run database migrations for all services
	@echo "Running database migrations..."
	@docker-compose exec auth-service php artisan migrate
	@docker-compose exec booking-service php artisan migrate
	@docker-compose exec payment-service php artisan migrate
	@docker-compose exec parking-service php artisan migrate
	@docker-compose exec provider-service php artisan migrate
	@docker-compose exec notification-service php artisan migrate
	@docker-compose exec user-service php artisan migrate
	@echo "✓ All migrations completed"

db-seed: ## Seed database with test data
	@echo "Seeding databases..."
	@docker-compose exec auth-service php artisan db:seed
	@docker-compose exec booking-service php artisan db:seed
	@docker-compose exec payment-service php artisan db:seed
	@docker-compose exec parking-service php artisan db:seed
	@docker-compose exec provider-service php artisan db:seed
	@docker-compose exec notification-service php artisan db:seed
	@docker-compose exec user-service php artisan db:seed
	@echo "✓ Database seeding completed"

db-refresh: ## Refresh databases (migrate:fresh + seed)
	@echo "Refreshing databases..."
	@docker-compose exec auth-service php artisan migrate:fresh --seed
	@docker-compose exec booking-service php artisan migrate:fresh --seed
	@docker-compose exec payment-service php artisan migrate:fresh --seed
	@docker-compose exec parking-service php artisan migrate:fresh --seed
	@docker-compose exec provider-service php artisan migrate:fresh --seed
	@docker-compose exec notification-service php artisan migrate:fresh --seed
	@docker-compose exec user-service php artisan migrate:fresh --seed
	@echo "✓ Database refresh completed"

# Development Tools
shell: ## Open bash shell in auth-service container
	@docker-compose exec auth-service bash

shell-booking: ## Open bash shell in booking-service
	@docker-compose exec booking-service bash

shell-payment: ## Open bash shell in payment-service
	@docker-compose exec payment-service bash

shell-parking: ## Open bash shell in parking-service  
	@docker-compose exec parking-service bash

shell-db: ## Open psql shell in database
	@docker-compose exec postgres psql -U mobypark -d mobypark

# Testing
test: ## Run all tests
	@echo "Running tests..."
	@docker-compose exec auth-service php artisan test
	@docker-compose exec booking-service php artisan test
	@docker-compose exec payment-service php artisan test
	@docker-compose exec parking-service php artisan test
	@docker-compose exec provider-service php artisan test
	@docker-compose exec notification-service php artisan test
	@docker-compose exec user-service php artisan test
	@docker-compose exec customer-web npm test
	@docker-compose exec admin-dashboard npm test
	@echo "✓ All tests completed"

test-api: ## Run backend tests only
	@echo "Running API tests..."
	@docker-compose exec auth-service php artisan test
	@docker-compose exec booking-service php artisan test
	@docker-compose exec payment-service php artisan test
	@docker-compose exec parking-service php artisan test
	@docker-compose exec provider-service php artisan test
	@docker-compose exec notification-service php artisan test
	@docker-compose exec user-service php artisan test

test-web: ## Run frontend tests only
	@echo "Running frontend tests..."
	@docker-compose exec customer-web npm test
	@docker-compose exec admin-dashboard npm test

# Code Quality
lint: ## Run code linting for all services
	@echo "Running linting..."
	@docker-compose exec auth-service composer run pint
	@docker-compose exec booking-service composer run pint
	@docker-compose exec payment-service composer run pint
	@docker-compose exec parking-service composer run pint
	@docker-compose exec provider-service composer run pint
	@docker-compose exec notification-service composer run pint
	@docker-compose exec user-service composer run pint
	@docker-compose exec customer-web npm run lint
	@docker-compose exec admin-dashboard npm run lint

type-check: ## Run TypeScript type checking
	@echo "Running TypeScript checks..."
	@docker-compose exec customer-web npm run type-check
	@docker-compose exec admin-dashboard npm run type-check

# Cleanup
clean: ## Clean up containers, volumes, and images
	@echo "Cleaning up Docker resources..."
	@docker-compose down -v --remove-orphans
	@docker system prune -f
	@echo "✓ Cleanup completed"

# Production Build (for testing)
build-prod: ## Build production images
	@echo "Building production images..."
	@docker-compose -f docker-compose.yml -f docker-compose.prod.yml build

# Kong Gateway Management
kong-reload: ## Reload Kong configuration
	@echo "Reloading Kong configuration..."
	@docker-compose exec kong kong reload
	@echo "✓ Kong configuration reloaded"

# Queue Management  
queue-work: ## Start queue workers for all services
	@echo "Starting queue workers..."
	@docker-compose exec -d auth-service php artisan queue:work
	@docker-compose exec -d booking-service php artisan queue:work  
	@docker-compose exec -d payment-service php artisan queue:work
	@docker-compose exec -d parking-service php artisan queue:work
	@docker-compose exec -d provider-service php artisan queue:work
	@docker-compose exec -d notification-service php artisan queue:work
	@docker-compose exec -d user-service php artisan queue:work
	@echo "✓ Queue workers started"

queue-restart: ## Restart queue workers
	@echo "Restarting queue workers..."
	@docker-compose exec auth-service php artisan queue:restart
	@docker-compose exec booking-service php artisan queue:restart
	@docker-compose exec payment-service php artisan queue:restart
	@docker-compose exec parking-service php artisan queue:restart
	@docker-compose exec provider-service php artisan queue:restart
	@docker-compose exec notification-service php artisan queue:restart
	@docker-compose exec user-service php artisan queue:restart
	@echo "✓ Queue workers restarted"

# Monitoring
stats: ## Show resource usage statistics
	@echo "Docker resource usage:"
	@docker stats --no-stream