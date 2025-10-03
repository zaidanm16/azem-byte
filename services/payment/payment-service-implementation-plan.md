# Payment Service Implementation Plan

## Overview

Payment Service adalah microservice critical yang menangani semua transaksi pembayaran dalam aplikasi e-commerce Azem-Byte. Service ini mengintegrasikan berbagai payment gateway, mengelola keamanan transaksi, dan memastikan compliance dengan standar PCI-DSS. Dibangun menggunakan Python dengan FastAPI untuk keamanan dan reliability maksimal.

## Technology Stack

- **Language**: Python 3.11+
- **Framework**: FastAPI
- **Database**: PostgreSQL with SQLAlchemy
- **Cache**: Redis
- **Message Queue**: Apache Kafka
- **Payment Gateways**: Stripe, PayPal, Midtrans
- **Security**: PyCryptodome, JWT
- **Testing**: Pytest + pytest-asyncio
- **Monitoring**: Prometheus + OpenTelemetry
- **Tracing**: OpenTelemetry SDK with W3C TraceContext propagation

## Implementation Tasks

### Phase 1: Project Setup & Foundation

- [ ] Initialize Python project with Poetry
- [ ] Setup FastAPI with security middleware
- [ ] Configure project structure for clean architecture
- [ ] Setup environment configuration with Pydantic
- [ ] Implement structured logging with correlation IDs
- [ ] Create secure Dockerfile
- [ ] Setup development environment with docker-compose
- [ ] Configure error handling and recovery

### Phase 2: Database & Security Design

- [ ] Design payment transaction schema
- [ ] Create payment method storage (tokenized)
- [ ] Design audit trail tables
- [ ] Implement encryption for sensitive data
- [ ] Setup database migrations with Alembic
- [ ] Configure SQLAlchemy database connection pooling
- [ ] Implement data retention policies
- [ ] Setup backup and recovery procedures

### Phase 3: Payment Gateway Integration

- [ ] Create payment gateway abstraction layer
- [ ] Implement Stripe integration
- [ ] Add PayPal integration
- [ ] Build Midtrans integration (Indonesia)
- [ ] Create gateway failover mechanism
- [ ] Implement webhook handlers
- [ ] Add gateway health monitoring
- [ ] Setup sandbox environments

### Phase 4: Core Payment Operations

- [ ] Implement payment creation endpoint
- [ ] Build payment authorization flow
- [ ] Create payment capture mechanism
- [ ] Implement refund processing
- [ ] Add partial refund support
- [ ] Create void transaction feature
- [ ] Build recurring payment support
- [ ] Implement payment retry logic

### Phase 5: Security Implementation

- [ ] Implement PCI-DSS compliance measures
- [ ] Create tokenization service
- [ ] Build 3D Secure integration
- [ ] Implement fraud detection rules
- [ ] Add velocity checking
- [ ] Create IP geolocation checks
- [ ] Implement device fingerprinting
- [ ] Setup security monitoring

### Phase 6: Transaction Management

- [ ] Create transaction state machine
- [ ] Implement idempotency keys
- [ ] Build transaction reconciliation
- [ ] Add dispute management
- [ ] Create chargeback handling
- [ ] Implement settlement tracking
- [ ] Build transaction search
- [ ] Add bulk operations support

### Phase 7: API Implementation

- [ ] Create POST /api/payments/create
- [ ] Implement GET /api/payments/:id/status
- [ ] Build POST /api/payments/callback
- [ ] Add POST /api/payments/refund
- [ ] Create payment method APIs
- [ ] Implement webhook endpoints
- [ ] Add admin payment APIs
- [ ] Build reporting endpoints

### Phase 8: Event-Driven Architecture

- [ ] Setup Kafka integration
- [ ] Design payment event schemas
- [ ] Implement event publishing
- [ ] Create event consumers
- [ ] Build event replay mechanism
- [ ] Add event monitoring
- [ ] Implement saga participation
- [ ] Create dead letter handling

### Phase 8.5: Service-to-Service Integration

- [ ] Implement internal Order Service client
- [ ] Create order payment status callbacks
- [ ] Build internal webhook endpoints
- [ ] Add service authentication for internal APIs
- [ ] Implement correlation ID propagation
- [ ] Create payment status notification system
- [ ] Add internal API rate limiting
- [ ] Build service health monitoring

### Phase 9: Compliance & Reporting

- [ ] Implement PCI compliance logging
- [ ] Create transaction reports
- [ ] Build settlement reports
- [ ] Add tax reporting features
- [ ] Implement audit trail APIs
- [ ] Create compliance dashboards
- [ ] Add regulatory reporting
- [ ] Build data export tools

### Phase 10: Wallet & Alternative Payments

- [ ] Implement digital wallet support
- [ ] Add cryptocurrency payments
- [ ] Create BNPL integration
- [ ] Build bank transfer support
- [ ] Implement e-wallet integration
- [ ] Add QR code payments
- [ ] Create payment links
- [ ] Support multi-currency

### Phase 11: Testing Strategy

- [ ] Setup pytest configuration
- [ ] Write unit tests for core logic
- [ ] Create integration tests
- [ ] Implement gateway mock tests
- [ ] Add security testing
- [ ] Create load testing scenarios
- [ ] Build reconciliation tests
- [ ] Setup continuous testing

### Phase 12: Monitoring & Observability

- [ ] Implement transaction monitoring
- [ ] Add payment success metrics
- [ ] Create fraud detection alerts
- [ ] Build performance monitoring
- [ ] Setup OpenTelemetry SDK with W3C TraceContext propagation
- [ ] Configure OTLP exporter for Jaeger/Zipkin
- [ ] Implement automatic instrumentation for FastAPI
- [ ] Add manual spans for payment operations
- [ ] Configure W3C Trace Context headers (traceparent, tracestate)
- [ ] Setup baggage propagation for cross-service context
- [ ] Implement error tracking
- [ ] Add business metrics
- [ ] Create SLA monitoring
- [ ] Build custom dashboards

### Phase 13: Performance Optimization

- [ ] Optimize database queries
- [ ] Configure Istio DestinationRules for gRPC traffic management
- [ ] Add response caching
- [ ] Create batch processing
- [ ] Optimize webhook processing
- [ ] Implement async operations
- [ ] Add rate limiting
- [ ] Profile and optimize

### Phase 14: High Availability

- [ ] Configure Istio circuit breaker policies via DestinationRules
- [ ] Add retry mechanisms
- [ ] Create fallback gateways
- [ ] Build disaster recovery
- [ ] Implement data replication
- [ ] Add health checks
- [ ] Create failover procedures
- [ ] Setup monitoring alerts

### Phase 15: Production Readiness

- [ ] Conduct security audit
- [ ] Perform penetration testing
- [ ] Create runbook documentation
- [ ] Setup 24/7 monitoring
- [ ] Implement on-call procedures
- [ ] Add feature flags
- [ ] Create rollback procedures
- [ ] Final compliance review

## API Endpoints & Services

Payment Service memiliki antarmuka HTTP untuk menerima webhook dari penyedia eksternal dan antarmuka gRPC untuk komunikasi internal.

### 1. Public HTTP Endpoints (Webhooks)

Endpoint ini diekspos melalui Kong dan digunakan oleh penyedia pembayaran eksternal untuk mengirim pembaruan status.

- `POST /api/payments/webhook/stripe`: Menerima webhook dari Stripe.
- `POST /api/payments/webhook/paypal`: Menerima webhook dari PayPal.
- `POST /api/payments/webhook/midtrans`: Menerima webhook dari Midtrans.

### 2. Internal gRPC Service Definition

Layanan ini adalah antarmuka utama yang dipanggil oleh layanan lain (terutama `Order Service`) untuk memulai dan mengelola transaksi.

**File:** `payment/v1/payment.proto`

```protobuf
syntax = "proto3";

package payment.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/payment/v1;paymentv1";

// PaymentService menangani semua proses pembayaran.
service PaymentService {
  // ProcessPayment dipanggil oleh Order Service untuk memulai proses pembayaran.
  rpc ProcessPayment(ProcessPaymentRequest) returns (ProcessPaymentResponse);

  // RefundPayment memproses pengembalian dana untuk sebuah transaksi.
  rpc RefundPayment(RefundPaymentRequest) returns (RefundPaymentResponse);
}

message ProcessPaymentRequest {
  string order_id = 1;         // ID pesanan yang terkait
  int64 amount = 2;              // Jumlah pembayaran
  string currency = 3;         // Mata uang (misalnya, "IDR")
  string customer_id = 4;      // ID pelanggan
  string payment_method_token = 5; // Token metode pembayaran dari klien
}

message ProcessPaymentResponse {
  string payment_id = 1;       // ID unik dari transaksi pembayaran
  string status = 2;             // Status awal ("pending", "requires_action")
  string redirect_url = 3;       // URL jika diperlukan tindakan pengguna (misalnya, 3D Secure)
}

message RefundPaymentRequest {
  string original_payment_id = 1;
  int64 amount = 2;
  string reason = 3;
}

message RefundPaymentResponse {
  string refund_id = 1;
  string status = 2;
}
```

## Security Measures

### PCI-DSS Compliance

- No storage of raw card data
- Tokenization for all sensitive data
- Encrypted data transmission
- Secure key management
- Regular security audits
- Access control and monitoring
- Incident response procedures

### Fraud Prevention

```python
class FraudDetectionRules:
    - Velocity checking (transactions per time)
    - Amount threshold monitoring
    - Geographic anomaly detection
    - Device fingerprint validation
    - Behavioral analysis
    - Machine learning scoring
    - Blacklist checking
```

## Estimated Timeline

- **Total Duration**: 10-12 weeks for a single developer
- **Phase 1-3**: Week 1-2 (Foundation & Gateways)
- **Phase 4-6**: Week 3-4 (Core Features)
- **Phase 7-9**: Week 5-6 (APIs & Compliance)
- **Phase 10-12**: Week 7-8 (Advanced Features)
- **Phase 13-15**: Week 9-10 (Production Ready)

## Success Criteria

1. 99.99% uptime for payment processing
2. < 2 second transaction processing time
3. PCI-DSS Level 1 compliance
4. < 0.1% fraud rate
5. Support for 10K+ transactions/minute
6. 100% transaction reconciliation
7. Zero security vulnerabilities
8. Complete audit trail

## Dependencies

- **Order Service**: Sebagai pemanggil utama `PaymentService` (gRPC) dan sebagai penerima pembaruan status pembayaran (bisa melalui gRPC callback atau Kafka).
- **Penyedia Pembayaran Eksternal**: Stripe, PayPal, Midtrans (melalui API HTTP mereka).
- **PostgreSQL Cluster**: Penyimpanan utama untuk semua data transaksi yang terenkripsi.
- **Apache Kafka**: Untuk memublikasikan event pembayaran (`payment.succeeded`, `payment.failed`).
- **Redis Cluster**: Untuk caching sesi pembayaran dan rate limiting.

## Risk Mitigation

1. **Gateway Downtime**: Multiple gateway failover
2. **Security Breach**: Defense in depth, encryption
3. **Compliance Issues**: Regular audits, monitoring
4. **Performance**: SQLAlchemy connection pooling, async processing
5. **Data Loss**: Real-time replication, backups
6. **Service Communication**: Configure Istio with retry policies, circuit breakers, and connection pooling for gRPC traffic management

## Integration Architecture

```mermaid
graph TD
    OrderService -- gRPC Call --> PaymentService

    subgraph Payment Service
        direction LR
        GRPC_Server[gRPC Server]
        Engine[Payment Engine]
        WebhookHandler[Webhook Handler]
        KafkaProducer[Kafka Producer]
    end

    subgraph External
        Stripe[Stripe API]
        Midtrans[Midtrans API]
    end

    OrderService --> GRPC_Server
    GRPC_Server --> Engine
    Engine --> Stripe
    Engine --> Midtrans

    Stripe -- HTTP Webhook --> WebhookHandler
    Midtrans -- HTTP Webhook --> WebhookHandler
    WebhookHandler --> Engine

    Engine --> KafkaProducer
    KafkaProducer -- Payment Events --> Kafka[Apache Kafka]
```

## Compliance Checklist

- [ ] PCI-DSS certification
- [ ] GDPR compliance
- [ ] SOC 2 compliance
- [ ] ISO 27001 alignment
- [ ] Local regulations (OJK for Indonesia)
- [ ] AML/KYC requirements
- [ ] Data residency compliance

## OpenTelemetry Configuration Example

```python
# otel_config.py
from opentelemetry import trace, baggage
from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor
from opentelemetry.instrumentation.requests import RequestsInstrumentor
from opentelemetry.instrumentation.sqlalchemy import SQLAlchemyInstrumentor
from opentelemetry.instrumentation.redis import RedisInstrumentor
from opentelemetry.instrumentation.kafka import KafkaInstrumentor
from opentelemetry.propagate import set_global_textmap
from opentelemetry.propagators.w3c import W3CTraceContextPropagator, W3CBaggagePropagator
from opentelemetry.propagators.composite import CompositePropagator
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor
import os

def configure_otel(app, service_name="payment-service"):
    # Configure W3C propagators
    set_global_textmap(
        CompositePropagator([
            W3CTraceContextPropagator(),
            W3CBaggagePropagator(),
        ])
    )

    # Configure resource with payment-specific attributes
    resource = Resource.create({
        "service.name": service_name,
        "service.version": "1.0.0",
        "deployment.environment": os.getenv("ENVIRONMENT", "development"),
        "service.namespace": "payment",
        "service.instance.id": os.getenv("HOSTNAME", "local")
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
    RequestsInstrumentor().instrument()  # For payment gateway calls
    SQLAlchemyInstrumentor().instrument()
    RedisInstrumentor().instrument()
    KafkaInstrumentor().instrument()

    return trace.get_tracer(service_name)

# main.py
from fastapi import FastAPI, Request
from otel_config import configure_otel
from opentelemetry import trace, baggage

app = FastAPI()
tracer = configure_otel(app)

@app.middleware("http")
async def add_payment_context(request: Request, call_next):
    # Extract payment-specific context
    with tracer.start_as_current_span("payment.request") as span:
        # Add payment-specific attributes
        if request.headers.get("x-payment-method"):
            span.set_attribute("payment.method", request.headers.get("x-payment-method"))
        if request.headers.get("x-merchant-id"):
            span.set_attribute("payment.merchant_id", request.headers.get("x-merchant-id"))

        response = await call_next(request)
        return response

# payment_service.py
async def process_payment(payment_request):
    with tracer.start_as_current_span("payment.process") as span:
        span.set_attribute("payment.amount", payment_request.amount)
        span.set_attribute("payment.currency", payment_request.currency)
        span.set_attribute("payment.gateway", payment_request.gateway)

        try:
            # Process payment with automatic context propagation
            result = await gateway_client.charge(payment_request)
            span.set_attribute("payment.status", "success")
            span.set_attribute("payment.transaction_id", result.transaction_id)
            return result
        except Exception as e:
            span.set_attribute("payment.status", "failed")
            span.record_exception(e)
            raise
```

## Next Steps After Payment Service

1. Integrate with Order Service
2. Setup fraud monitoring system
3. Configure payment analytics
4. Implement financial reporting
5. Plan payment optimization features
