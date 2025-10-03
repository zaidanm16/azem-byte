# Azem-Byte E-commerce Microservices Architecture

## Overview

Azem-Byte adalah aplikasi e-commerce microservices untuk penjualan gadget dan aksesoris (Laptop, HP, Part PC, Casing HP, dll) yang dirancang khusus untuk demonstrasi fitur-fitur Istio service mesh.

## Microservices Architecture

### Services List

1. **Frontend Service** - React + TypeScript
2. **Kong API Gateway** - Open Source API Gateway (Configuration-based)
3. **Product Service** - Python + FastAPI
4. **User Service** - Node.js + Express
5. **Cart Service** - Go + Fiber
6. **Order Service** - Java + Spring Boot
7. **Payment Service** - Python + FastAPI
8. **Inventory Service** - Rust + Actix-web
9. **Notification Service** - Node.js
10. **Review Service** - Ruby on Rails
11. **Recommendation Service** - Python + ML
12. **Media Service** - Go + MinIO (Object Storage)

### Architecture Diagram

```mermaid
graph TD
    subgraph "Clients"
        U[Users/Browser]
        A[Admin Dashboard]
    end

    subgraph "API Gateway Layer"
        GW[Kong API Gateway]
    end

    U -- "HTTP/REST" --> GW
    A -- "HTTP/REST" --> GW

    subgraph "Service Mesh (Istio)"
        FE[Frontend Service<br>React + TypeScript]
        PS[Product Service<br>Python + FastAPI]
        US[User Service<br>Node.js + Express]
        CS[Cart Service<br>Go + Fiber]
        OS[Order Service<br>Java + Spring Boot]
        PY[Payment Service<br>Python + FastAPI]
        IS[Inventory Service<br>Rust + Actix]
        NS[Notification Service<br>Node.js]
        RS[Review Service<br>Ruby on Rails]
        RC[Recommendation Service<br>Python + ML]
        MS[Media Service<br>Go + MinIO]
    end

    GW -- "HTTP/REST" --> FE
    GW -- "HTTP/REST" --> PS
    GW -- "HTTP/REST" --> US
    GW -- "HTTP/REST" --> CS
    GW -- "HTTP/REST" --> OS
    GW -- "HTTP/REST" --> RS
    GW -- "HTTP/REST" --> RC
    GW -- "HTTP/REST" --> MS

    OS -- "gRPC Direct<br>mTLS Secured" --> PY
    OS -- "gRPC Direct<br>mTLS Secured" --> IS
    OS -- "gRPC Direct<br>mTLS Secured" --> NS

    CS -- "gRPC Direct<br>mTLS Secured" --> PS
    PS -- "gRPC Direct<br>mTLS Secured" --> IS
    PS -- "gRPC Direct<br>mTLS Secured" --> MS
    RS -- "gRPC Direct<br>mTLS Secured" --> MS

    subgraph "Data Persistence"
        DBs[Databases<br>PostgreSQL, Redis]
        ES[Elasticsearch]
        MQ[Apache Kafka]
        MO[MinIO]
    end

    PS --> DBs
    US --> DBs
    OS --> DBs
    IS --> DBs
    RD1[Carts Redis] --> CS
    PS --> ES
    OS --> MQ
    PY --> MQ
    NS --> MQ
    MS --> MO
```

## Service Communication Strategy

Arsitektur Azem-Byte mengadopsi model komunikasi hybrid untuk menyeimbangkan antara kompatibilitas, keamanan, dan performa:

1.  **Komunikasi Eksternal (Client-to-Service): HTTP/REST**

    - Semua permintaan dari luar (misalnya, browser pengguna, aplikasi seluler, atau sistem pihak ketiga) masuk melalui **Kong API Gateway** menggunakan protokol **HTTP/REST**.
    - Kong bertanggung jawab untuk autentikasi awal (JWT), rate limiting, dan routing permintaan ke layanan yang sesuai di dalam service mesh.
    - Ini memastikan kompatibilitas maksimum dengan berbagai jenis klien.

2.  **Komunikasi Internal (Service-to-Service): gRPC Direct**
    - Untuk memaksimalkan performa dan meminimalkan latensi, semua komunikasi antar layanan microservice di dalam service mesh terjadi secara **langsung** menggunakan **gRPC**.
    - Layanan saling menemukan satu sama lain menggunakan DNS internal Kubernetes (misalnya, `payment-service.default.svc.cluster.local`).
    - Komunikasi ini **tidak melalui Kong Gateway**, sehingga mengurangi network hop dan overhead.
    - Seluruh komunikasi gRPC diamankan secara otomatis menggunakan **mTLS** yang dikelola oleh Istio, memastikan autentikasi dan enkripsi end-to-end tanpa perlu mengelola API Key secara manual untuk lalu lintas internal.

## Authentication & Authorization Flow

Azem-Byte mengimplementasikan **Kong Gateway-Level Authentication** untuk mengelola autentikasi dan otorisasi secara terpusat:

### 1. Authentication Flow

```mermaid
sequenceDiagram
    participant Frontend
    participant Kong
    participant UserService
    participant OtherServices
    participant Redis

    Note over Frontend,Redis: Login Flow
    Frontend->>Kong: POST /api/auth/login
    Kong->>UserService: Forward login request
    UserService->>Redis: Store session data
    UserService->>Kong: Return JWT token
    Kong->>Frontend: Return JWT token

    Note over Frontend,Redis: Authenticated Request Flow
    Frontend->>Kong: GET /api/products (with JWT header)
    Kong->>Kong: Validate JWT token
    Kong->>OtherServices: Forward request + user headers
    Note over Kong: Add headers: X-User-ID, X-User-Roles, X-Request-ID
    OtherServices->>Kong: Return response
    Kong->>Frontend: Return response
```

### 2. JWT Token Validation Strategy

- **Centralized Validation**: Kong API Gateway memvalidasi JWT token menggunakan JWT plugin
- **Header Forwarding**: Setelah validasi berhasil, Kong menambahkan user context headers:
  - `X-User-ID`: ID pengguna yang terautentikasi
  - `X-User-Roles`: Role pengguna (customer, admin, etc.)
  - `X-Request-ID`: Unique request identifier untuk tracing
- **Stateless Backend**: Backend services tidak perlu memvalidasi token, cukup membaca headers yang sudah diverifikasi
- **Session Management**: Redis digunakan untuk session management dan token revocation

### 3. Authorization Levels

1. **Public Endpoints**: Tidak memerlukan autentikasi (product listing, search)
2. **Authenticated Endpoints**: Memerlukan JWT token valid (cart, orders, profile)
3. **Admin Endpoints**: Memerlukan JWT token dengan role admin
4. **Internal gRPC**: Diamankan dengan mTLS Istio, tidak memerlukan JWT

## API Endpoints (Public)

### Product APIs

- `GET /api/products` - List all products
- `GET /api/products/:id` - Get product detail
- `GET /api/products/search` - Search products
- `GET /api/products/category/:cat` - Products by category

### User APIs

- `POST /api/auth/register` - User registration
- `POST /api/auth/login` - User login
- `POST /api/auth/refresh` - Refresh token
- `GET /api/users/profile` - Get user profile
- `PUT /api/users/profile` - Update profile

### Cart APIs

- `GET /api/cart` - Get cart items
- `POST /api/cart/add` - Add item to cart
- `PUT /api/cart/update/:itemId` - Update quantity
- `DELETE /api/cart/remove/:itemId` - Remove item
- `DELETE /api/cart/clear` - Clear cart

### Order APIs

- `POST /api/orders/create` - Create order
- `GET /api/orders` - List user orders
- `GET /api/orders/:id` - Get order detail
- `PUT /api/orders/:id/cancel` - Cancel order

### Payment APIs

- `POST /api/payments/create` - Create payment
- `GET /api/payments/:id/status` - Check payment status
- `POST /api/payments/callback` - Payment gateway callback

### Review APIs

- `GET /api/reviews/product/:id` - Get product reviews
- `POST /api/reviews` - Create review
- `PUT /api/reviews/:id` - Update review
- `DELETE /api/reviews/:id` - Delete review

### Recommendation APIs

- `GET /api/recommendations/user` - User-based recommendations
- `GET /api/recommendations/product/:id` - Product-based recommendations

### Media APIs

- `POST /api/media/upload` - Upload image/file
- `GET /api/media/:id` - Get media file
- `DELETE /api/media/:id` - Delete media file
- `GET /api/media/product/:productId` - Get product images
- `POST /api/media/bulk-upload` - Bulk upload images

## Istio Demo Features

### 1. Traffic Management

- **Canary Deployment**: Multiple versions of Frontend Service (v1, v2, v3)
- **A/B Testing**: Review Service with different rating displays
- **Load Balancing**: Multiple algorithms for Recommendation Service
- **Circuit Breaking**: Payment Service with automatic fallback

### 2. Security

- **mTLS (Internal)**: Seluruh komunikasi gRPC antar layanan dienkripsi dan diautentikasi secara otomatis menggunakan mTLS yang dikelola oleh Istio. Ini menciptakan lingkungan "zero trust" di dalam cluster.
- **JWT Authentication (Eksternal)**: Permintaan dari klien eksternal diautentikasi di Kong API Gateway menggunakan JWT. Ini memastikan bahwa hanya pengguna yang terautentikasi yang dapat mengakses API publik.
- **Authorization Policies**: Istio digunakan untuk menerapkan kebijakan otorisasi yang lebih mendalam, misalnya, mengizinkan `Order Service` untuk memanggil `Payment Service`, tetapi menolak panggilan dari layanan lain.

### 3. Observability

- **Distributed Tracing**: Complete user journey tracking with Jaeger
- **Metrics**: RED metrics with Prometheus/Grafana
- **Service Topology**: Real-time visualization with Kiali

### 4. Resilience

- **Retry Policies**: Automatic retry for failed requests
- **Timeout Configuration**: Prevent hanging requests
- **Fault Injection**: Test system resilience

## Database Schema Highlights

### Product Service

- Products with variants (color, storage options)
- Categories with hierarchical structure
- Full-text search with Elasticsearch

### User Service

- User authentication with JWT
- Multiple addresses per user
- Role-based access (customer, admin)

### Order Service

- Order status tracking
- Order history with status changes
- Integration with inventory and payment

### Inventory Service

- Real-time stock management
- Stock reservation during checkout
- Movement tracking for audit

## Deployment Strategy

### Kubernetes Resources

- **Namespaces**: dev, staging, prod with Istio injection
- **Deployments**: All services with resource limits
- **HPA**: Auto-scaling based on CPU/memory
- **ConfigMaps/Secrets**: Environment-specific configs
- **PVC**: Persistent storage for databases

### Istio Configuration

- **Gateway**: HTTPS termination
- **VirtualServices**: Traffic routing rules
- **DestinationRules**: Load balancing policies
- **PeerAuthentication**: mTLS enforcement

### Kong API Gateway Configuration

- **Tanggung Jawab Utama**: Mengelola semua lalu lintas _eksternal_ (North-South).
- **Services & Routes**: Konfigurasi routing untuk endpoint HTTP/REST publik.
- **Plugins**:
  - **Authentication**: Validasi **JWT** untuk permintaan dari klien.
  - **Request ID Generation**: Membuat `X-Request-ID` unik di edge, yang kemudian dipropagasi di seluruh panggilan gRPC internal.
  - **Rate Limiting, Logging, Monitoring**: Menerapkan kebijakan keamanan dan observabilitas di pintu masuk.
- **Bukan untuk Lalu Lintas Internal**: Kong tidak lagi digunakan sebagai perantara untuk komunikasi service-to-service.

#### JWT Authentication Configuration

```yaml
# kong.yml - Kong Gateway Configuration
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

  # Protected Services (JWT required)
  - name: product-service
    url: http://product-service.default.svc.cluster.local:8003
    routes:
      - name: product-routes
        paths: ["/api/products"]
        methods: ["GET", "POST", "PUT", "DELETE"]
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
          - name: request-transformer
            config:
              add:
                headers:
                  - "X-User-ID:$(headers.x-user-id)"
                  - "X-User-Roles:$(headers.x-user-roles)"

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
          - name: request-transformer
            config:
              add:
                headers:
                  - "X-User-ID:$(headers.x-user-id)"
                  - "X-User-Roles:$(headers.x-user-roles)"

# Global Plugins
plugins:
  - name: correlation-id
    config:
      header_name: "X-Request-ID"
      generator: "uuid"
      echo_downstream: true

  - name: rate-limiting
    config:
      minute: 100
      hour: 1000
      policy: "local"

  - name: prometheus
    config:
      per_consumer: true
      status_code_metrics: true
      latency_metrics: true
      bandwidth_metrics: true
```

#### Authentication Middleware Examples

**Go (Fiber) - Cart Service:**

```go
func AuthMiddleware() fiber.Handler {
    return func(c *fiber.Ctx) error {
        userID := c.Get("X-User-ID")
        userRoles := c.Get("X-User-Roles")

        if userID == "" {
            return c.Status(401).JSON(fiber.Map{
                "error": "Unauthorized - Missing user context",
            })
        }

        // Set user context for handlers
        c.Locals("userID", userID)
        c.Locals("userRoles", strings.Split(userRoles, ","))

        return c.Next()
    }
}
```

**Python (FastAPI) - Product Service:**

```python
from fastapi import Header, HTTPException, Depends

async def get_current_user(
    x_user_id: str = Header(None, alias="X-User-ID"),
    x_user_roles: str = Header(None, alias="X-User-Roles")
):
    if not x_user_id:
        raise HTTPException(
            status_code=401,
            detail="Unauthorized - Missing user context"
        )

    return {
        "user_id": x_user_id,
        "roles": x_user_roles.split(",") if x_user_roles else []
    }

@app.get("/api/products")
async def get_products(current_user: dict = Depends(get_current_user)):
    # Access user context
    user_id = current_user["user_id"]
    user_roles = current_user["roles"]
    # ... business logic
```

**Java (Spring Boot) - Order Service:**

```java
@Component
public class AuthenticationInterceptor implements HandlerInterceptor {

    @Override
    public boolean preHandle(HttpServletRequest request,
                           HttpServletResponse response,
                           Object handler) throws Exception {

        String userId = request.getHeader("X-User-ID");
        String userRoles = request.getHeader("X-User-Roles");

        if (userId == null || userId.isEmpty()) {
            response.setStatus(HttpStatus.UNAUTHORIZED.value());
            response.getWriter().write("{\"error\":\"Unauthorized - Missing user context\"}");
            return false;
        }

        // Set user context in request attributes
        request.setAttribute("userId", userId);
        request.setAttribute("userRoles", Arrays.asList(userRoles.split(",")));

        return true;
    }
}
```

### Monitoring Stack

- **Prometheus**: Metrics collection
- **Grafana**: Custom dashboards
- **Jaeger**: Distributed tracing with W3C Trace Context
- **Kiali**: Service mesh visualization

### Distributed Tracing Configuration

- **Trace Propagation**: W3C Trace Context (traceparent, tracestate headers)
- **Kong Zipkin Plugin**: Configured with `header_type: w3c`
- **Istio Telemetry**: Configured with W3C propagation
- **All Services**: OpenTelemetry SDK with W3C TraceContext propagator

## Demo Scenarios

1. **Black Friday Sale**: High traffic simulation with auto-scaling
2. **New Feature Rollout**: Canary deployment with gradual rollout
3. **Security Breach Response**: Dynamic security policy application
4. **Multi-Region Deployment**: Locality-aware load balancing

## Getting Started

```bash
# Clone repository
git clone https://github.com/zaidanm16/azem-byte/microservices-demo.git

# Install Istio
istioctl install --set profile=demo

# Install Kong API Gateway
helm repo add kong https://charts.konghq.com
helm install kong kong/kong -n kong --create-namespace

# Deploy application
kubectl apply -f k8s/namespaces.yaml
kubectl apply -f k8s/base/
kubectl apply -f k8s/istio/
kubectl apply -f k8s/kong/

# Access application
export GATEWAY_URL=$(kubectl -n istio-system get service istio-ingressgateway -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
echo "Access application at: http://$GATEWAY_URL"
```

## Technology Choices Rationale

1. **Multi-language**: Demonstrates Istio's language-agnostic nature
2. **Different frameworks**: Shows compatibility with various tech stacks
3. **Mixed databases**: PostgreSQL for ACID, Redis for caching, Elasticsearch for search
4. **Message queue**: Asynchronous communication patterns
5. **Container-native**: Designed for Kubernetes from the ground up

This architecture provides a comprehensive platform for demonstrating Istio's capabilities while maintaining a realistic e-commerce application structure.
