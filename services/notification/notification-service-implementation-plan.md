# Notification Service Implementation Plan

## Overview

Notification Service adalah microservice yang mengelola semua komunikasi dengan pengguna melalui berbagai channel (email, SMS, push notification, in-app) dalam aplikasi e-commerce Azem-Byte. Service ini menyediakan sistem notifikasi yang reliable, scalable, dan trackable dengan template management dan personalization.

## Technology Stack

- **Language**: Node.js 20 LTS + TypeScript
- **Framework**: NestJS
- **Message Queue**: Bull (Redis-based)
- **Database**: MongoDB for templates & logs
- **Email**: SendGrid, AWS SES
- **SMS**: Twilio, Vonage
- **Push**: Firebase Cloud Messaging
- **Template Engine**: Handlebars
- **Testing**: Jest + Supertest
- **Tracing**: OpenTelemetry SDK with W3C TraceContext propagation

## Implementation Tasks

### Phase 1: Project Setup & Foundation

- [ ] Initialize NestJS project with TypeScript
- [ ] Setup modular architecture
- [ ] Configure environment management
- [ ] Implement structured logging
- [ ] Setup error handling framework
- [ ] Create Docker configuration
- [ ] Configure development environment
- [ ] Setup API documentation

### Phase 2: Database & Queue Setup

- [ ] Setup MongoDB connection
- [ ] Design notification schema
- [ ] Create template storage
- [ ] Design delivery logs
- [ ] Setup Bull queue configuration
- [ ] Implement queue monitoring
- [ ] Create dead letter queues
- [ ] Setup data retention policies

### Phase 3: Channel Integration

- [ ] Implement email channel (SendGrid)
- [ ] Add SMS channel (Twilio)
- [ ] Create push notification (FCM)
- [ ] Build in-app notifications
- [ ] Add WhatsApp integration
- [ ] Implement webhook channel
- [ ] Create Slack integration
- [ ] Setup channel failover

### Phase 4: Template Management

- [ ] Design template schema
- [ ] Implement template CRUD
- [ ] Create template versioning
- [ ] Build template variables
- [ ] Add template preview
- [ ] Implement localization
- [ ] Create template testing
- [ ] Add template analytics

### Phase 5: Notification Engine

- [ ] Create notification router
- [ ] Implement channel selection
- [ ] Build delivery orchestration
- [ ] Add retry mechanisms
- [ ] Create rate limiting
- [ ] Implement batching
- [ ] Add priority queues
- [ ] Build scheduling system

### Phase 6: Personalization & Targeting

- [ ] Implement user preferences
- [ ] Create segmentation engine
- [ ] Build dynamic content
- [ ] Add A/B testing support
- [ ] Implement timezone handling
- [ ] Create language detection
- [ ] Add device targeting
- [ ] Build audience management

### Phase 7: API Implementation

- [ ] Create POST /api/notifications/send
- [ ] Implement GET /api/notifications/status
- [ ] Build notification preferences API
- [ ] Add template management APIs
- [ ] Create analytics endpoints
- [ ] Implement webhook APIs
- [ ] Add admin APIs
- [ ] Build bulk operations

### Phase 8: Event-Driven Integration

- [ ] Setup Kafka consumer
- [ ] Create event mappings
- [ ] Implement event processors
- [ ] Build notification triggers
- [ ] Add event filtering
- [ ] Create event aggregation
- [ ] Implement event replay
- [ ] Setup monitoring

### Phase 8.5: Service-to-Service Integration

- [ ] Implement internal Order Service integration
- [ ] Create internal Payment Service integration
- [ ] Build internal Inventory Service integration
- [ ] Add notification trigger APIs for other services
- [ ] Implement service authentication middleware
- [ ] Create correlation ID tracking
- [ ] Add internal API rate limiting
- [ ] Build service health monitoring

### Phase 9: Delivery Tracking

- [ ] Implement delivery status tracking
- [ ] Create bounce handling
- [ ] Build click tracking
- [ ] Add open tracking
- [ ] Implement unsubscribe handling
- [ ] Create feedback loops
- [ ] Build reputation monitoring
- [ ] Add deliverability metrics

### Phase 10: User Preferences

- [ ] Create preference schema
- [ ] Build preference UI APIs
- [ ] Implement opt-out management
- [ ] Add frequency capping
- [ ] Create quiet hours
- [ ] Build channel preferences
- [ ] Implement subscription topics
- [ ] Add preference inheritance

### Phase 11: Testing Strategy

- [ ] Setup unit test framework
- [ ] Create integration tests
- [ ] Implement channel mock tests
- [ ] Add template tests
- [ ] Create load tests
- [ ] Build delivery tests
- [ ] Implement E2E tests
- [ ] Setup continuous testing

### Phase 12: Monitoring & Analytics

- [ ] Implement delivery metrics
- [ ] Add channel performance
- [ ] Create engagement tracking
- [ ] Build cost monitoring
- [ ] Setup OpenTelemetry SDK with W3C TraceContext propagation
- [ ] Configure OTLP exporter for Jaeger/Zipkin
- [ ] Implement automatic instrumentation for NestJS
- [ ] Add manual spans for notification operations
- [ ] Configure W3C Trace Context headers (traceparent, tracestate)
- [ ] Setup baggage propagation for cross-service context
- [ ] Implement error tracking
- [ ] Add custom dashboards
- [ ] Create alerting rules
- [ ] Build reporting APIs

### Phase 13: Advanced Features

- [ ] Implement rich notifications
- [ ] Add interactive messages
- [ ] Create notification center
- [ ] Build digest notifications
- [ ] Implement smart delivery
- [ ] Add fallback channels
- [ ] Create notification workflows
- [ ] Build campaign management

### Phase 14: Compliance & Security

- [ ] Implement GDPR compliance
- [ ] Add CAN-SPAM compliance
- [ ] Create audit logging
- [ ] Implement data encryption
- [ ] Add access controls
- [ ] Create consent management
- [ ] Build data retention
- [ ] Setup security scanning

### Phase 15: Production Readiness

- [ ] Implement health checks
- [ ] Add graceful shutdown
- [ ] Create backup procedures
- [ ] Setup monitoring alerts
- [ ] Implement rate limiting
- [ ] Configure Istio circuit breaker policies via DestinationRules
- [ ] Create runbooks
- [ ] Final production audit

## API Endpoints & Services

Notification Service berinteraksi dengan sistem lain terutama melalui antarmuka asinkron (Kafka) dan gRPC.

### 1. Public HTTP Endpoints (via Kong)

Endpoint ini terutama untuk manajemen dan tujuan administratif.

- `GET /api/notifications/templates`: Mengelola template notifikasi.
- `GET /api/notifications/stats`: Melihat statistik pengiriman.
- `GET /api/users/:id/preferences`: Mengelola preferensi notifikasi pengguna.

### 2. Internal gRPC Service Definition

Layanan ini digunakan oleh layanan lain untuk memicu notifikasi secara sinkron.

**File:** `notification/v1/notification.proto`

```protobuf
syntax = "proto3";

package notification.v1;

import "google/protobuf/struct.proto";

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/notification/v1;notificationv1";

// NotificationService menangani pengiriman notifikasi.
service NotificationService {
  // SendNotification mengirimkan notifikasi berdasarkan template.
  rpc SendNotification(SendNotificationRequest) returns (SendNotificationResponse);
}

message SendNotificationRequest {
  string recipient_id = 1;       // ID pengguna penerima
  string template_name = 2;      // Nama template yang akan digunakan
  google.protobuf.Struct payload = 3; // Data untuk mengisi variabel di template
  repeated string channels = 4;    // Channel pengiriman (misalnya, "email", "sms"), jika kosong, gunakan default
}

message DeliveryStatus {
  string channel = 1;
  string status = 2; // "sent", "failed", "queued"
  string message_id = 3;
}

message SendNotificationResponse {
  string notification_id = 1;
  repeated DeliveryStatus delivery_statuses = 2;
}
```

### 3. Asynchronous Integration (Kafka Topics)

Ini adalah metode integrasi utama. Notification Service akan "mendengarkan" topik-topik berikut:

- `orders.status.updated`
- `payments.status.updated`
- `inventory.stock.low`
- `users.registered`

## Notification Types

### Transactional Notifications

```typescript
interface TransactionalNotification {
  // Order notifications
  ORDER_CONFIRMED;
  ORDER_SHIPPED;
  ORDER_DELIVERED;
  ORDER_CANCELLED;

  // Payment notifications
  PAYMENT_SUCCESS;
  PAYMENT_FAILED;
  REFUND_PROCESSED;

  // Account notifications
  WELCOME_EMAIL;
  PASSWORD_RESET;
  EMAIL_VERIFICATION;
  ACCOUNT_UPDATED;
}
```

### Marketing Notifications

```typescript
interface MarketingNotification {
  // Promotional
  SALE_ANNOUNCEMENT;
  NEW_PRODUCT_LAUNCH;
  PERSONALIZED_OFFERS;

  // Engagement
  CART_ABANDONMENT;
  WISHLIST_REMINDER;
  REVIEW_REQUEST;
  LOYALTY_POINTS;
}
```

## Channel Configuration

### Email Channel

- HTML/Text templates
- Attachment support
- Tracking pixels
- Custom headers
- SPF/DKIM setup

### SMS Channel

- 160 character limit
- Unicode support
- Short links
- Delivery reports
- Number validation

### Push Notifications

- Rich media support
- Deep linking
- Silent notifications
- Topic subscriptions
- Badge management

## Estimated Timeline

- **Total Duration**: 7-9 weeks for a single developer
- **Phase 1-3**: Week 1-2 (Foundation & Channels)
- **Phase 4-6**: Week 2-3 (Templates & Engine)
- **Phase 7-9**: Week 4-5 (APIs & Tracking)
- **Phase 10-12**: Week 5-6 (Preferences & Analytics)
- **Phase 13-15**: Week 7-8 (Advanced & Production)

## Success Criteria

1. 99.9% delivery success rate
2. < 1 minute delivery time
3. Support for 1M+ notifications/day
4. Multi-channel orchestration
5. Complete delivery tracking
6. 95%+ test coverage
7. Full compliance adherence
8. Comprehensive analytics

## Dependencies

- **MongoDB Cluster**: Untuk menyimpan template dan log pengiriman.
- **Redis (Bull)**: Sebagai message queue untuk memproses pengiriman.
- **Penyedia Layanan Eksternal**: SendGrid (email), Twilio (SMS), Firebase (push).
- **Layanan Internal (Pemanggil gRPC)**: Order Service, Payment Service, dll.
- **Apache Kafka**: Sebagai konsumen utama untuk trigger notifikasi berbasis event.

## Risk Mitigation

1. **Provider Downtime**: Multi-provider failover
2. **Rate Limits**: Intelligent throttling
3. **Delivery Failures**: Retry mechanisms
4. **Spam Filters**: Reputation management
5. **Cost Overruns**: Budget alerts and caps
6. **Service Communication**: Configure Istio with retry policies, circuit breakers, and connection pooling for gRPC traffic management

## Integration Architecture

```mermaid
graph TD
    subgraph "Event Sources"
        Kafka[Apache Kafka]
        OrderService[Order Service]
        PaymentService[Payment Service]
    end

    subgraph "Notification Service"
        direction LR
        Consumer[Kafka Consumer]
        GRPC_Server[gRPC Server]
        Engine[Notification Engine]
        Queue[Redis Queue]
        TemplateDB[MongoDB Templates]
    end

    subgraph "External Providers"
        SendGrid[SendGrid]
        Twilio[Twilio]
        FCM[Firebase]
    end

    Kafka -- Events --> Consumer
    OrderService -- gRPC Call --> GRPC_Server
    PaymentService -- gRPC Call --> GRPC_Server

    Consumer --> Engine
    GRPC_Server --> Engine
    Engine --> Queue
    Engine -- Reads --> TemplateDB

    subgraph "Queue Workers"
        Worker1[Worker 1]
        Worker2[Worker 2]
    end

    Queue --> Worker1
    Queue --> Worker2

    Worker1 --> SendGrid
    Worker1 --> Twilio
    Worker2 --> FCM
```

## Performance Optimization

1. **Queue Processing**: Parallel workers
2. **Template Caching**: Redis cache
3. **Batch Sending**: Group similar notifications
4. **Connection Pooling**: Reuse provider connections
5. **Async Processing**: Non-blocking operations

## OpenTelemetry Configuration Example

```typescript
// tracing.module.ts
import { Module } from "@nestjs/common";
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
import { NestInstrumentation } from "@opentelemetry/instrumentation-nestjs-core";
import { HttpInstrumentation } from "@opentelemetry/instrumentation-http";
import { MongoDBInstrumentation } from "@opentelemetry/instrumentation-mongodb";
import { RedisInstrumentation } from "@opentelemetry/instrumentation-redis-4";

@Module({})
export class TracingModule {
  static forRoot() {
    const traceExporter = new OTLPTraceExporter({
      url: process.env.OTEL_EXPORTER_OTLP_ENDPOINT || "http://localhost:4317",
    });

    const sdk = new NodeSDK({
      resource: new Resource({
        [SemanticResourceAttributes.SERVICE_NAME]: "notification-service",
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
        new NestInstrumentation(),
        new HttpInstrumentation(),
        new MongoDBInstrumentation(),
        new RedisInstrumentation(),
      ],
    });

    sdk.start();

    return {
      module: TracingModule,
    };
  }
}

// main.ts
import { NestFactory } from "@nestjs/core";
import { AppModule } from "./app.module";
import { TracingModule } from "./tracing.module";

async function bootstrap() {
  // Initialize OpenTelemetry before creating the app
  TracingModule.forRoot();

  const app = await NestFactory.create(AppModule);

  // Global middleware for trace context
  app.use((req, res, next) => {
    // W3C headers (traceparent, tracestate) are automatically handled
    next();
  });

  await app.listen(8006);
}
bootstrap();

// notification.service.ts
import { Injectable } from "@nestjs/common";
import { trace, context, SpanStatusCode } from "@opentelemetry/api";

@Injectable()
export class NotificationService {
  private tracer = trace.getTracer("notification-service");

  async sendNotification(notification: NotificationDto) {
    const span = this.tracer.startSpan("notification.send", {
      attributes: {
        "notification.type": notification.type,
        "notification.channel": notification.channel,
        "notification.recipient": notification.recipient,
      },
    });

    return context.with(trace.setSpan(context.active(), span), async () => {
      try {
        // Send notification with automatic context propagation
        const result = await this.processNotification(notification);

        span.setAttributes({
          "notification.status": "sent",
          "notification.message_id": result.messageId,
        });

        return result;
      } catch (error) {
        span.recordException(error);
        span.setStatus({
          code: SpanStatusCode.ERROR,
          message: error.message,
        });
        throw error;
      } finally {
        span.end();
      }
    });
  }

  async processNotification(notification: NotificationDto) {
    // Channel-specific processing with automatic trace propagation
    switch (notification.channel) {
      case "email":
        return this.sendEmail(notification);
      case "sms":
        return this.sendSMS(notification);
      case "push":
        return this.sendPush(notification);
    }
  }
}
```

## Next Steps After Notification Service

1. Integrate with all microservices
2. Setup notification analytics
3. Configure marketing campaigns
4. Implement notification center UI
5. Plan mobile push optimization
