# User Service Implementation Plan

## Overview

User Service adalah microservice yang bertanggung jawab untuk mengelola autentikasi, autorisasi, dan manajemen profil pengguna dalam aplikasi e-commerce Azem-Byte. Service ini dibangun menggunakan Node.js dengan Express framework dan menyediakan sistem authentication yang aman dengan JWT.

## Technology Stack

- **Language**: Node.js 20 LTS + TypeScript
- **Framework**: Express.js
- **Database**: PostgreSQL with Prisma ORM
- **Authentication**: JWT + bcrypt + OAuth2
- **Validation**: Joi / Zod
- **Email Service**: Nodemailer + SendGrid
- **Cache**: Redis
- **Testing**: Jest + Supertest
- **Documentation**: Swagger/OpenAPI
- **Tracing**: OpenTelemetry SDK with W3C TraceContext propagation

## Implementation Tasks

### Phase 1: Project Setup & Foundation

- [ ] Initialize Node.js project with TypeScript
- [ ] Setup Express.js with middleware architecture
- [ ] Configure TypeScript with strict mode
- [ ] Setup project structure (controllers, services, repositories)
- [ ] Configure environment variables with dotenv
- [ ] Setup logging with Winston
- [ ] Create error handling middleware
- [ ] Setup Docker configuration

### Phase 2: Database Design & Setup

- [ ] Design user database schema
- [ ] Setup Prisma ORM configuration
- [ ] Create user model with fields (id, email, username, password, etc.)
- [ ] Design address schema for multiple addresses
- [ ] Create roles and permissions tables
- [ ] Setup database migrations
- [ ] Configure Prisma database connection pooling
- [ ] Create seed data for development

### Phase 3: Authentication Implementation

- [ ] Implement user registration endpoint
- [ ] Create email verification system
- [ ] Build login endpoint with JWT generation
- [ ] Implement password hashing with bcrypt
- [ ] Create refresh token mechanism
- [ ] Add logout functionality
- [ ] Implement remember me feature
- [ ] Setup session management

### Phase 4: OAuth2 Integration

- [ ] Setup OAuth2 strategy architecture
- [ ] Implement Google OAuth integration
- [ ] Add Facebook OAuth support
- [ ] Create GitHub OAuth integration
- [ ] Build OAuth account linking
- [ ] Handle OAuth error scenarios
- [ ] Implement OAuth profile mapping
- [ ] Add OAuth token management

### Phase 5: User Profile Management

- [ ] Create get profile endpoint
- [ ] Implement update profile functionality
- [ ] Add profile picture upload
- [ ] Create change password endpoint
- [ ] Implement email change with verification
- [ ] Add phone number verification
- [ ] Create account deletion endpoint
- [ ] Implement profile privacy settings

### Phase 6: Address Management

- [ ] Create address CRUD endpoints
- [ ] Implement multiple addresses per user
- [ ] Add default address selection
- [ ] Create address validation
- [ ] Implement address autocomplete
- [ ] Add shipping address management
- [ ] Create billing address handling
- [ ] Implement address sharing between orders

### Phase 7: Password Management

- [ ] Implement forgot password flow
- [ ] Create password reset tokens
- [ ] Build password reset endpoint
- [ ] Add password strength validation
- [ ] Implement password history
- [ ] Create password expiry policies
- [ ] Add two-factor authentication setup
- [ ] Implement backup codes generation

### Phase 8: Authorization & Permissions

- [ ] Implement role-based access control (RBAC)
- [ ] Create permission management system
- [ ] Build role assignment endpoints
- [ ] Implement permission checking middleware
- [ ] Add dynamic permission loading
- [ ] Create admin user management
- [ ] Implement API key generation
- [ ] Add scope-based authorization

### Phase 8.5: Kong Authentication Integration

- [ ] Implement Kong header-based authentication middleware
- [ ] Create JWT token generation with proper claims (iss: azem-byte-issuer)
- [ ] Build session management with Redis for token revocation
- [ ] Add user context extraction from Kong headers (X-User-ID, X-User-Roles)
- [ ] Implement authentication middleware for protected endpoints
- [ ] Create JWT secret configuration for Kong compatibility
- [ ] Add token refresh mechanism
- [ ] Build logout with session cleanup

### Phase 8.6: Service-to-Service Integration

- [ ] Implement internal Cart Service integration
- [ ] Create token validation APIs for other services
- [ ] Build user profile APIs for internal services
- [ ] Add cart merge functionality
- [ ] Implement service authentication middleware
- [ ] Create correlation ID tracking
- [ ] Add internal API rate limiting
- [ ] Build service discovery integration

### Phase 9: Security Features

- [ ] Implement rate limiting per endpoint
- [ ] Add brute force protection
- [ ] Create account lockout mechanism
- [ ] Implement CAPTCHA integration
- [ ] Add suspicious activity detection
- [ ] Create security event logging
- [ ] Implement IP whitelisting
- [ ] Add device fingerprinting

### Phase 10: Email Integration

- [ ] Setup email service architecture
- [ ] Create email templates (welcome, verification, reset)
- [ ] Implement email queue with Redis
- [ ] Add email delivery tracking
- [ ] Create unsubscribe mechanism
- [ ] Implement email preferences
- [ ] Add email bounce handling
- [ ] Setup email analytics

### Phase 11: API Documentation

- [ ] Setup Swagger/OpenAPI configuration
- [ ] Document all endpoints
- [ ] Add request/response examples
- [ ] Create authentication documentation
- [ ] Document error responses
- [ ] Add API versioning docs
- [ ] Create integration guide
- [ ] Generate API client SDKs

### Phase 12: Testing Implementation

- [ ] Setup Jest configuration
- [ ] Write unit tests for services
- [ ] Create integration tests for APIs
- [ ] Implement authentication tests
- [ ] Add security testing
- [ ] Create load testing scenarios
- [ ] Implement contract testing
- [ ] Setup test data factories

### Phase 13: Performance Optimization

- [ ] Implement query optimization
- [ ] Add database indexing
- [ ] Setup Redis caching for sessions
- [ ] Implement user data caching
- [ ] Configure Istio DestinationRules for gRPC traffic management
- [ ] Create batch operations
- [ ] Implement pagination optimization
- [ ] Add response compression

### Phase 14: Monitoring & Observability

- [ ] Setup structured logging
- [ ] Implement metrics collection
- [ ] Setup OpenTelemetry SDK with W3C TraceContext propagation
- [ ] Configure OTLP exporter for Jaeger/Zipkin
- [ ] Implement automatic instrumentation for Express.js
- [ ] Add manual spans for business operations
- [ ] Configure W3C Trace Context headers (traceparent, tracestate)
- [ ] Setup baggage propagation for cross-service context
- [ ] Create health check endpoints
- [ ] Implement audit logging
- [ ] Setup performance monitoring
- [ ] Add security monitoring
- [ ] Create alerting rules

### Phase 15: Production Readiness

- [ ] Implement graceful shutdown
- [ ] Add data encryption at rest
- [ ] Setup backup procedures
- [ ] Create migration scripts
- [ ] Implement feature flags
- [ ] Add compliance features (GDPR)
- [ ] Setup disaster recovery
- [ ] Final security audit

## API Endpoints & Services

User Service mengekspos endpoint HTTP untuk klien dan gRPC untuk layanan internal.

### 1. Public HTTP Endpoints (via Kong)

Digunakan oleh klien untuk semua alur terkait pengguna.

- **Authentication**:
  - `POST /api/auth/register`
  - `POST /api/auth/login`
  - `POST /api/auth/logout`
  - `POST /api/auth/refresh-token`
- **Profile Management**:
  - `GET /api/users/profile`
  - `PUT /api/users/profile`
- **Address Management**:
  - `GET /api/users/addresses`
  - `POST /api/users/addresses`

### 2. Internal gRPC Service Definition

Digunakan oleh layanan lain untuk mendapatkan data pengguna atau memvalidasi informasi.

**File:** `user/v1/user.proto`

```protobuf
syntax = "proto3";

package user.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/user/v1;userv1";

// UserService menyediakan data pengguna internal.
service UserService {
  // GetUserProfile mengambil detail dasar profil pengguna.
  rpc GetUserProfile(GetUserProfileRequest) returns (GetUserProfileResponse);

  // GetUserAddress mengambil alamat pengiriman pengguna.
  rpc GetUserAddress(GetUserAddressRequest) returns (GetUserAddressResponse);

  // ValidateAccessToken digunakan untuk validasi token internal jika diperlukan (alternatif dari validasi di gateway).
  rpc ValidateAccessToken(ValidateAccessTokenRequest) returns (ValidateAccessTokenResponse);
}

message GetUserProfileRequest {
  string user_id = 1;
}

message GetUserProfileResponse {
  string user_id = 1;
  string username = 2;
  string email = 3;
  string full_name = 4;
}

message Address {
    string id = 1;
    string label = 2;
    string recipient_name = 3;
    string phone = 4;
    string address_line = 5;
    string city = 6;
    string postal_code = 7;
}

message GetUserAddressRequest {
    string user_id = 1;
    string address_id = 2; // Jika kosong, kembalikan alamat default
}

message GetUserAddressResponse {
    Address address = 1;
}

message ValidateAccessTokenRequest {
    string access_token = 1;
}

message ValidateAccessTokenResponse {
    bool is_valid = 1;
    string user_id = 2;
    string role = 3;
}
```

## Estimated Timeline

- **Total Duration**: 6-8 weeks for a single developer
- **Phase 1-3**: Week 1-2 (Foundation & Auth)
- **Phase 4-6**: Week 2-3 (OAuth & Profile)
- **Phase 7-9**: Week 3-4 (Security & Password)
- **Phase 10-12**: Week 4-5 (Email & Testing)
- **Phase 13-15**: Week 5-6 (Optimization & Production)

## Success Criteria

1. Secure authentication with < 100ms response time
2. 99.9% uptime for auth services
3. Support for 1000+ concurrent users
4. Zero security vulnerabilities
5. 90%+ test coverage
6. Complete API documentation
7. GDPR compliance
8. Full audit trail

## Dependencies

- **Cart Service**: Dipanggil melalui **gRPC** untuk menggabungkan keranjang saat pengguna login (`CartService.MergeCarts`).
- **Order Service**: Menyediakan data pengguna dan alamat melalui **panggilan gRPC** (`UserService.GetUserProfile`, `UserService.GetUserAddress`).
- **Recommendation Service**: Menerima event `user.created` dari Kafka dan menyediakan profil pengguna melalui **gRPC**.
- **PostgreSQL**: Penyimpanan utama untuk semua data pengguna.
- **Redis**: Caching untuk sesi dan data profil yang sering diakses.

## Risk Mitigation

1. **Security Breaches**: Implement defense in depth
2. **Performance Issues**: Use caching and optimization
3. **OAuth Downtime**: Implement fallback mechanisms
4. **Email Delivery**: Use reliable email service
5. **Data Privacy**: Implement encryption and compliance
6. **Service Communication**: Configure Istio with `retry policies` and `circuit breakers` for all outgoing gRPC calls to other services

## Security Considerations

1. Password hashing with bcrypt (min 10 rounds)
2. JWT with short expiry and refresh tokens
3. Rate limiting on all endpoints
4. Input validation and sanitization
5. SQL injection prevention
6. XSS protection
7. CSRF tokens for state-changing operations
8. Secure session management

## OpenTelemetry Configuration Example

```typescript
// otel-config.ts
import { NodeSDK } from "@opentelemetry/sdk-node";
import { getNodeAutoInstrumentations } from "@opentelemetry/auto-instrumentations-node";
import { Resource } from "@opentelemetry/resources";
import { SemanticResourceAttributes } from "@opentelemetry/semantic-conventions";
import { OTLPTraceExporter } from "@opentelemetry/exporter-trace-otlp-grpc";
import {
  W3CTraceContextPropagator,
  W3CBaggagePropagator,
} from "@opentelemetry/core";
import { CompositePropagator } from "@opentelemetry/core";
import { registerInstrumentations } from "@opentelemetry/instrumentation";
import { ExpressInstrumentation } from "@opentelemetry/instrumentation-express";
import { HttpInstrumentation } from "@opentelemetry/instrumentation-http";
import { PrismaInstrumentation } from "@opentelemetry/instrumentation-prisma";
import { RedisInstrumentation } from "@opentelemetry/instrumentation-redis-4";

export function configureOpenTelemetry() {
  const traceExporter = new OTLPTraceExporter({
    url: process.env.OTEL_EXPORTER_OTLP_ENDPOINT || "http://localhost:4317",
  });

  const sdk = new NodeSDK({
    resource: new Resource({
      [SemanticResourceAttributes.SERVICE_NAME]: "user-service",
      [SemanticResourceAttributes.SERVICE_VERSION]: "1.0.0",
      [SemanticResourceAttributes.DEPLOYMENT_ENVIRONMENT]:
        process.env.NODE_ENV || "development",
    }),
    traceExporter,
    // Configure W3C propagators
    textMapPropagator: new CompositePropagator({
      propagators: [
        new W3CTraceContextPropagator(),
        new W3CBaggagePropagator(),
      ],
    }),
    instrumentations: [
      getNodeAutoInstrumentations({
        "@opentelemetry/instrumentation-fs": {
          enabled: false,
        },
      }),
      new ExpressInstrumentation(),
      new HttpInstrumentation(),
      new PrismaInstrumentation(),
      new RedisInstrumentation(),
    ],
  });

  sdk.start();
  return sdk;
}

// app.ts
import express from "express";
import { configureOpenTelemetry } from "./otel-config";
import { trace, context } from "@opentelemetry/api";

// Initialize OpenTelemetry
configureOpenTelemetry();

const app = express();
const tracer = trace.getTracer("user-service");

// Middleware to ensure W3C headers are propagated
app.use((req, res, next) => {
  // W3C headers (traceparent, tracestate) are automatically handled
  const span = tracer.startSpan("http.request");
  context.with(trace.setSpan(context.active(), span), () => {
    next();
  });
  span.end();
});
```

## Kong Authentication Middleware Implementation

### JWT Token Generation (Login Endpoint)

```javascript
// auth/jwt.js
const jwt = require("jsonwebtoken");

function generateJWT(user) {
  const payload = {
    iss: "azem-byte-issuer", // Must match Kong JWT consumer key
    sub: user.id,
    email: user.email,
    roles: user.roles,
    iat: Math.floor(Date.now() / 1000),
    exp: Math.floor(Date.now() / 1000) + 24 * 60 * 60, // 24 hours
  };

  return jwt.sign(payload, process.env.JWT_SECRET, { algorithm: "HS256" });
}

// routes/auth.js
app.post("/api/auth/login", async (req, res) => {
  try {
    const { email, password } = req.body;
    const user = await User.findOne({ email });

    if (!user || !(await bcrypt.compare(password, user.password))) {
      return res.status(401).json({ error: "Invalid credentials" });
    }

    const token = generateJWT(user);

    // Store session in Redis for revocation capability
    await redis.setex(
      `session:${user.id}`,
      86400,
      JSON.stringify({
        userId: user.id,
        email: user.email,
        roles: user.roles,
        loginTime: new Date().toISOString(),
      })
    );

    res.json({
      token,
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        roles: user.roles,
      },
    });
  } catch (error) {
    res.status(500).json({ error: "Login failed" });
  }
});
```

### Kong Header-Based Authentication Middleware

```javascript
// middleware/kong-auth.js
function kongAuthMiddleware(req, res, next) {
  // Extract user context from Kong headers
  const userId = req.headers["x-user-id"];
  const userEmail = req.headers["x-user-email"];
  const userRoles = req.headers["x-user-roles"];
  const requestId = req.headers["x-request-id"];

  if (!userId) {
    return res.status(401).json({
      error: "Unauthorized - Missing user context from Kong",
    });
  }

  // Set user context for route handlers
  req.user = {
    id: userId,
    email: userEmail,
    roles: userRoles ? userRoles.split(",") : [],
  };

  req.requestId = requestId;

  // Setup logging context
  req.logger = logger.child({
    userId: userId,
    requestId: requestId,
    service: "user-service",
  });

  next();
}

// Apply to protected routes
app.use("/api/users", kongAuthMiddleware);

module.exports = kongAuthMiddleware;
```

### Protected Route Example

```javascript
// routes/profile.js
app.get("/api/users/profile", kongAuthMiddleware, async (req, res) => {
  try {
    const userId = req.user.id;

    req.logger.info("Fetching user profile", { userId });

    const user = await User.findById(userId).select("-password");

    if (!user) {
      return res.status(404).json({ error: "User not found" });
    }

    res.json({
      id: user.id,
      email: user.email,
      name: user.name,
      roles: user.roles,
      profile: user.profile,
      addresses: user.addresses,
    });
  } catch (error) {
    req.logger.error("Error fetching profile", { error: error.message });
    res.status(500).json({ error: "Failed to fetch profile" });
  }
});
```

## Next Steps After User Service

1. Integrate with API Gateway
2. Setup Cart Service with user context
3. Implement Order Service with user data
4. Configure monitoring and alerting
5. Plan user analytics implementation
