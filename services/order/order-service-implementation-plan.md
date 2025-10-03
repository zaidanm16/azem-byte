# Order Service Implementation Plan

## Overview

Order Service adalah microservice yang mengelola seluruh lifecycle pesanan dalam aplikasi e-commerce Azem-Byte, dari pembuatan order hingga pengiriman. Service ini dibangun menggunakan Java dengan Spring Boot framework dan menerapkan saga pattern untuk distributed transactions.

## Technology Stack

- **Language**: Java 17 LTS
- **Framework**: Spring Boot 3.x + Spring Cloud
- **Database**: PostgreSQL with Spring Data JPA
- **Message Queue**: Apache Kafka
- **State Machine**: Spring State Machine
- **API Documentation**: SpringDoc OpenAPI
- **Testing**: JUnit 5 + Mockito + TestContainers
- **Build Tool**: Gradle
- **Monitoring**: Micrometer + Prometheus
- **Tracing**: OpenTelemetry SDK with W3C TraceContext propagation

## Implementation Tasks

### Phase 1: Project Setup & Foundation

- [ ] Initialize Spring Boot project with Java 17
- [ ] Setup multi-module Gradle structure
- [ ] Configure Spring Boot with necessary starters
- [ ] Setup database configuration with HikariCP
- [ ] Implement exception handling framework
- [ ] Configure logging with Logback
- [ ] Create Docker configuration
- [ ] Setup development profiles

### Phase 2: Database Design

- [ ] Design order aggregate schema
- [ ] Create order items table structure
- [ ] Design order status tracking
- [ ] Implement audit fields
- [ ] Setup JPA entities and relationships
- [ ] Configure database migrations with Flyway
- [ ] Create indexes for performance
- [ ] Implement soft delete strategy

### Phase 3: Domain Model Implementation

- [ ] Create Order aggregate root
- [ ] Implement OrderItem value object
- [ ] Design OrderStatus enumeration
- [ ] Create ShippingInfo value object
- [ ] Implement PaymentInfo entity
- [ ] Build domain events
- [ ] Create domain services
- [ ] Implement business invariants

### Phase 4: Order State Machine

- [ ] Design order state transitions
- [ ] Implement Spring State Machine config
- [ ] Create state change listeners
- [ ] Build state persistence
- [ ] Implement state guards
- [ ] Add state machine actions
- [ ] Create state history tracking
- [ ] Handle state rollbacks

### Phase 5: Core Order Operations

- [ ] Implement create order endpoint
- [ ] Build order validation service
- [ ] Create order calculation logic
- [ ] Implement order status updates
- [ ] Add order cancellation
- [ ] Build order modification
- [ ] Create order search
- [ ] Implement order archival

### Phase 6: Saga Implementation

- [ ] Design order fulfillment saga
- [ ] Implement saga orchestrator
- [ ] Create compensation logic
- [ ] Build saga state persistence
- [ ] Implement timeout handling
- [ ] Add saga monitoring
- [ ] Create saga recovery
- [ ] Test saga scenarios

### Phase 7: Integration Services

- [ ] Integrate with Cart Service
- [ ] Connect to Inventory Service
- [ ] Implement Payment Service calls
- [ ] Add User Service integration
- [ ] Create Shipping Service connector
- [ ] Build Notification triggers
- [ ] Implement Tax Service calls
- [ ] Configure Istio circuit breaker policies via DestinationRules

### Phase 8.5: Service-to-Service Integration

- [ ] Implement internal Payment Service client
- [ ] Create internal Inventory Service client
- [ ] Build internal Notification Service client
- [ ] Add internal User Service integration
- [ ] Create service authentication middleware
- [ ] Implement correlation ID tracking
- [ ] Add service discovery configuration
- [ ] Build internal API error handling

### Phase 8: Event-Driven Architecture

- [ ] Setup Kafka configuration
- [ ] Design event schemas
- [ ] Implement event publishers
- [ ] Create event consumers
- [ ] Build event store
- [ ] Implement event sourcing
- [ ] Add event replay capability
- [ ] Create event monitoring

### Phase 9: API Implementation

- [ ] Create POST /api/orders endpoint
- [ ] Implement GET /api/orders listing
- [ ] Build GET /api/orders/:id detail
- [ ] Add PUT /api/orders/:id/cancel
- [ ] Create order status webhook
- [ ] Implement order tracking API
- [ ] Add admin order APIs
- [ ] Build order export endpoint

### Phase 10: Business Rules Engine

- [ ] Implement order validation rules
- [ ] Create pricing rules engine
- [ ] Build discount application
- [ ] Add tax calculation rules
- [ ] Implement shipping rules
- [ ] Create fraud detection
- [ ] Add order limits
- [ ] Build custom workflows

### Phase 11: Reporting & Analytics

- [ ] Create order reports
- [ ] Implement sales analytics
- [ ] Build revenue tracking
- [ ] Add performance metrics
- [ ] Create customer insights
- [ ] Implement trend analysis
- [ ] Build dashboard APIs
- [ ] Add export functionality

### Phase 12: Testing Implementation

- [ ] Setup JUnit 5 configuration
- [ ] Write unit tests for domain
- [ ] Create integration tests
- [ ] Implement saga tests
- [ ] Add contract testing
- [ ] Create load tests
- [ ] Build end-to-end tests
- [ ] Setup test data builders

### Phase 13: Performance Optimization & Observability

- [ ] Implement query optimization
- [ ] Add database connection pooling
- [ ] Create caching strategy
- [ ] Optimize batch operations
- [ ] Implement async processing
- [ ] Add pagination optimization
- [ ] Create read replicas support
- [ ] Profile and tune JVM
- [ ] Setup OpenTelemetry SDK with W3C TraceContext propagation
- [ ] Configure OTLP exporter for Jaeger/Zipkin
- [ ] Implement automatic instrumentation for Spring Boot
- [ ] Add manual spans for business operations
- [ ] Configure W3C Trace Context headers (traceparent, tracestate)
- [ ] Setup baggage propagation for cross-service context

### Phase 14: Security & Compliance

- [ ] Implement order authorization
- [ ] Add data encryption
- [ ] Create audit logging
- [ ] Implement PCI compliance
- [ ] Add GDPR features
- [ ] Create data retention
- [ ] Implement access controls
- [ ] Add security scanning

### Phase 15: Production Readiness

- [ ] Implement health checks
- [ ] Add graceful shutdown
- [ ] Create monitoring alerts
- [ ] Setup distributed tracing
- [ ] Implement feature toggles
- [ ] Add chaos engineering
- [ ] Create runbooks
- [ ] Final production audit

## API Endpoints & Services

Order Service memiliki antarmuka HTTP publik untuk klien dan juga bertindak sebagai klien gRPC untuk layanan internal lainnya.

### 1. Public HTTP Endpoints (via Kong)

Endpoint ini digunakan oleh klien (misalnya, Frontend) untuk mengelola pesanan.

- `POST /api/orders/create`: Membuat pesanan baru dari keranjang pengguna.
- `GET /api/orders`: Mendapatkan daftar riwayat pesanan pengguna.
- `GET /api/orders/:id`: Mendapatkan detail pesanan tertentu.
- `PUT /api/orders/:id/cancel`: Membatalkan pesanan.

### 2. Internal gRPC Service Definition

Layanan gRPC ini diekspos untuk menerima pembaruan status dari layanan lain secara sinkron.

**File:** `order/v1/order.proto`

```protobuf
syntax = "proto3";

package order.v1;

import "google/protobuf/struct.proto";

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/order/v1;orderv1";

// OrderCallbackService digunakan oleh layanan lain untuk memperbarui status pesanan.
service OrderCallbackService {
  // UpdatePaymentStatus dipanggil oleh Payment Service setelah pembayaran selesai.
  rpc UpdatePaymentStatus(UpdatePaymentStatusRequest) returns (UpdatePaymentStatusResponse);

  // UpdateInventoryStatus dipanggil oleh Inventory Service setelah stok direservasi/dilepas.
  rpc UpdateInventoryStatus(UpdateInventoryStatusRequest) returns (UpdateInventoryStatusResponse);
}

message UpdatePaymentStatusRequest {
  string order_id = 1;
  string payment_id = 2;
  string status = 3; // "SUCCESS", "FAILED"
  google.protobuf.Struct details = 4;
}

message UpdatePaymentStatusResponse {
  bool success = 1;
}

message UpdateInventoryStatusRequest {
  string order_id = 1;
  string reservation_id = 2;
  string status = 3; // "RESERVED", "RELEASED", "FAILED"
}

message UpdateInventoryStatusResponse {
  bool success = 1;
}
```

## Data Models

### Order Entity

```java
@Entity
public class Order {
    @Id
    private UUID id;
    private String orderNumber;
    private UUID userId;
    private OrderStatus status;
    private BigDecimal subtotal;
    private BigDecimal tax;
    private BigDecimal shipping;
    private BigDecimal total;

    @OneToMany(cascade = CascadeType.ALL)
    private List<OrderItem> items;

    @Embedded
    private ShippingAddress shippingAddress;

    @Embedded
    private PaymentInfo paymentInfo;

    private Instant createdAt;
    private Instant updatedAt;
}
```

## Order State Machine

```
PENDING → PAYMENT_PROCESSING → PAID → PREPARING → SHIPPED → DELIVERED
   ↓            ↓                ↓         ↓          ↓
CANCELLED   PAYMENT_FAILED   CANCELLED  CANCELLED  RETURNED
```

## Estimated Timeline

- **Total Duration**: 8-10 weeks for a single developer
- **Phase 1-3**: Week 1-2 (Foundation & Domain)
- **Phase 4-6**: Week 2-3 (State Machine & Saga)
- **Phase 7-9**: Week 4-5 (Integration & APIs)
- **Phase 10-12**: Week 5-6 (Business Logic & Testing)
- **Phase 13-15**: Week 7-8 (Optimization & Production)

## Success Criteria

1. Support for 1000+ orders/minute
2. < 200ms order creation time
3. 99.9% saga completion rate
4. Zero order data loss
5. 95%+ test coverage
6. Complete audit trail
7. Real-time order tracking
8. Comprehensive analytics

## Dependencies

- **Cart Service**: Untuk mengambil data keranjang melalui **panggilan gRPC**.
- **Inventory Service**: Untuk mereservasi stok melalui **panggilan gRPC**.
- **Payment Service**: Untuk memproses pembayaran melalui **panggilan gRPC**.
- **Notification Service**: Untuk memicu notifikasi melalui **panggilan gRPC** atau **event Kafka**.
- **User Service**: Untuk mengambil detail pengguna dan alamat melalui **panggilan gRPC**.
- **PostgreSQL Database Cluster**: Penyimpanan utama untuk semua data pesanan.
- **Apache Kafka Cluster**: Untuk saga orchestration dan memublikasikan event status pesanan.

## Risk Mitigation

1. **Distributed Transaction Failure**: Implement saga compensation
2. **Performance Bottlenecks**: Use caching and async processing
3. **Data Consistency**: Implement idempotency
4. **Service Failures**: Configure Istio with retry policies, circuit breakers, and connection pooling for gRPC traffic management
5. **Scalability**: Horizontal scaling with sharding

## Saga Workflows

### Order Fulfillment Saga

1.  **Dapatkan Item Keranjang**: Panggil `CartService.GetCartContents` (gRPC).
2.  **Reservasi Inventaris**: Panggil `InventoryService.ReserveStock` (gRPC).
3.  **Proses Pembayaran**: Panggil `PaymentService.ProcessPayment` (gRPC).
4.  **Kirim Notifikasi**: Panggil `NotificationService.SendNotification` (gRPC) atau kirim event ke Kafka.
5.  **Perbarui Status Pesanan**: Simpan status terakhir ke database.
6.  **Publikasikan Event**: Kirim event `order.created` ke Kafka.

### Compensation Flow

- Release inventory reservation
- Refund payment
- Cancel shipping
- Send cancellation notice

## Integration Patterns

1.  **Synchronous (Internal)**: **gRPC** untuk semua interaksi real-time seperti memproses pembayaran dan mereservasi stok. Diterapkan dengan `retry` dan `circuit breaker` dari Istio.
2.  **Asynchronous**: **Kafka** digunakan untuk saga orchestration dan untuk mempublikasikan perubahan status pesanan yang dapat dikonsumsi oleh layanan lain (misalnya, Analytics Service).

## OpenTelemetry Configuration Example

```java
// OpenTelemetryConfig.java
package com.azemByte.order.config;

import io.opentelemetry.api.OpenTelemetry;
import io.opentelemetry.api.trace.propagation.W3CTraceContextPropagator;
import io.opentelemetry.api.baggage.propagation.W3CBaggagePropagator;
import io.opentelemetry.context.propagation.ContextPropagators;
import io.opentelemetry.context.propagation.TextMapPropagator;
import io.opentelemetry.exporter.otlp.trace.OtlpGrpcSpanExporter;
import io.opentelemetry.instrumentation.spring.webmvc.v5_3.SpringWebMvcTelemetry;
import io.opentelemetry.sdk.OpenTelemetrySdk;
import io.opentelemetry.sdk.resources.Resource;
import io.opentelemetry.sdk.trace.SdkTracerProvider;
import io.opentelemetry.sdk.trace.export.BatchSpanProcessor;
import io.opentelemetry.semconv.resource.attributes.ResourceAttributes;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import javax.servlet.Filter;

@Configuration
public class OpenTelemetryConfig {

    @Value("${otel.exporter.otlp.endpoint:http://localhost:4317}")
    private String otlpEndpoint;

    @Bean
    public OpenTelemetry openTelemetry() {
        Resource resource = Resource.getDefault()
            .merge(Resource.create(io.opentelemetry.api.common.Attributes.of(
                ResourceAttributes.SERVICE_NAME, "order-service",
                ResourceAttributes.SERVICE_VERSION, "1.0.0",
                ResourceAttributes.DEPLOYMENT_ENVIRONMENT, "production"
            )));

        OtlpGrpcSpanExporter spanExporter = OtlpGrpcSpanExporter.builder()
            .setEndpoint(otlpEndpoint)
            .build();

        SdkTracerProvider tracerProvider = SdkTracerProvider.builder()
            .addSpanProcessor(BatchSpanProcessor.builder(spanExporter).build())
            .setResource(resource)
            .build();

        // Configure W3C propagators
        ContextPropagators propagators = ContextPropagators.create(
            TextMapPropagator.composite(
                W3CTraceContextPropagator.getInstance(),
                W3CBaggagePropagator.getInstance()
            )
        );

        OpenTelemetrySdk openTelemetry = OpenTelemetrySdk.builder()
            .setTracerProvider(tracerProvider)
            .setPropagators(propagators)
            .buildAndRegisterGlobal();

        return openTelemetry;
    }

    @Bean
    public Filter webMvcTracingFilter(OpenTelemetry openTelemetry) {
        return SpringWebMvcTelemetry.create(openTelemetry).createServletFilter();
    }
}

// application.yml
otel:
  exporter:
    otlp:
      endpoint: ${OTEL_EXPORTER_OTLP_ENDPOINT:http://localhost:4317}
  instrumentation:
    spring-boot:
      enabled: true
    jdbc:
      enabled: true
    kafka:
      enabled: true

// OrderService.java
import io.opentelemetry.api.trace.Span;
import io.opentelemetry.api.trace.Tracer;
import io.opentelemetry.context.Scope;

@Service
public class OrderService {
    private final Tracer tracer;

    public OrderService(OpenTelemetry openTelemetry) {
        this.tracer = openTelemetry.getTracer("order-service");
    }

    public Order createOrder(CreateOrderRequest request) {
        Span span = tracer.spanBuilder("order.create")
            .setAttribute("order.user_id", request.getUserId())
            .startSpan();

        try (Scope scope = span.makeCurrent()) {
            // Business logic with automatic context propagation
            Order order = processOrder(request);
            span.setAttribute("order.id", order.getId());
            return order;
        } finally {
            span.end();
        }
    }
}
```

## Next Steps After Order Service

1. Implement Payment Service integration
2. Setup Inventory Service connection
3. Configure shipping provider APIs
4. Implement order analytics
5. Plan mobile order tracking
