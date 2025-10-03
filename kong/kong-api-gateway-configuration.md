# Kong API Gateway Configuration Guide

## Overview

Kong API Gateway adalah open-source API gateway dan microservices management layer yang akan digunakan sebagai single entry point untuk semua microservices dalam aplikasi e-commerce Azem-Byte. Kong menyediakan fitur-fitur enterprise seperti authentication, rate limiting, transformations, dan analytics tanpa perlu membangun custom API gateway.

## Why Kong?

- **Production-ready**: Battle-tested di berbagai enterprise
- **Plugin ecosystem**: 100+ plugins untuk berbagai kebutuhan
- **High performance**: Built on NGINX dengan Lua
- **Declarative configuration**: Infrastructure as Code
- **Service mesh ready**: Integrasi dengan Istio/Kuma
- **Multi-protocol**: HTTP, gRPC, WebSocket, GraphQL

## Kong Architecture

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Clients   │────▶│Kong Gateway │────▶│  Services   │
└─────────────┘     └─────────────┘     └─────────────┘
                           │
                    ┌──────┴──────┐
                    │             │
                ┌───▼───┐    ┌───▼───┐
                │Plugins│    │  DB   │
                └───────┘    └───────┘
```

## Installation & Setup

### Phase 1: Kong Installation

#### Option 1: Kubernetes (Recommended)

```bash
# Add Kong Helm repository
helm repo add kong https://charts.konghq.com
helm repo update

# Install Kong
helm install kong kong/kong \
  --namespace kong \
  --create-namespace \
  --values kong-values.yaml
```

#### Option 2: Docker Compose

```yaml
version: "3.9"
services:
  kong-database:
    image: postgres:13
    environment:
      POSTGRES_USER: kong
      POSTGRES_DB: kong
      POSTGRES_PASSWORD: kongpass
    volumes:
      - kong-db-data:/var/lib/postgresql/data

  kong-migration:
    image: kong:3.4
    command: kong migrations bootstrap
    environment:
      KONG_DATABASE: postgres
      KONG_PG_HOST: kong-database
      KONG_PG_PASSWORD: kongpass
    depends_on:
      - kong-database

  kong:
    image: kong:3.4
    environment:
      KONG_DATABASE: postgres
      KONG_PG_HOST: kong-database
      KONG_PG_PASSWORD: kongpass
      KONG_PROXY_ACCESS_LOG: /dev/stdout
      KONG_ADMIN_ACCESS_LOG: /dev/stdout
      KONG_PROXY_ERROR_LOG: /dev/stderr
      KONG_ADMIN_ERROR_LOG: /dev/stderr
      KONG_ADMIN_LISTEN: 0.0.0.0:8001
    ports:
      - "8000:8000" # Proxy
      - "8443:8443" # Proxy SSL
      - "8001:8001" # Admin API
      - "8444:8444" # Admin SSL
    depends_on:
      - kong-migration
```

### Phase 2: Service Registration

#### Declarative Configuration with JWT Authentication (kong.yml)

```yaml
_format_version: "3.0"

services:
  # Authentication Service (No JWT required)
  - name: auth-service
    url: http://user-service.default.svc.cluster.local:8001
    routes:
      - name: auth-routes
        paths: ["/api/auth"]
        methods: ["GET", "POST", "PUT", "DELETE"]
        # No JWT plugin for auth endpoints
    plugins:
      - name: rate-limiting
        config:
          minute: 20
          hour: 100
          policy: local
      - name: cors
        config:
          origins: ["*"]
          methods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
          headers: ["Accept", "Content-Type", "Authorization"]

  # Product Service (Mixed: Public + Protected endpoints)
  - name: product-service-public
    url: http://product-service.default.svc.cluster.local:8003
    routes:
      - name: product-public-routes
        paths: ["/api/products"]
        methods: ["GET"]
        # Public endpoints - no JWT required
    plugins:
      - name: rate-limiting
        config:
          minute: 200
          hour: 2000
          policy: local

  - name: product-service-protected
    url: http://product-service.default.svc.cluster.local:8003
    routes:
      - name: product-protected-routes
        paths: ["/api/products"]
        methods: ["POST", "PUT", "DELETE"]
        # Protected endpoints - JWT required
    plugins:
      - name: jwt
        config:
          header_names: ["Authorization"]
          uri_param_names: ["jwt"]
          claims_to_verify: ["exp", "iat"]
          key_claim_name: "iss"
          secret_is_base64: false
      - name: request-transformer
        config:
          add:
            headers:
              - "X-User-ID:$(headers.x-user-id)"
              - "X-User-Roles:$(headers.x-user-roles)"

  # Cart Service (JWT required)
  - name: cart-service
    url: http://cart-service.default.svc.cluster.local:8002
    routes:
      - name: cart-routes
        paths: ["/api/cart"]
        methods: ["GET", "POST", "PUT", "DELETE"]
    plugins:
      - name: jwt
        config:
          header_names: ["Authorization"]
          claims_to_verify: ["exp", "iat"]
          key_claim_name: "iss"
      - name: request-transformer
        config:
          add:
            headers:
              - "X-User-ID:$(headers.x-user-id)"
              - "X-User-Roles:$(headers.x-user-roles)"
              - "X-Service-Name:cart"

  # Order Service (JWT required)
  - name: order-service
    url: http://order-service.default.svc.cluster.local:8004
    routes:
      - name: order-routes
        paths: ["/api/orders"]
        methods: ["GET", "POST", "PUT", "DELETE"]
    plugins:
      - name: jwt
        config:
          header_names: ["Authorization"]
          claims_to_verify: ["exp", "iat"]
          key_claim_name: "iss"
      - name: request-transformer
        config:
          add:
            headers:
              - "X-User-ID:$(headers.x-user-id)"
              - "X-User-Roles:$(headers.x-user-roles)"

  # Payment Service (JWT + IP restriction)
  - name: payment-service
    url: http://payment-service.default.svc.cluster.local:8005
    routes:
      - name: payment-routes
        paths: ["/api/payments"]
        methods: ["GET", "POST", "PUT", "DELETE"]
      - name: payment-webhook-routes
        paths: ["/api/payments/webhook"]
        methods: ["POST"]
        # Webhook routes don't need JWT, only IP restriction
    plugins:
      - name: jwt
        config:
          header_names: ["Authorization"]
          claims_to_verify: ["exp", "iat"]
          key_claim_name: "iss"
        route: payment-routes
      - name: ip-restriction
        config:
          allow:
            - 10.0.0.0/8
            - 172.16.0.0/12
            - 192.168.0.0/16
        route: payment-webhook-routes
      - name: request-transformer
        config:
          add:
            headers:
              - "X-User-ID:$(headers.x-user-id)"
              - "X-User-Roles:$(headers.x-user-roles)"
        route: payment-routes

  # Review Service (Mixed: Public read + Protected write)
  - name: review-service-public
    url: http://review-service.default.svc.cluster.local:8007
    routes:
      - name: review-public-routes
        paths: ["/api/reviews"]
        methods: ["GET"]
        # Public read access
    plugins:
      - name: rate-limiting
        config:
          minute: 100
          hour: 1000
          policy: local

  - name: review-service-protected
    url: http://review-service.default.svc.cluster.local:8007
    routes:
      - name: review-protected-routes
        paths: ["/api/reviews"]
        methods: ["POST", "PUT", "DELETE"]
        # Protected write access
    plugins:
      - name: jwt
        config:
          header_names: ["Authorization"]
          claims_to_verify: ["exp", "iat"]
          key_claim_name: "iss"
      - name: request-transformer
        config:
          add:
            headers:
              - "X-User-ID:$(headers.x-user-id)"
              - "X-User-Roles:$(headers.x-user-roles)"

  # Recommendation Service (Public)
  - name: recommendation-service
    url: http://recommendation-service.default.svc.cluster.local:8008
    routes:
      - name: recommendation-routes
        paths: ["/api/recommendations"]
        methods: ["GET", "POST"]
        # Public access for recommendations
    plugins:
      - name: rate-limiting
        config:
          minute: 150
          hour: 1500
          policy: local

  # Media Service (JWT required for upload)
  - name: media-service-public
    url: http://media-service.default.svc.cluster.local:8009
    routes:
      - name: media-public-routes
        paths: ["/api/media"]
        methods: ["GET"]
        # Public read access for media files

  - name: media-service-protected
    url: http://media-service.default.svc.cluster.local:8009
    routes:
      - name: media-protected-routes
        paths: ["/api/media"]
        methods: ["POST", "PUT", "DELETE"]
        # Protected upload/management
    plugins:
      - name: jwt
        config:
          header_names: ["Authorization"]
          claims_to_verify: ["exp", "iat"]
          key_claim_name: "iss"
      - name: request-transformer
        config:
          add:
            headers:
              - "X-User-ID:$(headers.x-user-id)"
              - "X-User-Roles:$(headers.x-user-roles)"

  # User Profile Service (JWT required)
  - name: user-profile-service
    url: http://user-service.default.svc.cluster.local:8001
    routes:
      - name: user-profile-routes
        paths: ["/api/users"]
        methods: ["GET", "PUT", "DELETE"]
    plugins:
      - name: jwt
        config:
          header_names: ["Authorization"]
          claims_to_verify: ["exp", "iat"]
          key_claim_name: "iss"
      - name: request-transformer
        config:
          add:
            headers:
              - "X-User-ID:$(headers.x-user-id)"
              - "X-User-Roles:$(headers.x-user-roles)"

  # Notification Service (JWT required)
  - name: notification-service
    url: http://notification-service.default.svc.cluster.local:8006
    routes:
      - name: notification-routes
        paths: ["/api/notifications"]
        methods: ["GET", "POST", "PUT", "DELETE"]
    plugins:
      - name: jwt
        config:
          header_names: ["Authorization"]
          claims_to_verify: ["exp", "iat"]
          key_claim_name: "iss"
      - name: request-transformer
        config:
          add:
            headers:
              - "X-User-ID:$(headers.x-user-id)"
              - "X-User-Roles:$(headers.x-user-roles)"

  # Internal Service APIs
  - name: order-service-internal
    url: http://order-service:8003
    routes:
      - name: order-internal-routes
        paths:
          - /internal/orders
        strip_path: false
    plugins:
      - name: key-auth
        config:
          key_names:
            - X-API-Key
          hide_credentials: true
      - name: ip-restriction
        config:
          allow:
            - 10.0.0.0/8
            - 172.16.0.0/12
            - 192.168.0.0/16

  - name: payment-service-internal
    url: http://payment-service:8004
    routes:
      - name: payment-internal-routes
        paths:
          - /internal/payments
        strip_path: false
    plugins:
      - name: key-auth
        config:
          key_names:
            - X-API-Key
          hide_credentials: true
      - name: ip-restriction
        config:
          allow:
            - 10.0.0.0/8
            - 172.16.0.0/12
            - 192.168.0.0/16

  - name: inventory-service-internal
    url: http://inventory-service:8005
    routes:
      - name: inventory-internal-routes
        paths:
          - /internal/inventory
        strip_path: false
    plugins:
      - name: key-auth
        config:
          key_names:
            - X-API-Key
          hide_credentials: true
      - name: ip-restriction
        config:
          allow:
            - 10.0.0.0/8
            - 172.16.0.0/12
            - 192.168.0.0/16

# JWT Consumers Configuration
consumers:
  # JWT Consumer for User Service (JWT Issuer)
  - username: azem-byte-jwt-issuer
    jwt_secrets:
      - key: azem-byte-issuer
        secret: "your-jwt-secret-key-here-change-in-production"
        algorithm: HS256

  # Internal Service API Key Consumers (for service-to-service communication)
  - username: order-service
    keyauth_credentials:
      - key: order-service-api-key-abc123def456
  - username: cart-service
    keyauth_credentials:
      - key: cart-service-api-key-def456ghi789
  - username: payment-service
    keyauth_credentials:
      - key: payment-service-api-key-ghi789jkl012
  - username: inventory-service
    keyauth_credentials:
      - key: inventory-service-api-key-jkl012mno345
  - username: user-service
    keyauth_credentials:
      - key: user-service-api-key-mno345pqr678
  - username: notification-service
    keyauth_credentials:
      - key: notification-service-api-key-pqr678stu901
  - username: recommendation-service
    keyauth_credentials:
      - key: recommendation-service-api-key-stu901vwx234
  - username: review-service
    keyauth_credentials:
      - key: review-service-api-key-vwx234yzab567
  - username: media-service
    keyauth_credentials:
      - key: media-service-api-key-yzab567cdef890
  - username: product-service
    keyauth_credentials:
      - key: product-service-api-key-cdef890ghij123
```

### Phase 3: JWT Authentication Configuration

#### JWT Token Generation (User Service)

```javascript
// User Service - JWT Token Generation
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

// Login endpoint
app.post("/api/auth/login", async (req, res) => {
  try {
    const { email, password } = req.body;
    const user = await authenticateUser(email, password);

    if (!user) {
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
        roles: user.roles,
      },
    });
  } catch (error) {
    res.status(500).json({ error: "Login failed" });
  }
});
```

#### Kong JWT Plugin Configuration

```yaml
# Global JWT Plugin Configuration
plugins:
  # Request ID Generation - Kong sebagai Generator Utama
  - name: correlation-id
    config:
      header_name: X-Request-ID
      generator: uuid
      echo_downstream: true

  # JWT Authentication (Applied to protected routes)
  - name: jwt
    config:
      secret_is_base64: false
      key_claim_name: iss
      claims_to_verify:
        - exp
        - iat
      maximum_expiration: 86400 # 24 hours
      run_on_preflight: false

  # Request Transformer for User Context Headers
  - name: request-transformer
    config:
      add:
        headers:
          - X-Kong-Request-ID:$(uuid)
          - X-Correlation-ID:$(headers.x-request-id)
          - X-User-ID:$(jwt_claims.sub)
          - X-User-Email:$(jwt_claims.email)
          - X-User-Roles:$(jwt_claims.roles)

  # Rate Limiting
  - name: rate-limiting
    config:
      minute: 100
      hour: 10000
      policy: redis
      redis_host: redis.default.svc.cluster.local
      redis_port: 6379

  # Security Headers
  - name: response-transformer
    config:
      add:
        headers:
          - X-Frame-Options:DENY
          - X-Content-Type-Options:nosniff
          - X-XSS-Protection:1; mode=block
          - Strict-Transport-Security:max-age=31536000; includeSubDomains

  # CORS Configuration
  - name: cors
    config:
      origins:
        - https://azem-byte.com
        - https://admin.azem-byte.com
        - http://localhost:3000
        - http://localhost:3001
      methods:
        - GET
        - POST
        - PUT
        - DELETE
        - OPTIONS
        - PATCH
      headers:
        - Accept
        - Accept-Version
        - Content-Length
        - Content-Type
        - Date
        - Authorization
        - X-Request-ID
      exposed_headers:
        - X-Request-ID
        - X-Kong-Upstream-Latency
        - X-Kong-Proxy-Latency
      credentials: true
      max_age: 3600

  # Logging
  - name: file-log
    config:
      path: /var/log/kong/access.log
      reopen: true

  # Monitoring
  - name: prometheus
    config:
      per_consumer: true
      status_code_metrics: true
      latency_metrics: true
      bandwidth_metrics: true
```

#### JWT Token Validation Flow

```mermaid
sequenceDiagram
    participant Client
    participant Kong
    participant UserService
    participant OtherService
    participant Redis

    Note over Client,Redis: Authentication Flow
    Client->>Kong: POST /api/auth/login
    Kong->>UserService: Forward login request
    UserService->>UserService: Validate credentials
    UserService->>Redis: Store session data
    UserService->>Kong: Return JWT token
    Kong->>Client: Return JWT token

    Note over Client,Redis: Protected Request Flow
    Client->>Kong: GET /api/orders (Authorization: Bearer JWT)
    Kong->>Kong: Validate JWT signature & claims
    Kong->>Kong: Extract user info from JWT
    Kong->>OtherService: Forward with headers (X-User-ID, X-User-Roles)
    OtherService->>Kong: Return response
    Kong->>Client: Return response
```

### Phase 4: Advanced Features

#### Load Balancing

```yaml
upstreams:
  - name: product-service-upstream
    algorithm: round-robin
    targets:
      - target: product-service-1:8000
        weight: 100
      - target: product-service-2:8000
        weight: 100
    healthchecks:
      active:
        healthy:
          interval: 5
          successes: 2
        unhealthy:
          interval: 5
          tcp_failures: 2
          http_failures: 2
```

#### Circuit Breaker

```yaml
plugins:
  - name: circuit-breaker
    service: payment-service
    config:
      error_threshold_percentage: 50
      volume_threshold: 10
      timeout: 10000
      window_size: 60
      half_open_max_requests: 10
```

#### Request/Response Transformation

```yaml
plugins:
  - name: request-transformer
    config:
      add:
        headers:
          - X-Request-ID:$(uuid)
          - X-Forwarded-Prefix:/api
      remove:
        headers:
          - Cookie

  - name: response-transformer
    config:
      add:
        headers:
          - X-Kong-Upstream-Latency:$(upstream_latency)
          - X-Kong-Proxy-Latency:$(proxy_latency)
```

### Phase 5: Security Configuration

#### OAuth2 Setup

```yaml
plugins:
  - name: oauth2
    config:
      scopes:
        - email
        - profile
        - read:products
        - write:cart
        - write:orders
      mandatory_scope: true
      token_expiration: 7200
      enable_authorization_code: true
      enable_client_credentials: true
      enable_implicit_grant: false
      enable_password_grant: true
```

#### API Key Authentication

```yaml
plugins:
  - name: key-auth
    config:
      key_names:
        - apikey
        - X-API-Key
      key_in_body: false
      key_in_header: true
      key_in_query: true
      hide_credentials: true
```

### Phase 6: Monitoring & Observability

#### Prometheus Metrics

```yaml
plugins:
  - name: prometheus
    config:
      per_consumer: true
      status_code_metrics: true
      latency_metrics: true
      bandwidth_metrics: true
      upstream_health_metrics: true
```

#### Distributed Tracing

```yaml
plugins:
  - name: zipkin
    config:
      http_endpoint: http://jaeger:9411/api/v2/spans
      sample_ratio: 0.1
      include_credential: false
      header_type: w3c # Use W3C Trace Context headers
      default_header_type: w3c
      tags_header: tracestate # W3C tracestate header
```

#### Custom Logging

```yaml
plugins:
  - name: http-log
    config:
      http_endpoint: http://logstash:8080/kong-logs
      method: POST
      timeout: 10000
      keepalive: 60000
      flush_timeout: 2
      retry_count: 10
```

## Kong Admin API Usage

### Service Management

```bash
# List all services
curl -X GET http://localhost:8001/services

# Add a new service
curl -X POST http://localhost:8001/services \
  -H "Content-Type: application/json" \
  -d '{
    "name": "new-service",
    "url": "http://new-service:8000"
  }'

# Update service
curl -X PATCH http://localhost:8001/services/new-service \
  -H "Content-Type: application/json" \
  -d '{
    "url": "http://new-service:8080"
  }'
```

### Route Management

```bash
# Add route to service
curl -X POST http://localhost:8001/services/new-service/routes \
  -H "Content-Type: application/json" \
  -d '{
    "paths": ["/api/new"],
    "methods": ["GET", "POST"]
  }'
```

### Plugin Management

```bash
# Enable plugin globally
curl -X POST http://localhost:8001/plugins \
  -H "Content-Type: application/json" \
  -d '{
    "name": "rate-limiting",
    "config": {
      "minute": 100,
      "policy": "local"
    }
  }'

# Enable plugin for specific service
curl -X POST http://localhost:8001/services/product-service/plugins \
  -H "Content-Type: application/json" \
  -d '{
    "name": "jwt"
  }'
```

## Best Practices

### 1. Configuration Management

- Use declarative configuration (YAML/JSON)
- Version control all configurations
- Separate environment-specific configs
- Use Kong decK for config sync

### 2. Security

- Always use HTTPS in production
- Implement proper authentication
- Use rate limiting to prevent abuse
- Regular security audits
- Rotate credentials regularly

### 3. Performance

- Use caching plugins where appropriate
- Implement connection pooling
- Monitor latency metrics
- Use CDN for static assets
- Optimize plugin order

### 4. High Availability

- Deploy multiple Kong instances
- Use external datastore (PostgreSQL)
- Configure health checks
- Implement circuit breakers
- Setup proper load balancing

### 5. Monitoring

- Enable Prometheus metrics
- Setup alerting rules
- Monitor error rates
- Track API usage
- Implement SLOs

## Troubleshooting

### Common Issues

1. **Service Unavailable**

   - Check service health
   - Verify network connectivity
   - Review Kong error logs

2. **Authentication Failures**

   - Verify JWT secret
   - Check token expiration
   - Review plugin configuration

3. **Performance Issues**

   - Check rate limiting
   - Review plugin overhead
   - Monitor database performance

4. **Configuration Errors**
   - Validate YAML syntax
   - Check service URLs
   - Review plugin compatibility

## Migration from Custom API Gateway

1. **Inventory existing routes**
2. **Map authentication methods**
3. **Configure services in Kong**
4. **Setup plugins for each service**
5. **Test all endpoints**
6. **Gradual traffic migration**
7. **Monitor and optimize**

## Estimated Timeline

- **Week 1**: Kong setup and basic configuration
- **Week 2**: Service registration and routing
- **Week 3**: Authentication and security setup
- **Week 4**: Monitoring and optimization

## Kong + Istio Integration untuk Request/Correlation ID

### Automatic ID Generation Strategy

#### 1. Kong sebagai Generator Utama

Kong menghasilkan Request ID jika belum ada menggunakan correlation-id plugin:

```yaml
# Global plugin untuk semua services
plugins:
  - name: correlation-id
    config:
      header_name: X-Request-ID
      generator: uuid
      echo_downstream: true

  - name: request-transformer
    config:
      add:
        headers:
          - X-Kong-Request-ID:$(uuid)
          - X-Correlation-ID:$(headers.x-request-id)
```

#### 2. Istio sebagai Propagator

Istio Envoy secara otomatis meneruskan headers dan mencatat di access log:

```yaml
# istio-proxy configuration (otomatis)
apiVersion: install.istio.io/v1alpha1
kind: IstioOperator
metadata:
  name: control-plane
spec:
  meshConfig:
    defaultConfig:
      proxyStatsMatcher:
        inclusionRegexps:
          - ".*_cx_.*"
      gatewayTopology:
        numTrustedProxies: 1
    extensionProviders:
      - name: otel
        envoyOtelAls:
          service: opentelemetry-collector.istio-system.svc.cluster.local
          port: 4317
```

#### 3. Application Middleware Pattern

Setiap service mengimplementasikan middleware untuk consume dan propagate ID:

**Node.js/Express Example:**

```javascript
// middleware/request-id.js
const { v4: uuidv4 } = require("uuid");

function requestIdMiddleware(req, res, next) {
  // Kong sudah generate, tinggal consume
  req.requestId = req.headers["x-request-id"] || uuidv4();
  req.correlationId = req.headers["x-correlation-id"] || req.requestId;

  // Set response header untuk debugging
  res.set("X-Request-ID", req.requestId);

  // Setup logging context
  req.logger = logger.child({
    requestId: req.requestId,
    correlationId: req.correlationId,
    service: "user-service",
  });

  next();
}

module.exports = requestIdMiddleware;
```

**Go/Fiber Example:**

```go
// middleware/request_id.go
func RequestIDMiddleware(c *fiber.Ctx) error {
    requestID := c.Get("X-Request-ID")
    if requestID == "" {
        requestID = uuid.New().String()
    }

    correlationID := c.Get("X-Correlation-ID")
    if correlationID == "" {
        correlationID = requestID
    }

    // Set ke context
    c.Locals("requestId", requestID)
    c.Locals("correlationId", correlationID)

    // Set response header
    c.Set("X-Request-ID", requestID)

    return c.Next()
}
```

**Python/FastAPI Example:**

```python
# middleware/request_id.py
import uuid
from fastapi import Request, Response
from starlette.middleware.base import BaseHTTPMiddleware

class RequestIDMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next):
        request_id = request.headers.get("x-request-id") or str(uuid.uuid4())
        correlation_id = request.headers.get("x-correlation-id") or request_id

        # Add to request state
        request.state.request_id = request_id
        request.state.correlation_id = correlation_id

        response = await call_next(request)

        # Add to response headers
        response.headers["X-Request-ID"] = request_id

        return response
```

### Logging Integration

#### Kong Logs

```
[2024-01-15 10:30:00] INFO request_id=req-abc-123 method=GET path=/api/users/123 upstream=user-service status=200 latency=45ms
```

#### Istio Access Logs

```json
{
  "timestamp": "2024-01-15T10:30:00.123Z",
  "request_id": "req-abc-123",
  "trace_id": "4bf92f3577b34da6a3ce929d0e0e4736",
  "source_workload": "kong-proxy",
  "destination_service": "user-service",
  "method": "GET",
  "path": "/api/users/123",
  "response_code": 200,
  "duration": "45ms"
}
```

#### Application Logs

```json
{
  "timestamp": "2024-01-15T10:30:00.123Z",
  "level": "INFO",
  "message": "User profile retrieved",
  "request_id": "req-abc-123",
  "correlation_id": "req-abc-123",
  "service": "user-service",
  "user_id": 123,
  "duration_ms": 45,
  "trace_id": "4bf92f3577b34da6a3ce929d0e0e4736"
}
```

### Service-to-Service Propagation

Ketika service melakukan internal call, headers harus dipropagasi:

```javascript
// Internal service call dengan header propagation
async function callPaymentService(orderData, req) {
  const response = await axios.post(
    "http://payment-service:8004/internal/payments/order-created",
    orderData,
    {
      headers: {
        "X-API-Key": "order-service-api-key-abc123def456",
        "X-Service-Name": "order-service",
        "X-Request-ID": req.requestId, // Propagate dari request asli
        "X-Correlation-ID": req.correlationId, // Propagate correlation
        "Content-Type": "application/json",
      },
    }
  );

  req.logger.info("Payment service called", {
    payment_id: response.data.payment_id,
    status: response.data.status,
  });

  return response.data;
}
```

### Benefits dari Strategi Ini

1. **Zero Configuration**: Services tidak perlu generate ID sendiri
2. **Consistent Tracking**: Semua request memiliki unique ID
3. **Distributed Tracing**: Perfect integration dengan Jaeger/Zipkin
4. **Debugging**: Easy correlation across all logs
5. **Performance**: Minimal overhead, generated once di Kong

## Next Steps

1. Install Kong in development environment
2. Register all microservices
3. Configure authentication strategy
4. Setup monitoring and alerting
5. Plan production deployment
6. **Implement Request ID middleware di semua services**
7. **Configure Istio access logging**
8. **Setup centralized logging dengan correlation**
