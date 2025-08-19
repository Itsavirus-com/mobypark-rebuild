# Mobypark Platform

A modern parking booking and management platform built with microservices architecture.

## 🏗️ Architecture

This platform is built using a microservices architecture with the following components:

### Backend Services (Laravel 11 + Octane)
- **Auth Service** - User authentication and JWT token management
- **Booking Service** - Booking lifecycle and state management  
- **Payment Service** - Payment processing via Adyen
- **Parking Service** - Parking space management and search
- **Provider Service** - Third-party parking system integrations
- **Notification Service** - Multi-channel notifications (Email, SMS, Push)
- **User Service** - User profile and preference management

### Frontend Applications (Next.js 14)
- **Customer Web** - Public-facing customer application
- **Admin Dashboard** - Internal administration panel

### Infrastructure
- **Kong** - API Gateway with rate limiting and authentication
- **PostgreSQL** - Primary database with PostGIS for geo-queries
- **Redis** - Caching and session storage
- **RabbitMQ** - Message queue for async processing
- **Docker** - Containerization for development and deployment

## 🚀 Quick Start

### Prerequisites
- Docker and Docker Compose
- Git

### Setup

1. **Clone and setup the project:**
   ```bash
   git clone <repository-url>
   cd mobypark-rebuild
   make setup
   ```

2. **Edit environment variables:**
   ```bash
   # Edit .env file with your configuration
   cp .env.example .env
   ```

3. **Install dependencies and start services:**
   ```bash
   make install
   make up
   ```

4. **Run database migrations:**
   ```bash
   make db-migrate
   make db-seed
   ```

### Access the Platform

Once all services are running, you can access:

- **Customer Web App**: http://localhost:3000
- **Admin Dashboard**: http://localhost:3001  
- **API Gateway**: http://localhost:8000
- **Kong Admin**: http://localhost:8001
- **RabbitMQ Management**: http://localhost:15672 (mobypark/secret)
- **MailHog (Email Testing)**: http://localhost:8025

## 🛠️ Development

### Common Commands

```bash
# Start all services
make up

# View logs
make logs

# Run tests
make test

# Open service shell
make shell

# Database operations
make db-migrate
make db-seed
make db-refresh

# Code quality
make lint
make type-check
```

### Service Architecture

Each microservice follows Laravel best practices:

```
services/[service-name]/
├── app/
│   ├── Http/Controllers/     # API controllers
│   ├── Services/            # Business logic
│   ├── Repositories/        # Data access layer
│   ├── Models/              # Eloquent models
│   ├── Jobs/                # Queue jobs
│   └── Events/              # Event classes
├── database/
│   ├── migrations/          # Database migrations
│   └── seeders/             # Database seeders
├── routes/
│   ├── api.php              # API routes
│   └── graphql/             # GraphQL schema
└── tests/                   # PHPUnit tests
```

Frontend applications use Next.js 14 with App Router:

```
frontend/[app-name]/
├── src/
│   ├── app/                 # App Router pages
│   ├── components/          # React components  
│   ├── hooks/               # Custom React hooks
│   ├── services/            # API clients
│   ├── store/               # Zustand stores
│   └── types/               # TypeScript types
└── public/                  # Static assets
```

### Technology Stack

**Backend:**
- Laravel 11 with Octane (Swoole)
- PHP 8.3+
- PostgreSQL 15 with PostGIS
- Redis 7 for caching
- RabbitMQ for queuing
- Laravel Lighthouse for GraphQL

**Frontend:**
- Next.js 14 with App Router
- TypeScript
- Tailwind CSS + Shadcn/ui
- Zustand for state management
- TanStack Query for server state
- React Hook Form + Zod for forms

**Infrastructure:**
- Docker + Docker Compose
- Kong API Gateway
- AWS-compatible services

## 🔌 External Integrations

The platform integrates with various external services:

### Payment Processing
- **Adyen** - Primary payment gateway with manual capture
- Support for Credit Cards, iDeal, Klarna
- Automated payouts to parking owners

### Communication
- **Postmark** - Transactional email delivery
- **Vonage** - SMS notifications
- **Push Notifications** - Mobile app notifications

### Mapping & Location
- **Mapbox/Google Maps** - Interactive maps and geocoding

### Parking Providers
- **MOOV** - LPR and QR code access control
- **XPark** - JWT-based API integration
- **Axible** - Reservation management
- **IPParking** - SOAP-based integration  
- **Neonlink** - Gate control systems
- **Parkbee** - OAuth 2.0 integration

## 🧪 Testing

Run the test suite:

```bash
# All tests
make test

# Backend only
make test-api

# Frontend only  
make test-web
```

### Test Structure
- **Unit Tests** - Individual class/method testing
- **Feature Tests** - API endpoint testing
- **Integration Tests** - Service interaction testing
- **E2E Tests** - Full user journey testing

## 🚢 Deployment

### Development
```bash
make up
```

### Production Build
```bash
make build-prod
```

The platform is designed for deployment on:
- **AWS ECS with Fargate**
- **Kubernetes clusters**
- **Docker Swarm**

## 📚 API Documentation

### GraphQL Playground
Visit http://localhost:8000/graphql-playground when services are running.

### REST API
- Authentication: http://localhost:8000/api/v1/auth
- Bookings: http://localhost:8000/api/v1/bookings  
- Payments: http://localhost:8000/api/v1/payments
- Parkings: http://localhost:8000/api/v1/parkings
- Reseller API: http://localhost:8000/api/v1/reseller

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Quality Standards
- Follow PSR-12 for PHP code
- Use TypeScript for all frontend code
- Write tests for new features
- Run `make lint` before committing
- Follow conventional commit messages

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Check the documentation in `/docs`
- Review the C4 architecture document in `c4-model.md`

---

Built with ❤️ by the Mobypark team