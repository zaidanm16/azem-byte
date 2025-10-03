# Azem-Byte E-commerce Microservices

Azem-Byte adalah aplikasi e-commerce microservices untuk penjualan gadget dan aksesoris yang dirancang khusus untuk demonstrasi fitur-fitur Istio service mesh dengan Kong API Gateway sebagai entry point.

## Architecture Overview

```mermaid
graph TD
    subgraph "Clients"
        U[Users/Browser]
        A[Admin Dashboard]
        M[Mobile App]
    end

    subgraph "API Gateway Layer"
        GW[Kong API Gateway<br/>JWT Authentication]
    end

    U -- "HTTP/REST + JWT" --> GW
    A -- "HTTP/REST + JWT" --> GW
    M -- "HTTP/REST + JWT" --> GW

    subgraph "Service Mesh (Istio)"
        FE[Frontend Service<br/>React + TypeScript]
        PS[Product Service<br/>Python + FastAPI]
        US[User Service<br/>Node.js + Express]
        CS[Cart Service<br/>Go + Fiber]
        OS[Order Service<br/>Java + Spring Boot]
        PY[Payment Service<br/>Python + FastAPI]
        IS[Inventory Service<br/>Rust + Actix]
        NS[Notification Service<br/>Node.js]
        RS[Review Service<br/>Ruby on Rails]
        RC[Recommendation Service<br/>Python + ML]
        MS[Media Service<br/>Go + MinIO]
    end

    GW -- "HTTP/REST" --> FE
    GW -- "HTTP/REST + User Headers" --> PS
    GW -- "HTTP/REST + User Headers" --> US
    GW -- "HTTP/REST + User Headers" --> CS
    GW -- "HTTP/REST + User Headers" --> OS
    GW -- "HTTP/REST + User Headers" --> RS
    GW -- "HTTP/REST + User Headers" --> RC
    GW -- "HTTP/REST + User Headers" --> MS

    OS -- "gRPC + mTLS" --> PY
    OS -- "gRPC + mTLS" --> IS
    OS -- "gRPC + mTLS" --> NS
    CS -- "gRPC + mTLS" --> PS
    PS -- "gRPC + mTLS" --> IS
    PS -- "gRPC + mTLS" --> MS
    RS -- "gRPC + mTLS" --> MS

    subgraph "Data Layer"
        DBs[PostgreSQL<br/>Redis<br/>Elasticsearch]
        MQ[Apache Kafka]
        MO[MinIO Object Storage]
    end
```

## Authentication & Authorization Flow

Azem-Byte mengimplementasikan **Kong Gateway-Level Authentication** untuk mengelola autentikasi dan otorisasi secara terpusat:

### Authentication Flow

```mermaid
sequenceDiagram
    participant Client
    participant Kong
    participant UserService
    participant OtherServices
    participant Redis

    Note over Client,Redis: 1. Login Flow
    Client->>Kong: POST /api/auth/login
    Kong->>UserService: Forward login request
    UserService->>UserService: Validate credentials
    UserService->>Redis: Store session data
    UserService->>Kong: Return JWT token
    Kong->>Client: Return JWT token

    Note over Client,Redis: 2. Authenticated Request Flow
    Client->>Kong: GET /api/orders (Authorization: Bearer JWT)
    Kong->>Kong: Validate JWT signature & claims
    Kong->>Kong: Extract user context from JWT
    Kong->>OtherServices: Forward with headers:<br/>X-User-ID, X-User-Roles, X-Request-ID
    OtherServices->>Kong: Return response
    Kong->>Client: Return response
```

### JWT Token Structure

```json
{
  "iss": "azem-byte-issuer",
  "sub": "user-123",
  "email": "user@example.com",
  "roles": ["customer"],
  "iat": 1642780800,
  "exp": 1642867200
}
```

### Authorization Levels

1. **Public Endpoints**: Tidak memerlukan autentikasi

   - `GET /api/products` - Product listing
   - `GET /api/products/search` - Product search
   - `GET /api/reviews/product/:id` - Product reviews

2. **Authenticated Endpoints**: Memerlukan JWT token valid

   - `GET /api/cart` - User cart
   - `POST /api/orders` - Create order
   - `GET /api/users/profile` - User profile

3. **Admin Endpoints**: Memerlukan JWT token dengan role admin

   - `POST /api/products` - Create product
   - `DELETE /api/users/:id` - Delete user

4. **Internal gRPC**: Diamankan dengan mTLS Istio
   - Service-to-service communication
   - No JWT required (handled by Istio)

## Quick Start

### Prerequisites

- Docker & Docker Compose
- Kubernetes cluster (local or cloud)
- Istio service mesh
- Helm 3.x

### Installation

1. **Clone Repository**

   ```bash
   git clone https://github.com/zaidanm16/azem-byte.git
   cd azem-byte
   ```

2. **Install Istio**

   ```bash
   istioctl install --set profile=demo
   kubectl label namespace default istio-injection=enabled
   ```

3. **Install Kong API Gateway**

   ```bash
   helm repo add kong https://charts.konghq.com
   helm repo update
   helm install kong kong/kong \
     --namespace kong \
     --create-namespace \
     --set ingressController.enabled=true
   ```

4. **Deploy Application**

   ```bash
   # Deploy all services
   kubectl apply -f k8s/namespaces.yaml
   kubectl apply -f k8s/base/
   kubectl apply -f k8s/istio/
   kubectl apply -f k8s/kong/

   # Wait for all pods to be ready
   kubectl wait --for=condition=ready pod --all --timeout=300s
   ```

5. **Configure Kong with JWT**

   ```bash
   # Apply Kong configuration
   kubectl apply -f k8s/kong/kong-config.yaml

   # Verify Kong is running
   kubectl get svc -n kong
   ```

6. **Access Application**
   ```bash
   export GATEWAY_URL=$(kubectl get svc kong-kong-proxy -n kong -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
   echo "Application available at: http://$GATEWAY_URL"
   ```

## API Usage Examples

### Authentication

```bash
# Register new user
curl -X POST http://$GATEWAY_URL/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "securepassword",
    "name": "John Doe"
  }'

# Login and get JWT token
curl -X POST http://$GATEWAY_URL/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "securepassword"
  }'

# Response:
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "user-123",
    "email": "user@example.com",
    "roles": ["customer"]
  }
}
```

### Using JWT Token

```bash
# Set JWT token
export JWT_TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."

# Access protected endpoints
curl -X GET http://$GATEWAY_URL/api/cart \
  -H "Authorization: Bearer $JWT_TOKEN"

curl -X POST http://$GATEWAY_URL/api/cart/add \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "product_id": "prod-123",
    "quantity": 2
  }'

curl -X POST http://$GATEWAY_URL/api/orders \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "shipping_address": {
      "street": "123 Main St",
      "city": "Jakarta",
      "country": "Indonesia"
    }
  }'
```

## Development

### Running Locally

```bash
# Start infrastructure services
docker-compose up -d postgres redis kafka minio

# Start individual services
cd services/user-service && npm run dev
cd services/product-service && python -m uvicorn main:app --reload
cd services/cart-service && go run main.go
# ... other services
```

### Testing

```bash
# Run all tests
make test

# Run specific service tests
cd services/user-service && npm test
cd services/product-service && pytest
cd services/cart-service && go test ./...
```

## Monitoring & Observability

### Istio Dashboard (Kiali)

```bash
istioctl dashboard kiali
```

### Distributed Tracing (Jaeger)

```bash
istioctl dashboard jaeger
```

### Metrics (Grafana)

```bash
kubectl port-forward -n istio-system svc/grafana 3000:3000
```

### Kong Monitoring

```bash
# Kong Admin API
kubectl port-forward -n kong svc/kong-kong-admin 8001:8001

# Prometheus metrics
curl http://localhost:8001/metrics
```

## Configuration

### Environment Variables

```bash
# JWT Configuration
JWT_SECRET=your-super-secret-jwt-key
JWT_EXPIRATION=24h

# Database
DATABASE_URL=postgresql://user:pass@localhost:5432/azembyte
REDIS_URL=redis://localhost:6379

# External Services
STRIPE_SECRET_KEY=sk_test_...
MIDTRANS_SERVER_KEY=...
```

### Kong Configuration

See [`implementation-guides/kong-api-gateway-configuration.md`](implementation-guides/kong-api-gateway-configuration.md) for detailed Kong setup.

### Istio Configuration

See [`k8s/istio/`](k8s/istio/) directory for Istio policies and configurations.

## Production Deployment

### Kubernetes

```bash
# Production namespace
kubectl create namespace azem-byte-prod
kubectl label namespace azem-byte-prod istio-injection=enabled

# Deploy with production configs
kubectl apply -f k8s/prod/ -n azem-byte-prod
```

### Security Considerations

1. **JWT Secret Management**: Use Kubernetes secrets
2. **Database Security**: Enable SSL, use strong passwords
3. **Network Policies**: Restrict inter-service communication
4. **RBAC**: Implement proper role-based access control
5. **Secrets Rotation**: Regular rotation of API keys and certificates

## Documentation

- [Architecture Overview](architecture/azem-byte-architecture.md)
- [API Examples](architecture/api-examples.md)
- [Implementation Guides](implementation-guides/)
- [Kong Configuration](implementation-guides/kong-api-gateway-configuration.md)
- [Service Plans](implementation-guides/)

## Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

---

**Built with hate for demonstrating modern microservices architecture with Istio service mesh and Kong API Gateway.**
