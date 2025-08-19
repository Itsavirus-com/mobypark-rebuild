# Mobypark Platform C4 Architecture

## Executive Summary

Mobypark is a comprehensive parking booking and management platform that connects drivers with parking space owners. This document provides a complete C4 (Context, Container, Component, Code) architectural specification for rebuilding the platform using modern microservices architecture, containerization, and cloud-native technologies.

## Table of Contents

1. [System Overview](#system-overview)
2. [Level 1: System Context](#level-1-system-context)
3. [Level 2: Container Architecture](#level-2-container-architecture)
4. [Level 3: Component Design](#level-3-component-design)
5. [Level 4: Implementation Specifications](#level-4-implementation-specifications)
6. [Technology Stack](#technology-stack)
7. [Integration Specifications](#integration-specifications)
8. [Data Models](#data-models)
9. [Security Architecture](#security-architecture)
10. [Deployment Architecture](#deployment-architecture)
11. [Development Guidelines](#development-guidelines)

---

## System Overview

### Business Context

Mobypark operates as a marketplace connecting:

- **Drivers**: Users seeking parking spaces
- **Parking Owners**: Individuals/businesses offering parking spaces
- **Mobypark Admins**: Platform administrators
- **Resellers**: Third-party integrators via API

### Key Business Capabilities

1. **Parking Discovery**: Location-based search with filters
2. **Booking Management**: Real-time availability and reservations
3. **Payment Processing**: Multiple payment methods with owner payouts
4. **Access Control**: Integration with physical parking systems
5. **Communication**: Messaging between users
6. **Administration**: Platform management and analytics

---

## Level 1: System Context

### External Systems Integration

#### Payment Processing

- **Adyen**: Primary payment gateway
  - Manual capturing for security
  - Support for Credit Cards, iDeal, Klarna
  - Recurring payments for subscriptions
  - Automated payouts to parking owners

#### Communication Services

- **Postmark**: Transactional email delivery
  - Template-based emails with variable substitution
  - Delivery tracking and analytics
- **Vonage**: SMS notifications
  - Booking confirmations and reminders
  - Emergency notifications

#### Mapping & Location

- **Google Maps/Mapbox**:
  - Geocoding and reverse geocoding
  - Interactive maps with custom markers
  - Route optimization and directions

#### External Integrations

- **OpenAI**: Content translation services
- **Sentry**: Error monitoring and reporting
- **Slack**: Internal notifications and alerts

#### Parking Provider Integrations

Six major parking system integrations with varying protocols and capabilities (detailed in Integration Specifications).

---

## Level 2: Container Architecture

### Frontend Applications

#### Customer Web Application

```yaml
Technology Stack:
  Framework: Next.js 14 with App Router
  Styling: Tailwind CSS + Shadcn/ui
  State Management: Zustand
  Type Safety: TypeScript
  Build Tool: Turbopack
  Testing: Vitest + Testing Library

Key Features:
  - Server-side rendering for SEO
  - Progressive Web App capabilities
  - Real-time updates via WebSockets
  - Responsive design for mobile/desktop
  - Internationalization support
```

#### Admin Dashboard

```yaml
Technology Stack:
  Framework: Next.js 14 with App Router
  Styling: Tailwind CSS + Shadcn/ui
  Charts: Recharts or Chart.js
  Data Tables: React Table v8
  Forms: React Hook Form + Zod validation

Key Features:
  - Role-based access control
  - Real-time analytics dashboard
  - Bulk operations for data management
  - Export functionality for reports
  - Advanced filtering and search
```

### Backend Services Architecture

#### API Gateway (Kong)

```yaml
Responsibilities:
  - Request routing and load balancing
  - Authentication and authorization
  - Rate limiting and throttling
  - API versioning
  - Request/response transformation
  - Logging and monitoring

Configuration:
  - JWT token validation
  - Route-based permissions
  - Service discovery integration
  - Health check endpoints
```

#### Microservices Overview

##### Authentication Service

```yaml
Responsibilities:
  - User registration and login
  - JWT token management
  - Password reset workflows
  - Role-based access control (RBAC)
  - Session management
  - Multi-factor authentication

Database Schema:
  - users (id, email, phone, password_hash, roles)
  - roles (id, name, permissions)
  - user_roles (user_id, role_id)
  - password_resets (email, token, expires_at)
  - sessions (user_id, token, expires_at)
```

##### Booking Service

```yaml
Responsibilities:
  - Booking lifecycle management
  - Real-time availability checking
  - Booking state transitions
  - Cancellation policy enforcement
  - Overstay detection and billing
  - Booking analytics

State Machine: PENDING → CONFIRMED → ACTIVE → COMPLETED
  PENDING → CANCELLED
  CONFIRMED → CANCELLED (with policy checks)
  ACTIVE → OVERSTAY

Database Schema:
  - bookings (id, user_id, parking_id, start_time, end_time, status, price)
  - booking_states (booking_id, state, timestamp, metadata)
  - availability_slots (parking_id, date, start_time, end_time, available)
```

##### Payment Service

```yaml
Responsibilities:
  - Payment processing via Adyen
  - Refund management
  - Payout calculations for owners
  - Recurring payment handling
  - Payment dispute resolution
  - Financial reporting

Integration Patterns:
  - Webhook handling for payment events
  - Idempotency for payment operations
  - Retry mechanisms with exponential backoff
  - Payment reconciliation

Database Schema:
  - payments (id, booking_id, amount, currency, status, adyen_reference)
  - refunds (id, payment_id, amount, reason, status)
  - payouts (id, owner_id, amount, period, status)
```

##### Parking Service

```yaml
Responsibilities:
  - Parking space management
  - Location-based search with geo-indexing
  - Dynamic pricing algorithms
  - Amenity and feature management
  - Photo and document storage
  - Review and rating aggregation

Search Capabilities:
  - Geographic radius search
  - Advanced filtering (price, amenities, availability)
  - Sorting by relevance, price, distance, rating
  - Autocomplete for locations

Database Schema:
  - parkings (id, owner_id, title, description, location, price_per_hour)
  - parking_amenities (parking_id, amenity_type)
  - parking_photos (parking_id, photo_url, order)
  - parking_reviews (id, parking_id, user_id, rating, comment)
```

##### Provider Service

```yaml
Responsibilities:
  - Third-party parking system integrations
  - Access control coordination
  - Real-time synchronization
  - Error handling and retry logic
  - Provider-specific business logic
  - Webhook management

Architecture Pattern:
  - Adapter pattern for different providers
  - Factory pattern for provider selection
  - Circuit breaker for fault tolerance
  - Event-driven communication

Provider Adapters:
  - MOOV: LPR and QR code access
  - Axible: Reservation management
  - IPParking: SOAP-based integration
  - Neonlink: Gate control
  - XPark: JWT-based API
  - Parkbee: OAuth 2.0 integration
```

##### Notification Service

```yaml
Responsibilities:
  - Multi-channel notification delivery
  - Template management with variables
  - Internationalization support
  - Delivery tracking and analytics
  - Preference management
  - Batch notification processing

Channels:
  - Email via Postmark
  - SMS via Vonage
  - Push notifications
  - In-app notifications
  - Slack webhooks for internal alerts

Database Schema:
  - notification_templates (id, name, type, subject, body, variables)
  - notifications (id, user_id, type, channel, status, sent_at)
  - notification_preferences (user_id, type, email_enabled, sms_enabled)
```

##### User Service

```yaml
Responsibilities:
  - User profile management
  - Preference storage
  - Document verification
  - User analytics
  - Communication preferences
  - Data privacy compliance

Profile Features:
  - Personal information management
  - Vehicle registration
  - Payment method storage
  - Notification preferences
  - Privacy settings

Database Schema:
  - user_profiles (user_id, first_name, last_name, avatar_url, phone_verified)
  - user_vehicles (id, user_id, license_plate, make, model, color)
  - user_preferences (user_id, key, value)
```

### Data Layer

#### PostgreSQL Database (AWS RDS)

```yaml
Configuration:
  - Multi-AZ deployment for high availability
  - Read replicas for query performance
  - Automated backups with point-in-time recovery
  - Connection pooling via PgBouncer
  - SSL encryption for data in transit

Schema Design:
  - Normalized design with referential integrity
  - Indexed columns for performance
  - Audit trails for critical operations
  - Soft deletes for data retention
```

#### Redis Cache (AWS ElastiCache)

```yaml
Use Cases:
  - Session storage
  - Application-level caching
  - Rate limiting counters
  - Real-time data caching
  - Queue management

Configuration:
  - Cluster mode for scalability
  - Automatic failover
  - Encryption at rest and in transit
  - Memory optimization
```

#### File Storage (AWS S3)

```yaml
Buckets:
  - mobypark-assets: Public assets (logos, icons)
  - mobypark-uploads: User uploads (parking photos)
  - mobypark-documents: Private documents
  - mobypark-backups: Database backups

Features:
  - Lifecycle policies for cost optimization
  - CDN integration via CloudFront
  - Cross-origin resource sharing (CORS)
  - Server-side encryption
```

---

## Level 3: Component Design

### Backend Service Components

#### Authentication Service Components

```php
// Controllers
AuthController: handles registration, login, logout
PasswordResetController: manages password reset flow
TokenController: JWT token operations

// Services
UserRegistrationService: user creation logic
AuthenticationService: login validation
PasswordResetService: secure reset process
JWTService: token generation and validation
RoleService: RBAC implementation

// Repositories
UserRepository: user data access
RoleRepository: role and permission data
TokenRepository: token storage and validation

// Middleware
AuthMiddleware: request authentication
RoleMiddleware: permission checking
```

#### Booking Service Components

```php
// Controllers
BookingController: CRUD operations
AvailabilityController: real-time availability checks

// Services
BookingWorkflowService: state machine implementation
AvailabilityService: complex availability logic
CancellationService: policy enforcement
PricingService: dynamic pricing calculations

// State Machine
BookingStateMachine: handles state transitions
StateValidators: validation for each state
StateHandlers: business logic for transitions

// Event Handlers
BookingConfirmedHandler: post-confirmation logic
BookingCancelledHandler: cancellation cleanup
OverstayDetectedHandler: overstay processing
```

#### Payment Service Components

```php
// Controllers
PaymentController: payment processing
RefundController: refund management
PayoutController: owner payouts

// Services
AdyenPaymentService: Adyen integration
RefundService: refund logic
PayoutCalculationService: payout calculations
RecurringPaymentService: subscription handling

// Webhooks
AdyenWebhookHandler: payment event processing
PaymentEventProcessor: internal event handling

// Jobs
ProcessPayoutJob: automated payout processing
ReconcilePaymentsJob: payment reconciliation
```

### Frontend Component Architecture

#### Customer Web App Components

```typescript
// Pages
HomePage: landing page with search
SearchResultsPage: parking listings with map
ParkingDetailPage: detailed parking view
BookingFlowPage: multi-step booking process
UserDashboardPage: user account management

// Components
SearchWidget: location and date/time selection
ParkingCard: parking listing display
MapView: interactive map with markers
BookingForm: booking details and payment
ReviewSection: ratings and comments display

// Hooks
useAuth: authentication state management
useBooking: booking flow state
useMap: map interaction logic
usePayment: payment processing

// Services
apiClient: GraphQL/REST API communication
authService: authentication management
cacheService: local data caching
socketService: real-time updates
```

#### Admin Dashboard Components

```typescript
// Pages
DashboardPage: analytics overview
UserManagementPage: user administration
ParkingManagementPage: parking administration
BookingManagementPage: booking operations
ContentManagementPage: CMS functionality

// Components
DataTable: sortable, filterable tables
AnalyticsChart: various chart types
FormBuilder: dynamic form generation
FileUploader: multi-file upload
ActionButtons: bulk operation controls

// Services
adminApiService: admin-specific API calls
reportingService: data aggregation
exportService: data export functionality
```

---

## Level 4: Implementation Specifications

### API Design Standards

#### GraphQL Schema (Laravel Lighthouse)

```graphql
type User {
  id: ID!
  email: String!
  phone: String
  profile: UserProfile
  bookings: [Booking!]!
  parkings: [Parking!]!
  roles: [Role!]!
}

type Parking {
  id: ID!
  title: String!
  description: String
  location: Location!
  pricePerHour: Float!
  amenities: [Amenity!]!
  photos: [String!]!
  availability: AvailabilityResponse
  reviews: ReviewConnection
  owner: User!
}

type Booking {
  id: ID!
  parking: Parking!
  user: User!
  startTime: DateTime!
  endTime: DateTime!
  status: BookingStatus!
  totalPrice: Float!
  accessCode: String
  digitalButton: DigitalButtonResponse
}

input BookingInput {
  parkingId: ID!
  startTime: DateTime!
  endTime: DateTime!
  discountCode: String
}

type Mutation {
  register(input: RegisterInput!): AuthResponse
  login(input: LoginInput!): AuthResponse
  createBooking(input: BookingInput!): BookingResponse
  processPayment(input: PaymentInput!): PaymentResponse
}

type Subscription {
  bookingUpdated(userId: ID!): Booking
  availabilityChanged(parkingId: ID!): AvailabilityResponse
  notificationReceived(userId: ID!): Notification
}
```

#### REST API Endpoints

```yaml
Authentication: POST /api/v1/auth/register
  POST /api/v1/auth/login
  POST /api/v1/auth/logout
  POST /api/v1/auth/refresh
  POST /api/v1/auth/forgot-password
  POST /api/v1/auth/reset-password

Parkings: GET /api/v1/parkings/search
  GET /api/v1/parkings/{id}
  POST /api/v1/parkings
  PUT /api/v1/parkings/{id}
  DELETE /api/v1/parkings/{id}
  GET /api/v1/parkings/{id}/availability

Bookings: GET /api/v1/bookings
  POST /api/v1/bookings
  GET /api/v1/bookings/{id}
  PUT /api/v1/bookings/{id}/cancel
  POST /api/v1/bookings/{id}/extend

Payments: POST /api/v1/payments/process
  POST /api/v1/payments/refund
  GET /api/v1/payments/history
  POST /api/v1/webhooks/adyen

Reseller API: GET /api/v1/reseller/parkings
  POST /api/v1/reseller/bookings
  GET /api/v1/reseller/bookings/{id}
  POST /api/v1/reseller/access/{bookingId}
```

### Database Schema Design

#### Core Tables

```sql
-- Users and Authentication
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    email_verified_at TIMESTAMP,
    phone_verified_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(50) UNIQUE NOT NULL,
    permissions JSONB NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_roles (
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    role_id UUID REFERENCES roles(id) ON DELETE CASCADE,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, role_id)
);

-- Parkings
CREATE TABLE parkings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    address TEXT NOT NULL,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    price_per_hour DECIMAL(8, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'EUR',
    status VARCHAR(20) DEFAULT 'active',
    provider_type VARCHAR(50),
    provider_config JSONB,
    amenities JSONB,
    rules JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_parkings_location ON parkings USING GIST (
    ll_to_earth(latitude, longitude)
);

-- Bookings
CREATE TABLE bookings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    parking_id UUID REFERENCES parkings(id) ON DELETE CASCADE,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    total_price DECIMAL(10, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'EUR',
    access_code VARCHAR(100),
    provider_reference VARCHAR(255),
    metadata JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Payments
CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_id UUID REFERENCES bookings(id) ON DELETE CASCADE,
    amount DECIMAL(10, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'EUR',
    status VARCHAR(20) NOT NULL,
    payment_method VARCHAR(50),
    adyen_reference VARCHAR(255),
    metadata JSONB,
    processed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Provider Integration Specifications

#### MOOV Integration

```php
class MOOVAdapter implements ProviderAdapterInterface
{
    private string $baseUrl;
    private string $username;
    private string $password;

    public function checkAvailability(Parking $parking, Carbon $startTime, Carbon $endTime): bool
    {
        // Implementation for MOOV availability check
    }

    public function createReservation(Booking $booking): ProviderReservation
    {
        // Create exemption with time period
        // Generate LPR entry for license plate
        // Create QR code for backup access
    }

    public function cancelReservation(Booking $booking): bool
    {
        // Remove exemption
        // Invalidate QR code
    }

    public function generateAccessCode(Booking $booking): string
    {
        // Generate QR code or LPR configuration
    }
}
```

#### XPark Integration (JWT with Token Renewal)

```php
class XParkAdapter implements ProviderAdapterInterface
{
    private string $baseUrl;
    private string $clientId;
    private string $clientSecret;
    private ?string $accessToken = null;
    private ?Carbon $tokenExpiry = null;

    private function ensureValidToken(): void
    {
        if (!$this->accessToken || $this->tokenExpiry->isPast()) {
            $this->refreshToken();
        }
    }

    private function refreshToken(): void
    {
        $response = Http::post($this->baseUrl . '/auth/token', [
            'client_id' => $this->clientId,
            'client_secret' => $this->clientSecret,
            'grant_type' => 'client_credentials'
        ]);

        $data = $response->json();
        $this->accessToken = $data['access_token'];
        $this->tokenExpiry = now()->addSeconds($data['expires_in'] - 300); // 5 min buffer
    }

    public function createReservation(Booking $booking): ProviderReservation
    {
        $this->ensureValidToken();

        $response = Http::withToken($this->accessToken)->post($this->baseUrl . '/reservations', [
            'product_uuid' => $booking->parking->provider_config['product_uuid'],
            'start_time' => $booking->start_time->toISOString(),
            'end_time' => $booking->end_time->toISOString(),
            'license_plate' => $booking->user->license_plate
        ]);

        return new ProviderReservation($response->json());
    }
}
```

### Security Implementation

#### JWT Authentication

```php
class JWTService
{
    public function generateToken(User $user): string
    {
        $payload = [
            'sub' => $user->id,
            'email' => $user->email,
            'roles' => $user->roles->pluck('name'),
            'iat' => now()->timestamp,
            'exp' => now()->addHours(24)->timestamp
        ];

        return JWT::encode($payload, config('app.jwt_secret'), 'HS256');
    }

    public function validateToken(string $token): ?User
    {
        try {
            $payload = JWT::decode($token, new Key(config('app.jwt_secret'), 'HS256'));
            return User::find($payload->sub);
        } catch (Exception $e) {
            return null;
        }
    }
}
```

#### Permission System

```php
class PermissionManager
{
    public function userCan(User $user, string $permission): bool
    {
        return $user->roles
            ->flatMap(fn($role) => $role->permissions)
            ->contains($permission);
    }

    public function requirePermission(string $permission): void
    {
        if (!$this->userCan(auth()->user(), $permission)) {
            abort(403, 'Insufficient permissions');
        }
    }
}
```

---

## Technology Stack

### Frontend Technologies

```yaml
Core Framework:
  - Next.js 14 with App Router
  - TypeScript for type safety
  - Tailwind CSS for styling
  - Shadcn/ui for component library

State Management:
  - Zustand for client state
  - TanStack Query for server state
  - React Hook Form for form state

Development Tools:
  - ESLint + Prettier for code quality
  - Husky for git hooks
  - Jest + Testing Library for testing
  - Storybook for component development
```

### Backend Technologies

```yaml
Core Framework:
  - Laravel 11 with Octane (Swoole/RoadRunner)
  - PHP 8.3+
  - Lighthouse GraphQL
  - Laravel Echo for WebSockets

Database & Cache:
  - PostgreSQL 15+ (AWS RDS)
  - Redis 7+ (AWS ElastiCache)
  - Connection pooling with PgBouncer

Queue & Events:
  - RabbitMQ for message queuing
  - Laravel Horizon for queue monitoring
  - Event-driven architecture
```

### Infrastructure

```yaml
Cloud Platform: AWS
Containerization: Docker + Docker Compose
Orchestration: AWS ECS with Fargate
Load Balancing: Application Load Balancer
CDN: CloudFront
Monitoring: CloudWatch + Sentry
CI/CD: GitHub Actions
IaC: Terraform
```

---

## Integration Specifications

### Adyen Payment Integration

#### Payment Flow

```php
class AdyenPaymentService
{
    public function createPayment(Booking $booking, array $paymentData): PaymentResponse
    {
        $request = [
            'amount' => [
                'currency' => $booking->currency,
                'value' => $booking->total_price * 100 // Convert to cents
            ],
            'reference' => $booking->id,
            'paymentMethod' => $paymentData['paymentMethod'],
            'returnUrl' => route('payment.return', $booking->id),
            'merchantAccount' => config('adyen.merchant_account'),
            'capture' => false, // Manual capture for security
            'metadata' => [
                'booking_id' => $booking->id,
                'user_id' => $booking->user_id
            ]
        ];

        $response = $this->adyenClient->checkout->payments($request);

        return new PaymentResponse($response);
    }

    public function capturePayment(Payment $payment): bool
    {
        $request = [
            'amount' => [
                'currency' => $payment->currency,
                'value' => $payment->amount * 100
            ],
            'reference' => $payment->booking_id
        ];

        $response = $this->adyenClient->checkout->paymentsCapture(
            $payment->adyen_reference,
            $request
        );

        return $response['status'] === 'received';
    }
}
```

#### Webhook Handling

```php
class AdyenWebhookController extends Controller
{
    public function handle(Request $request)
    {
        $notification = $request->all();

        // Verify webhook signature
        if (!$this->verifySignature($notification)) {
            return response()->json(['error' => 'Invalid signature'], 401);
        }

        $eventType = $notification['eventCode'];
        $reference = $notification['merchantReference'];

        match($eventType) {
            'AUTHORISATION' => $this->handleAuthorisation($notification),
            'CAPTURE' => $this->handleCapture($notification),
            'REFUND' => $this->handleRefund($notification),
            'CANCELLATION' => $this->handleCancellation($notification),
            default => Log::warning("Unhandled Adyen event: {$eventType}")
        };

        return response()->json(['notificationResponse' => '[accepted]']);
    }
}
```

### Email Template System

#### Dynamic Template Engine

```php
class EmailTemplateService
{
    public function renderTemplate(string $templateName, array $variables): string
    {
        $template = NotificationTemplate::where('name', $templateName)->first();

        $content = $template->body;

        // Replace variables with values
        foreach ($variables as $key => $value) {
            $content = str_replace("{{ {$key} }}", $value, $content);
        }

        // Handle translations
        if ($variables['locale'] ?? null) {
            $content = $this->translateContent($content, $variables['locale']);
        }

        return $content;
    }

    private function translateContent(string $content, string $locale): string
    {
        if ($locale === 'en') {
            return $content;
        }

        // Use OpenAI for translation
        $response = OpenAI::chat()->create([
            'model' => 'gpt-4',
            'messages' => [
                [
                    'role' => 'system',
                    'content' => "Translate the following email content to {$locale}. Maintain HTML formatting and variable placeholders exactly as they are."
                ],
                ['role' => 'user', 'content' => $content]
            ]
        ]);

        return $response->choices[0]->message->content;
    }
}
```

---

## Data Models

### User Stories to Features Mapping

#### Driver Features

```yaml
Search & Discovery:
  - Location-based search with radius
  - Date/time availability filtering
  - Advanced filters (price, amenities, rating)
  - Map view with clustering
  - Saved searches and favorites

Booking Management:
  - Real-time booking flow
  - Payment integration (CC, iDeal, Klarna)
  - Booking confirmation with access details
  - Booking modifications and cancellations
  - Overstay handling and billing

Communication:
  - Messaging with parking owners
  - Email/SMS notifications
  - In-app notification center
  - Push notifications for mobile

Profile Management:
  - Personal information editing
  - Vehicle registration
  - Payment method management
  - Booking history and receipts
```

#### Owner Features

```yaml
Parking Management:
  - Create/edit parking listings
  - Photo and description management
  - Pricing and availability settings
  - Amenity configuration
  - Provider integration setup

Revenue Management:
  - Booking analytics and reporting
  - Payout tracking and history
  - Revenue optimization insights
  - Tax reporting support

Guest Communication:
  - Message center with drivers
  - Booking approval/rejection
  - Guest access management
  - Review and rating responses
```

#### Admin Features

```yaml
Platform Management:
  - User account administration
  - Parking approval workflow
  - Content management system
  - System configuration
  - Audit logging

Analytics & Reporting:
  - Revenue and usage analytics
  - User behavior insights
  - Performance monitoring
  - Custom report generation
  - Data export capabilities

Customer Support:
  - Support ticket management
  - Refund processing
  - Dispute resolution
  - Communication templates
  - Escalation workflows
```

---

## Security Architecture

### Authentication & Authorization

```yaml
Multi-Factor Authentication:
  - Email verification required
  - SMS verification for phone numbers
  - Optional TOTP for admin accounts
  - Biometric authentication for mobile

Session Management:
  - JWT tokens with refresh capability
  - Secure session storage in Redis
  - Automatic session cleanup
  - Device tracking and management

Password Security:
  - Bcrypt hashing with salt
  - Password strength requirements
  - Breach detection via HaveIBeenPwned
  - Regular password expiry for admins
```

### Data Protection

```yaml
Encryption:
  - AES-256 for sensitive data at rest
  - TLS 1.3 for data in transit
  - Field-level encryption for PII
  - Key rotation policies

Privacy Compliance:
  - GDPR compliance framework
  - Data retention policies
  - Right to be forgotten implementation
  - Consent management
  - Privacy policy automation
```

### API Security

```yaml
Rate Limiting:
  - User-based rate limits
  - API endpoint specific limits
  - IP-based protection
  - Distributed rate limiting with Redis

Input Validation:
  - Request schema validation
  - SQL injection prevention
  - XSS protection
  - CSRF tokens
  - File upload security
```

---

## Deployment Architecture

### Containerization Strategy

#### Dockerfile Example

```dockerfile
# Multi-stage build for Laravel
FROM php:8.3-fpm-alpine AS base

# Install dependencies
RUN apk add --no-cache \
    postgresql-dev \
    redis \
    nginx \
    supervisor

# Install PHP extensions
RUN docker-php-ext-install pdo_pgsql redis

FROM base AS production

# Copy application code
COPY . /var/www/html
WORKDIR /var/www/html

# Install Composer dependencies
RUN composer install --no-dev --optimize-autoloader

# Configure Octane
RUN php artisan octane:install --server=swoole

EXPOSE 8000
CMD ["php", "artisan", "octane:start", "--host=0.0.0.0", "--port=8000"]
```

#### Docker Compose for Development

```yaml
version: "3.8"

services:
  app:
    build: .
    ports:
      - "8000:8000"
    environment:
      - APP_ENV=local
      - DB_HOST=postgres
      - REDIS_HOST=redis
    depends_on:
      - postgres
      - redis
      - rabbitmq

  postgres:
    image: postgres:15-alpine
    environment:
      POSTGRES_DB: mobypark
      POSTGRES_USER: mobypark
      POSTGRES_PASSWORD: secret
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    volumes:
      - redis_data:/data

  rabbitmq:
    image: rabbitmq:3-management-alpine
    ports:
      - "15672:15672"
    environment:
      RABBITMQ_DEFAULT_USER: mobypark
      RABBITMQ_DEFAULT_PASS: secret

volumes:
  postgres_data:
  redis_data:
```

### AWS Infrastructure (Terraform)

#### ECS Cluster Configuration

```hcl
resource "aws_ecs_cluster" "mobypark" {
  name = "mobypark-cluster"

  capacity_providers = ["FARGATE"]

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

resource "aws_ecs_service" "api" {
  name            = "mobypark-api"
  cluster         = aws_ecs_cluster.mobypark.id
  task_definition = aws_ecs_task_definition.api.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [aws_security_group.api.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.api.arn
    container_name   = "api"
    container_port   = 8000
  }
}

resource "aws_ecs_task_definition" "api" {
  family                   = "mobypark-api"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = 512
  memory                   = 1024
  execution_role_arn       = aws_iam_role.ecs_execution.arn
  task_role_arn           = aws_iam_role.ecs_task.arn

  container_definitions = jsonencode([
    {
      name  = "api"
      image = "${var.ecr_repository_url}:latest"

      portMappings = [
        {
          containerPort = 8000
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "APP_ENV"
          value = "production"
        }
      ]

      secrets = [
        {
          name      = "DB_PASSWORD"
          valueFrom = aws_ssm_parameter.db_password.arn
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.api.name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "ecs"
        }
      }
    }
  ])
}
```

### CI/CD Pipeline (GitHub Actions)

```yaml
name: Deploy to Production

on:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup PHP
        uses: shivammathur/setup-php@v2
        with:
          php-version: 8.3
          extensions: pdo, pgsql, redis

      - name: Install dependencies
        run: composer install

      - name: Run tests
        run: php artisan test

      - name: Run static analysis
        run: vendor/bin/phpstan analyse

  deploy:
    needs: test
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'

    steps:
      - uses: actions/checkout@v4

      - name: Configure AWS credentials
        uses: aws-actions/configure-aws-credentials@v4
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: eu-west-1

      - name: Login to Amazon ECR
        uses: aws-actions/amazon-ecr-login@v2

      - name: Build and push Docker image
        run: |
          docker build -t mobypark-api .
          docker tag mobypark-api:latest $ECR_REPOSITORY:latest
          docker push $ECR_REPOSITORY:latest

      - name: Deploy to ECS
        run: |
          aws ecs update-service \
            --cluster mobypark-cluster \
            --service mobypark-api \
            --force-new-deployment
```

---

## Development Guidelines

### Code Quality Standards

#### PHP Standards (PSR-12 + Laravel)

```php
<?php

declare(strict_types=1);

namespace App\Services\Booking;

use App\Models\Booking;
use App\Models\Parking;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

final class AvailabilityService
{
    public function __construct(
        private BookingRepository $bookingRepository,
        private ParkingRepository $parkingRepository
    ) {}

    public function checkAvailability(
        Parking $parking,
        Carbon $startTime,
        Carbon $endTime
    ): bool {
        return DB::transaction(function () use ($parking, $startTime, $endTime) {
            $conflictingBookings = $this->bookingRepository
                ->findConflictingBookings($parking, $startTime, $endTime);

            return $conflictingBookings->isEmpty();
        });
    }

    /**
     * Get available time slots for a parking space on a given date.
     *
     * @return array<int, array{start: Carbon, end: Carbon}>
     */
    public function getAvailableSlots(Parking $parking, Carbon $date): array
    {
        $dayStart = $date->copy()->startOfDay();
        $dayEnd = $date->copy()->endOfDay();

        $bookedSlots = $this->bookingRepository
            ->getBookedSlotsForDate($parking, $date);

        return $this->calculateAvailableSlots($dayStart, $dayEnd, $bookedSlots);
    }
}
```

#### TypeScript Standards

```typescript
// types/booking.ts
export interface Booking {
  readonly id: string;
  readonly parkingId: string;
  readonly userId: string;
  readonly startTime: Date;
  readonly endTime: Date;
  readonly status: BookingStatus;
  readonly totalPrice: number;
  readonly currency: string;
}

export type BookingStatus =
  | 'pending'
  | 'confirmed'
  | 'active'
  | 'completed'
  | 'cancelled';

// hooks/useBooking.ts
export const useBooking = (bookingId: string) => {
  return useQuery({
    queryKey: ['booking', bookingId],
    queryFn: () => apiClient.getBooking(bookingId),
    staleTime: 1000 * 60 * 5, // 5 minutes
  });
};

// components/BookingCard.tsx
interface BookingCardProps {
  booking: Booking;
  onCancel?: (bookingId: string) => void;
}

export const BookingCard: React.FC<BookingCardProps> = ({
  booking,
  onCancel
}) => {
  const { mutate: cancelBooking, isLoading } = useMutation({
    mutationFn: (id: string) => apiClient.cancelBooking(id),
    onSuccess: () => {
      queryClient.invalidateQueries(['bookings']);
      onCancel?.(booking.id);
    },
  });

  return (
    <Card className="p-4">
      <div className="flex justify-between items-center">
        <div>
          <h3 className="font-semibold">{booking.parking.title}</h3>
          <p className="text-sm text-gray-600">
            {format(booking.startTime, 'PPp')} - {format(booking.endTime, 'p')}
          </p>
        </div>
        <div className="flex items-center gap-2">
          <Badge variant={getStatusVariant(booking.status)}>
            {booking.status}
          </Badge>
          {booking.status === 'confirmed' && (
            <Button
              variant="outline"
              size="sm"
              onClick={() => cancelBooking(booking.id)}
              disabled={isLoading}
            >
              {isLoading ? 'Cancelling...' : 'Cancel'}
            </Button>
          )}
        </div>
      </div>
    </Card>
  );
};
```

### Testing Strategy

#### Backend Testing (PHPUnit)

```php
<?php

namespace Tests\Feature\Services;

use App\Models\Booking;
use App\Models\Parking;
use App\Models\User;
use App\Services\Booking\BookingService;
use Carbon\Carbon;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class BookingServiceTest extends TestCase
{
    use RefreshDatabase;

    private BookingService $bookingService;

    protected function setUp(): void
    {
        parent::setUp();
        $this->bookingService = app(BookingService::class);
    }

    /** @test */
    public function it_can_create_a_booking_successfully(): void
    {
        // Arrange
        $user = User::factory()->create();
        $parking = Parking::factory()->create();
        $startTime = Carbon::tomorrow()->hour(10);
        $endTime = $startTime->copy()->addHours(2);

        // Act
        $booking = $this->bookingService->createBooking(
            user: $user,
            parking: $parking,
            startTime: $startTime,
            endTime: $endTime
        );

        // Assert
        $this->assertInstanceOf(Booking::class, $booking);
        $this->assertEquals('pending', $booking->status);
        $this->assertEquals($user->id, $booking->user_id);
        $this->assertEquals($parking->id, $booking->parking_id);

        $this->assertDatabaseHas('bookings', [
            'id' => $booking->id,
            'status' => 'pending'
        ]);
    }

    /** @test */
    public function it_prevents_overlapping_bookings(): void
    {
        // Arrange
        $parking = Parking::factory()->create();
        $startTime = Carbon::tomorrow()->hour(10);
        $endTime = $startTime->copy()->addHours(2);

        // Create first booking
        Booking::factory()->create([
            'parking_id' => $parking->id,
            'start_time' => $startTime,
            'end_time' => $endTime,
            'status' => 'confirmed'
        ]);

        // Act & Assert
        $this->expectException(BookingConflictException::class);

        $this->bookingService->createBooking(
            user: User::factory()->create(),
            parking: $parking,
            startTime: $startTime->copy()->addMinutes(30),
            endTime: $endTime->copy()->addMinutes(30)
        );
    }
}
```

#### Frontend Testing (Vitest + Testing Library)

```typescript
// components/__tests__/BookingCard.test.tsx
import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { BookingCard } from '../BookingCard';
import { createMockBooking } from '../../__mocks__/booking';
import { apiClient } from '../../services/apiClient';

vi.mock('../../services/apiClient');

const createWrapper = () => {
  const queryClient = new QueryClient({
    defaultOptions: { queries: { retry: false } },
  });

  return ({ children }: { children: React.ReactNode }) => (
    <QueryClientProvider client={queryClient}>
      {children}
    </QueryClientProvider>
  );
};

describe('BookingCard', () => {
  it('renders booking information correctly', () => {
    const booking = createMockBooking({
      status: 'confirmed',
      parking: { title: 'Test Parking' },
      startTime: new Date('2024-01-15T10:00:00Z'),
      endTime: new Date('2024-01-15T12:00:00Z'),
    });

    render(<BookingCard booking={booking} />, { wrapper: createWrapper() });

    expect(screen.getByText('Test Parking')).toBeInTheDocument();
    expect(screen.getByText(/January 15, 2024/)).toBeInTheDocument();
    expect(screen.getByText('confirmed')).toBeInTheDocument();
  });

  it('calls onCancel when cancel button is clicked', async () => {
    const booking = createMockBooking({ status: 'confirmed' });
    const onCancel = vi.fn();

    vi.mocked(apiClient.cancelBooking).mockResolvedValue({ success: true });

    render(
      <BookingCard booking={booking} onCancel={onCancel} />,
      { wrapper: createWrapper() }
    );

    fireEvent.click(screen.getByText('Cancel'));

    await waitFor(() => {
      expect(apiClient.cancelBooking).toHaveBeenCalledWith(booking.id);
      expect(onCancel).toHaveBeenCalledWith(booking.id);
    });
  });
});
```

### Performance Optimization

#### Database Optimization

```php
// Use database indexes effectively
Schema::table('bookings', function (Blueprint $table) {
    $table->index(['parking_id', 'start_time', 'end_time']);
    $table->index(['user_id', 'status']);
    $table->index(['status', 'created_at']);
});

// Eager loading to prevent N+1 queries
$bookings = Booking::with(['parking', 'user', 'payments'])
    ->where('status', 'active')
    ->get();

// Use database transactions for consistency
DB::transaction(function () use ($booking, $payment) {
    $booking->update(['status' => 'confirmed']);
    $payment->update(['status' => 'captured']);

    event(new BookingConfirmed($booking));
});
```

#### Caching Strategy

```php
// Repository with caching
class ParkingRepository
{
    public function findNearby(float $lat, float $lng, int $radius): Collection
    {
        $cacheKey = "parkings:nearby:{$lat}:{$lng}:{$radius}";

        return Cache::remember($cacheKey, 300, function () use ($lat, $lng, $radius) {
            return Parking::selectRaw("
                *,
                earth_distance(
                    ll_to_earth(?, ?),
                    ll_to_earth(latitude, longitude)
                ) as distance
            ", [$lat, $lng])
            ->whereRaw("
                earth_distance(
                    ll_to_earth(?, ?),
                    ll_to_earth(latitude, longitude)
                ) < ?
            ", [$lat, $lng, $radius])
            ->orderBy('distance')
            ->limit(50)
            ->get();
        });
    }
}
```

#### Frontend Performance

```typescript
// Component memoization
export const ParkingCard = React.memo<ParkingCardProps>(({ parking }) => {
  return (
    <Card>
      {/* Component content */}
    </Card>
  );
});

// Virtual scrolling for large lists
import { FixedSizeList as List } from 'react-window';

export const ParkingList: React.FC<{ parkings: Parking[] }> = ({ parkings }) => {
  const Row = ({ index, style }: { index: number; style: React.CSSProperties }) => (
    <div style={style}>
      <ParkingCard parking={parkings[index]} />
    </div>
  );

  return (
    <List
      height={600}
      itemCount={parkings.length}
      itemSize={200}
      width="100%"
    >
      {Row}
    </List>
  );
};

// Optimistic updates
const useBookingMutation = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: createBooking,
    onMutate: async (newBooking) => {
      await queryClient.cancelQueries(['bookings']);

      const previousBookings = queryClient.getQueryData(['bookings']);

      queryClient.setQueryData(['bookings'], (old: Booking[]) => [
        ...old,
        { ...newBooking, id: 'temp-id', status: 'pending' }
      ]);

      return { previousBookings };
    },
    onError: (err, newBooking, context) => {
      queryClient.setQueryData(['bookings'], context?.previousBookings);
    },
    onSettled: () => {
      queryClient.invalidateQueries(['bookings']);
    },
  });
};
```

---

## Conclusion

This C4 architecture specification provides a comprehensive blueprint for rebuilding the Mobypark platform with modern technologies and best practices. The microservices architecture ensures scalability, maintainability, and fault tolerance, while the detailed specifications enable agentic AI to understand and implement the system effectively.

Key architectural decisions:

1. **Microservices**: Separate concerns and enable independent scaling
2. **Event-driven**: Loose coupling between services
3. **API-first**: GraphQL and REST APIs for flexibility
4. **Cloud-native**: AWS infrastructure with containerization
5. **Security-focused**: Comprehensive security measures
6. **Performance-optimized**: Caching, indexing, and optimization strategies

The platform is designed to handle the complex requirements of a parking marketplace while maintaining code quality, security, and performance standards suitable for a production environment.
