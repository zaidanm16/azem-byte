# Product Service Implementation Plan

## Overview

Product Service adalah microservice yang bertanggung jawab untuk mengelola katalog produk dalam aplikasi e-commerce Azem-Byte. Service ini dibangun menggunakan Python dengan FastAPI framework.

## Technology Stack

- **Language**: Python 3.11+
- **Framework**: FastAPI
- **Database**: PostgreSQL
- **Search Engine**: Elasticsearch
- **Cache**: Redis
- **ORM**: SQLAlchemy
- **Migration**: Alembic
- **Testing**: Pytest
- **Documentation**: OpenAPI/Swagger (built-in FastAPI)
- **Tracing**: OpenTelemetry SDK with W3C TraceContext propagation

## Implementation Tasks

### Phase 1: Project Setup & Foundation

- [ ] Initialize Python project with virtual environment
- [ ] Create project structure following clean architecture
- [ ] Setup FastAPI application with basic configuration
- [ ] Configure environment variables and settings management
- [ ] Setup logging configuration
- [ ] Create Dockerfile for containerization
- [ ] Setup development dependencies and requirements.txt

### Phase 2: Database Setup

- [ ] Setup PostgreSQL connection with SQLAlchemy
- [ ] Create database models for products, categories, and variants
- [ ] Configure Alembic for database migrations
- [ ] Create initial migration scripts
- [ ] Configure SQLAlchemy database connection pooling
- [ ] Implement database health check endpoint
- [ ] Create seed data for development

### Phase 3: Core Business Logic

- [ ] Implement repository pattern for data access
- [ ] Create service layer for business logic
- [ ] Implement product CRUD operations
- [ ] Implement category management
- [ ] Implement product variant handling
- [ ] Add product search functionality
- [ ] Implement pagination and filtering
- [ ] Add input validation with Pydantic models

### Phase 4: API Endpoints & gRPC Services

- **HTTP API (Public):**
  - [ ] `GET /api/products`: Endpoint untuk daftar produk dengan filter & paginasi.
  - [ ] `GET /api/products/{id}`: Endpoint untuk detail produk.
  - [ ] `GET /api/products/search`: Endpoint untuk pencarian teks lengkap.
  - [ ] `GET /api/categories`: Endpoint untuk daftar kategori.
- **gRPC Service (Internal):**
  - [ ] Implementasikan `ProductService` gRPC (lihat definisi di bawah).
  - [ ] Tambahkan RPC `ValidateItems` untuk digunakan oleh `Cart Service`.
  - [ ] Tambahkan RPC `GetProductDetailsBatch` untuk penggunaan internal.

### Phase 5: Elasticsearch Integration

- [ ] Setup Elasticsearch connection
- [ ] Create product index mapping
- [ ] Implement product indexing on create/update
- [ ] Implement full-text search functionality
- [ ] Add search filters and facets
- [ ] Implement search result ranking
- [ ] Add search suggestions/autocomplete
- [ ] Create reindexing command for bulk operations

### Phase 6: Redis Caching

- [ ] Setup Redis connection
- [ ] Implement caching decorator
- [ ] Cache product listings
- [ ] Cache product details
- [ ] Cache category data
- [ ] Implement cache invalidation strategy
- [ ] Add cache warming functionality
- [ ] Monitor cache hit rates

### Phase 7: Testing

- [ ] Setup pytest configuration
- [ ] Write unit tests for business logic
- [ ] Write integration tests for API endpoints
- [ ] Write tests for database operations
- [ ] Write tests for Elasticsearch integration
- [ ] Write tests for Redis caching
- [ ] Achieve minimum 80% code coverage
- [ ] Setup test fixtures and factories

### Phase 8: API Documentation & Validation

- [ ] Configure OpenAPI/Swagger documentation
- [ ] Add detailed endpoint descriptions
- [ ] Document request/response schemas
- [ ] Add example requests and responses
- [ ] Implement request validation
- [ ] Add API versioning
- [ ] Create Postman collection
- [ ] Write API usage guide

### Phase 9: Performance Optimization

- [ ] Implement database query optimization
- [ ] Add database indexes
- [ ] Optimize Elasticsearch queries
- [ ] Configure Istio DestinationRules for gRPC traffic management
- [ ] Add response compression
- [ ] Implement rate limiting
- [ ] Profile and optimize slow endpoints
- [ ] Load testing with Locust

### Phase 10: Observability

- [ ] Implement structured logging
- [ ] Add request ID tracking
- [ ] Integrate with Prometheus metrics
- [ ] Add custom business metrics
- [ ] Implement health check endpoints
- [ ] Add readiness and liveness probes
- [ ] Setup OpenTelemetry SDK with W3C TraceContext propagation
- [ ] Configure OTLP exporter for Jaeger/Zipkin
- [ ] Implement automatic instrumentation for FastAPI
- [ ] Add manual spans for business operations
- [ ] Configure W3C Trace Context headers (traceparent, tracestate)
- [ ] Setup baggage propagation for cross-service context
- [ ] Create Grafana dashboards

### Phase 11: Security

- [ ] Implement input sanitization
- [ ] Add SQL injection prevention
- [ ] Implement API authentication (JWT validation)
- [ ] Add authorization checks
- [ ] Implement rate limiting per user
- [ ] Add request size limits
- [ ] Security headers configuration
- [ ] Dependency vulnerability scanning

### Phase 12: Kubernetes Deployment

- [ ] Create Kubernetes manifests (Deployment, Service, ConfigMap)
- [ ] Configure resource limits and requests
- [ ] Setup horizontal pod autoscaling (HPA)
- [ ] Create persistent volume claims for data
- [ ] Configure environment-specific settings
- [ ] Add init containers for migrations
- [ ] Setup rolling update strategy
- [ ] Create network policies

### Phase 13: CI/CD Pipeline

- [ ] Setup GitHub Actions workflow
- [ ] Implement automated testing in CI
- [ ] Add code quality checks (pylint, black, mypy)
- [ ] Setup Docker image building
- [ ] Implement semantic versioning
- [ ] Add security scanning (Trivy)
- [ ] Setup automated deployment to dev environment
- [ ] Create release pipeline

### Phase 14: Service Integrations (gRPC & Events)

- **Integrasi gRPC (Keluar):**
  - [ ] Buat gRPC client untuk memanggil `InventoryService` untuk data stok.
  - [ ] Buat gRPC client untuk memanggil `ReviewService` untuk ringkasan rating.
  - [ ] Buat gRPC client untuk memanggil `MediaService` untuk mengasosiasikan gambar.
- **Integrasi gRPC (Masuk):**
  - [ ] Layani permintaan dari `CartService` melalui RPC `ValidateItems`.
- **Integrasi Berbasis Event (Asinkron):**
  - [ ] Publikasikan event `product.updated` ke Kafka setiap kali ada perubahan data produk.
  - [ ] Konsumsi event (misalnya dari `ReviewService`) untuk memperbarui rating rata-rata.

### Phase 15: Production Readiness

- [ ] Conduct security audit
- [ ] Performance testing and optimization
- [ ] Create runbook documentation
- [ ] Setup monitoring alerts
- [ ] Implement graceful shutdown
- [ ] Add feature flags support
- [ ] Create backup and recovery procedures
- [ ] Final production checklist review

## Estimated Timeline

- **Total Duration**: 6-8 weeks for a single developer
- **Phase 1-3**: Week 1-2 (Foundation)
- **Phase 4-6**: Week 2-3 (Core Features)
- **Phase 7-8**: Week 3-4 (Testing & Documentation)
- **Phase 9-11**: Week 4-5 (Optimization & Observability)
- **Phase 12-15**: Week 5-6 (Deployment & Production)

## Success Criteria

1. All API endpoints functioning as per specification
2. 80%+ test coverage
3. Response time < 200ms for 95th percentile
4. Zero critical security vulnerabilities
5. Full observability with logs, metrics, and traces
6. Automated CI/CD pipeline
7. Production-ready Kubernetes deployment
8. Comprehensive documentation

## Dependencies

- PostgreSQL database instance
- Elasticsearch cluster
- Redis instance
- Kubernetes cluster with Istio
- Container registry
- CI/CD platform (GitHub Actions)
- Monitoring stack (Prometheus, Grafana, Jaeger)

## Risk Mitigation

1. **Database Performance**: Use SQLAlchemy connection pooling and query optimization
2. **Search Latency**: Implement caching and optimize Elasticsearch queries
3. **Service Availability**: Use multiple replicas and health checks
4. **Data Consistency**: Implement proper transaction handling
5. **Security**: Regular dependency updates and security scanning
6. **Service Communication**: Configure Istio with `retry policies` and `circuit breakers` for all outgoing gRPC calls to other services

## OpenTelemetry Configuration Example

```python
# otel_config.py
from opentelemetry import trace, baggage
from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor
from opentelemetry.instrumentation.requests import RequestsInstrumentor
from opentelemetry.instrumentation.sqlalchemy import SQLAlchemyInstrumentor
from opentelemetry.instrumentation.redis import RedisInstrumentor
from opentelemetry.instrumentation.elasticsearch import ElasticsearchInstrumentor
from opentelemetry.propagate import set_global_textmap
from opentelemetry.propagators.w3c import W3CTraceContextPropagator, W3CBaggagePropagator
from opentelemetry.propagators.composite import CompositePropagator
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor

def configure_otel(app, service_name="product-service"):
    # Configure W3C propagators
    set_global_textmap(
        CompositePropagator([
            W3CTraceContextPropagator(),
            W3CBaggagePropagator(),
        ])
    )

    # Configure resource
    resource = Resource.create({
        "service.name": service_name,
        "service.version": "1.0.0",
        "deployment.environment": os.getenv("ENVIRONMENT", "development")
    })

    # Configure tracer provider
    provider = TracerProvider(resource=resource)
    processor = BatchSpanProcessor(
        OTLPSpanExporter(
            endpoint=os.getenv("OTEL_EXPORTER_OTLP_ENDPOINT", "localhost:4317"),
            insecure=True
        )
    )
    provider.add_span_processor(processor)
    trace.set_tracer_provider(provider)

    # Instrument libraries
    FastAPIInstrumentor.instrument_app(app)
    RequestsInstrumentor().instrument()
    SQLAlchemyInstrumentor().instrument()
    RedisInstrumentor().instrument()
    ElasticsearchInstrumentor().instrument()

    return trace.get_tracer(service_name)

# main.py
from fastapi import FastAPI, Request
from otel_config import configure_otel

app = FastAPI()
tracer = configure_otel(app)

@app.middleware("http")
async def add_trace_context(request: Request, call_next):
    # W3C headers are automatically handled by the propagator
    response = await call_next(request)
    return response
```

## API Definitions

### 1. Public HTTP Endpoints

- `GET /api/products`: Daftar produk untuk katalog.
- `GET /api/products/{id}`: Detail satu produk.
- `GET /api/products/search`: Pencarian produk.

### 2. Internal gRPC Service Definition

Antarmuka ini digunakan untuk komunikasi langsung dan aman antar layanan.

**File:** `product/v1/product.proto`

```protobuf
syntax = "proto3";

package product.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/product/v1;productv1";

// ProductService menyediakan fungsionalitas produk internal.
service ProductService {
  // ValidateItems memeriksa validitas (harga, keberadaan) dari item.
  rpc ValidateItems(ValidateItemsRequest) returns (ValidateItemsResponse);

  // GetProductDetailsBatch mengambil detail untuk sekumpulan produk.
  rpc GetProductDetailsBatch(GetProductDetailsBatchRequest) returns (GetProductDetailsBatchResponse);
}

message ItemToValidate {
  string product_id = 1;
  string variant_id = 2;
}

message ValidateItemsRequest {
  repeated ItemToValidate items = 1;
}

message ValidatedItem {
  string product_id = 1;
  string variant_id = 2;
  bool is_valid = 3;
  int64 current_price = 4;
  string name = 5;
}

message ValidateItemsResponse {
  repeated ValidatedItem items = 1;
}

message GetProductDetailsBatchRequest {
    repeated string product_ids = 1;
}

message ProductDetail {
    string id = 1;
    string name = 2;
    int64 price = 3;
    string image_url = 4;
}

message GetProductDetailsBatchResponse {
    repeated ProductDetail products = 1;
}
```

## Next Steps After Product Service

1. Implement User Service for authentication
2. Implement Cart Service for shopping cart functionality
3. Implement Order Service for order processing
4. Setup API Gateway for routing
5. Implement remaining services based on priority
