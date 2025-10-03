# Inventory Service Implementation Plan

## Overview

Inventory Service adalah microservice yang mengelola stok produk secara real-time dalam aplikasi e-commerce Azem-Byte. Service ini bertanggung jawab untuk tracking inventory, reservasi stok, dan sinkronisasi dengan warehouse. Dibangun menggunakan Rust dengan Actix-web untuk performa dan memory safety yang optimal.

## Technology Stack

- **Language**: Rust (latest stable)
- **Framework**: Actix-web 4.x
- **Database**: PostgreSQL with Diesel ORM
- **Cache**: Redis with redis-rs
- **Message Queue**: Apache Kafka
- **Serialization**: Serde (JSON/MessagePack)
- **Testing**: Built-in Rust testing + Mockall
- **Monitoring**: Prometheus metrics
- **Tracing**: OpenTelemetry SDK with W3C TraceContext propagation

## Implementation Tasks

### Phase 1: Project Setup & Foundation

- [ ] Initialize Rust project with Cargo
- [ ] Setup workspace structure with modules
- [ ] Configure Actix-web framework
- [ ] Setup configuration management
- [ ] Implement structured logging with tracing
- [ ] Create multi-stage Dockerfile
- [ ] Setup development environment
- [ ] Configure error handling with thiserror

### Phase 2: Database Design

- [ ] Design inventory schema with partitioning
- [ ] Create stock movement tables
- [ ] Design reservation system
- [ ] Implement warehouse locations
- [ ] Setup Diesel ORM migrations
- [ ] Create database indexes
- [ ] Implement connection pooling
- [ ] Design audit trail tables

### Phase 3: Domain Model

- [ ] Create Inventory aggregate
- [ ] Implement StockItem entity
- [ ] Design StockMovement types
- [ ] Create Reservation model
- [ ] Implement Location hierarchy
- [ ] Build domain events
- [ ] Create value objects
- [ ] Implement business rules

### Phase 4: Core Inventory Operations

- [ ] Implement stock query endpoints
- [ ] Create stock adjustment features
- [ ] Build reservation system
- [ ] Implement stock transfers
- [ ] Add batch operations
- [ ] Create stock counting
- [ ] Implement stock alerts
- [ ] Build inventory snapshots

### Phase 5: Reservation Management

- [ ] Create reservation engine
- [ ] Implement timeout handling
- [ ] Build reservation confirmation
- [ ] Add reservation cancellation
- [ ] Create reservation extensions
- [ ] Implement partial reservations
- [ ] Add reservation priorities
- [ ] Build reservation analytics

### Phase 6: Real-time Stock Tracking

- [ ] Implement event sourcing for movements
- [ ] Create real-time stock updates
- [ ] Build stock level monitoring
- [ ] Add low stock alerts
- [ ] Implement reorder points
- [ ] Create stock forecasting
- [ ] Build trend analysis
- [ ] Add predictive stocking

### Phase 7: API Implementation

- [ ] Create GET /api/inventory/:productId
- [ ] Implement POST /api/inventory/reserve
- [ ] Build PUT /api/inventory/confirm
- [ ] Add POST /api/inventory/adjust
- [ ] Create inventory search APIs
- [ ] Implement bulk operations
- [ ] Add warehouse APIs
- [ ] Build reporting endpoints

### Phase 8: Event-Driven Updates

- [ ] Setup Kafka integration
- [ ] Design inventory events
- [ ] Implement event publishers
- [ ] Create event consumers
- [ ] Build event replay
- [ ] Add event monitoring
- [ ] Implement CDC (Change Data Capture)
- [ ] Create event aggregation

### Phase 8.5: Service-to-Service Integration

- [ ] Implement internal Order Service integration
- [ ] Create internal Product Service sync
- [ ] Build stock reservation APIs for Order Service
- [ ] Add real-time stock updates to Product Service
- [ ] Implement service authentication middleware
- [ ] Create correlation ID tracking system
- [ ] Add internal API monitoring
- [ ] Build service discovery integration

### Phase 9: Warehouse Integration

- [ ] Design multi-warehouse support
- [ ] Implement location tracking
- [ ] Create transfer orders
- [ ] Build receiving workflows
- [ ] Add picking optimization
- [ ] Implement cycle counting
- [ ] Create warehouse analytics
- [ ] Add IoT integration

### Phase 10: Performance Optimization

- [ ] Implement caching strategies
- [ ] Optimize database queries
- [ ] Add read replicas support
- [ ] Create materialized views
- [ ] Implement batch processing
- [ ] Add async operations
- [ ] Optimize memory usage
- [ ] Profile and benchmark

### Phase 11: Testing Implementation

- [ ] Setup unit test framework
- [ ] Create integration tests
- [ ] Implement property-based tests
- [ ] Add performance tests
- [ ] Create chaos tests
- [ ] Build load tests
- [ ] Implement fuzz testing
- [ ] Setup continuous testing

### Phase 12: Monitoring & Analytics

- [ ] Implement Prometheus metrics
- [ ] Add custom business metrics
- [ ] Setup OpenTelemetry SDK with W3C TraceContext propagation
- [ ] Configure OTLP exporter for Jaeger/Zipkin
- [ ] Implement automatic instrumentation for Actix-web
- [ ] Add manual spans for inventory operations
- [ ] Configure W3C Trace Context headers (traceparent, tracestate)
- [ ] Setup baggage propagation for cross-service context
- [ ] Create inventory dashboards
- [ ] Build alerting rules
- [ ] Implement audit logging
- [ ] Add performance monitoring
- [ ] Create inventory reports
- [ ] Build analytics APIs

### Phase 13: Advanced Features

- [ ] Implement FIFO/LIFO/FEFO
- [ ] Add serial number tracking
- [ ] Create lot management
- [ ] Build expiry date handling
- [ ] Implement consignment stock
- [ ] Add drop-shipping support
- [ ] Create virtual inventory
- [ ] Build inventory optimization

### Phase 14: Integration & Synchronization

- [ ] Integrate with Order Service
- [ ] Connect to Product Service
- [ ] Implement ERP sync
- [ ] Add WMS integration
- [ ] Create supplier integration
- [ ] Build marketplace sync
- [ ] Implement POS integration
- [ ] Add third-party logistics

### Phase 15: Production Readiness

- [ ] Implement health checks
- [ ] Add graceful shutdown
- [ ] Create backup procedures
- [ ] Setup disaster recovery
- [ ] Implement feature flags
- [ ] Add performance tuning
- [ ] Create operational docs
- [ ] Final production audit

## API Endpoints & Services

Inventory Service akan mengekspos dua jenis antarmuka: HTTP API publik (jika diperlukan untuk manajemen) dan gRPC Service internal.

### 1. Public HTTP Endpoints (via Kong)

Endpoint ini (jika ada) akan digunakan oleh sistem manajemen internal atau dashboard admin.

- `GET /api/inventory/{product_id}`: Mendapatkan detail stok untuk produk tertentu.
- `POST /api/inventory/adjust`: Menyesuaikan jumlah stok secara manual.
- `GET /api/inventory/reports/low-stock`: Menghasilkan laporan stok rendah.

### 2. Internal gRPC Service Definition

Layanan ini adalah antarmuka utama untuk komunikasi service-to-service, diamankan dengan mTLS.

**File:** `inventory/v1/inventory.proto`

```protobuf
syntax = "proto3";

package inventory.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/inventory/v1;inventoryv1";

// InventoryService menangani semua logika terkait stok.
service InventoryService {
  // CheckAvailability memeriksa ketersediaan stok untuk beberapa item.
  rpc CheckAvailability(CheckAvailabilityRequest) returns (CheckAvailabilityResponse);

  // ReserveStock mereservasi stok untuk sebuah pesanan.
  rpc ReserveStock(ReserveStockRequest) returns (ReserveStockResponse);

  // ReleaseStock melepaskan stok yang telah direservasi.
  rpc ReleaseStock(ReleaseStockRequest) returns (ReleaseStockResponse);
}

message ItemRequest {
  string product_id = 1;
  string variant_id = 2;
  int32 quantity = 3;
}

message CheckAvailabilityRequest {
  repeated ItemRequest items = 1;
}

message AvailabilityInfo {
  string product_id = 1;
  string variant_id = 2;
  bool is_available = 3;
  int32 available_quantity = 4;
}

message CheckAvailabilityResponse {
  repeated AvailabilityInfo items_availability = 1;
}

message ReserveStockRequest {
  string order_id = 1;
  repeated ItemRequest items = 2;
}

message ReserveStockResponse {
  string reservation_id = 1;
  bool success = 2;
}

message ReleaseStockRequest {
  string order_id = 1;
}

message ReleaseStockResponse {
  bool success = 1;
}
```

## Data Models

### Rust Structs

```rust
#[derive(Serialize, Deserialize)]
pub struct Inventory {
    pub product_id: Uuid,
    pub warehouse_id: Uuid,
    pub quantity_on_hand: i32,
    pub quantity_reserved: i32,
    pub quantity_available: i32,
    pub reorder_point: Option<i32>,
    pub reorder_quantity: Option<i32>,
    pub last_updated: DateTime<Utc>,
}

#[derive(Serialize, Deserialize)]
pub struct StockReservation {
    pub id: Uuid,
    pub product_id: Uuid,
    pub order_id: Uuid,
    pub quantity: i32,
    pub status: ReservationStatus,
    pub expires_at: DateTime<Utc>,
    pub created_at: DateTime<Utc>,
}
```

## Performance Requirements

- Stock query: < 10ms
- Reservation: < 50ms
- Bulk operations: 1000 items/second
- Event processing: < 100ms
- Cache hit ratio: > 95%
- Concurrent operations: 10K+

## Estimated Timeline

- **Total Duration**: 8-10 weeks for a single developer
- **Phase 1-3**: Week 1-2 (Foundation & Domain)
- **Phase 4-6**: Week 2-3 (Core Features)
- **Phase 7-9**: Week 4-5 (APIs & Integration)
- **Phase 10-12**: Week 5-6 (Optimization & Testing)
- **Phase 13-15**: Week 7-8 (Advanced & Production)

## Success Criteria

1. Real-time stock accuracy > 99.9%
2. < 50ms reservation response time
3. Support for 100K+ SKUs
4. Zero stock discrepancies
5. 99.99% uptime
6. Complete audit trail
7. Multi-warehouse support
8. Comprehensive analytics

## Dependencies

- **Order Service**: Menerima panggilan gRPC untuk mereservasi dan melepaskan stok.
- **Product Service**: Menerima pembaruan produk melalui Kafka dan menyediakan data produk jika diperlukan.
- **PostgreSQL Cluster**: Penyimpanan utama untuk data inventaris.
- **Redis Cluster**: Untuk caching data stok yang sering diakses.
- **Apache Kafka**: Untuk menerima event pembaruan produk dan memublikasikan event perubahan stok.

## Risk Mitigation

1.  **Race Conditions**: Terapkan _optimistic locking_ pada tabel inventaris untuk mencegah masalah saat ada banyak permintaan reservasi secara bersamaan.
2.  **Stock Discrepancies**: Jadwalkan proses rekonsiliasi rutin antara data di database dan data fisik (jika ada).
3.  **Performance**: Gunakan caching (Redis) secara agresif untuk data stok yang sering dibaca untuk mengurangi beban pada database.
4.  **Integration Failures**: Konfigurasikan Istio dengan `retry policies` dan `circuit breakers` yang tepat untuk semua panggilan gRPC keluar.

## Inventory Strategies

### Stock Reservation Flow

1. Check availability
2. Create reservation with timeout
3. Lock inventory records
4. Update quantities
5. Publish events
6. Return confirmation

### Stock Reconciliation

- Daily automated counts
- Variance reporting
- Adjustment workflows
- Audit trail maintenance
- Root cause analysis

## Integration Patterns

1.  **Order Service**: Memanggil `InventoryService.ReserveStock` dan `InventoryService.ReleaseStock` melalui **gRPC**.
2.  **Cart Service**: Memanggil `InventoryService.CheckAvailability` melalui **gRPC** untuk memvalidasi ketersediaan produk sebelum dimasukkan ke keranjang.
3.  **Product Service**: Inventory Service akan mengonsumsi event `product.updated` dari Kafka untuk menyinkronkan data produk.

## OpenTelemetry Configuration Example

```rust
// Cargo.toml
[dependencies]
opentelemetry = { version = "0.21", features = ["trace"] }
opentelemetry-otlp = { version = "0.14", features = ["tonic"] }
opentelemetry_sdk = { version = "0.21", features = ["rt-tokio"] }
opentelemetry-http = "0.10"
opentelemetry-semantic-conventions = "0.13"
tracing = "0.1"
tracing-opentelemetry = "0.22"
tracing-subscriber = { version = "0.3", features = ["env-filter"] }
actix-web-opentelemetry = "0.16"

// src/telemetry.rs
use opentelemetry::{global, KeyValue};
use opentelemetry_otlp::WithExportConfig;
use opentelemetry_sdk::{
    propagation::TraceContextPropagator,
    runtime,
    trace::{self, RandomIdGenerator, Sampler},
    Resource,
};
use opentelemetry_semantic_conventions::resource::SERVICE_NAME;
use tracing_subscriber::{layer::SubscriberExt, Registry};

pub fn init_telemetry() -> Result<(), Box<dyn std::error::Error>> {
    // Configure W3C Trace Context propagator
    global::set_text_map_propagator(TraceContextPropagator::new());

    let otlp_exporter = opentelemetry_otlp::new_exporter()
        .tonic()
        .with_endpoint(std::env::var("OTEL_EXPORTER_OTLP_ENDPOINT")
            .unwrap_or_else(|_| "http://localhost:4317".to_string()));

    let tracer = opentelemetry_otlp::new_pipeline()
        .tracing()
        .with_exporter(otlp_exporter)
        .with_trace_config(
            trace::config()
                .with_sampler(Sampler::AlwaysOn)
                .with_id_generator(RandomIdGenerator::default())
                .with_resource(Resource::new(vec![
                    KeyValue::new(SERVICE_NAME, "inventory-service"),
                    KeyValue::new("service.version", "1.0.0"),
                    KeyValue::new("deployment.environment", "production"),
                ])),
        )
        .install_batch(runtime::Tokio)?;

    let telemetry = tracing_opentelemetry::layer().with_tracer(tracer);
    let subscriber = Registry::default().with(telemetry);

    tracing::subscriber::set_global_default(subscriber)?;

    Ok(())
}

// src/main.rs
use actix_web::{web, App, HttpServer, middleware};
use actix_web_opentelemetry::RequestTracing;
use tracing::{info, instrument};

mod telemetry;

#[actix_web::main]
async fn main() -> std::io::Result<()> {
    // Initialize OpenTelemetry
    telemetry::init_telemetry().expect("Failed to initialize telemetry");

    HttpServer::new(|| {
        App::new()
            // Add OpenTelemetry middleware for automatic W3C header propagation
            .wrap(RequestTracing::new())
            .wrap(middleware::Logger::default())
            .service(web::resource("/api/inventory/{product_id}")
                .route(web::get().to(get_inventory)))
            .service(web::resource("/api/inventory/reserve")
                .route(web::post().to(reserve_inventory)))
    })
    .bind("0.0.0.0:8005")?
    .run()
    .await
}

#[instrument]
async fn get_inventory(product_id: web::Path<String>) -> impl actix_web::Responder {
    info!("Getting inventory for product: {}", product_id);
    // Spans are automatically created with W3C context propagation
    // Business logic here
    web::Json(serde_json::json!({
        "product_id": product_id.as_str(),
        "quantity": 100
    }))
}

#[instrument]
async fn reserve_inventory(reservation: web::Json<ReservationRequest>) -> impl actix_web::Responder {
    let span = tracing::Span::current();
    span.record("reservation.product_id", &reservation.product_id);
    span.record("reservation.quantity", reservation.quantity);

    // Business logic with automatic context propagation
    info!("Reserving inventory");

    web::Json(serde_json::json!({
        "reservation_id": "res-123",
        "status": "reserved"
    }))
}
```

## Next Steps After Inventory Service

1. Integrate with Order Service
2. Setup warehouse integrations
3. Implement analytics dashboard
4. Configure automated reordering
5. Plan mobile inventory app
