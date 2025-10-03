# Media Service Implementation Plan

## Overview

Media Service adalah microservice yang bertanggung jawab untuk mengelola semua media assets (images, videos, documents) dalam aplikasi e-commerce Azem-Byte. Service ini menggunakan MinIO sebagai object storage yang S3-compatible dan menyediakan CDN-ready URLs untuk akses yang cepat.

## Technology Stack

- **Language**: Go 1.21+
- **Framework**: Fiber v2
- **Object Storage**: MinIO (S3-compatible)
- **Image Processing**: imaging library
- **CDN**: CloudFront/Cloudflare (optional)
- **Database**: PostgreSQL (metadata storage)
- **Cache**: Redis (URL caching)
- **Message Queue**: Apache Kafka
- **Testing**: Go testing + Testify
- **Monitoring**: Prometheus + OpenTelemetry
- **Tracing**: OpenTelemetry SDK with W3C TraceContext propagation

## Implementation Tasks

### Phase 1: Project Setup & Foundation

- [ ] Initialize Go module with proper structure
- [ ] Setup Fiber framework with middleware
- [ ] Configure project layout (handlers, services, storage)
- [ ] Setup configuration management
- [ ] Implement structured logging
- [ ] Create Dockerfile with multi-stage build
- [ ] Setup development environment
- [ ] Configure error handling

### Phase 2: MinIO Integration

- [ ] Setup MinIO client configuration
- [ ] Create bucket management service
- [ ] Implement connection pooling
- [ ] Configure bucket policies
- [ ] Setup bucket versioning
- [ ] Implement lifecycle policies
- [ ] Create bucket replication
- [ ] Setup access control

### Phase 3: File Upload System

- [ ] Implement multipart upload handler
- [ ] Create file validation (type, size)
- [ ] Build virus scanning integration
- [ ] Implement chunked uploads
- [ ] Add resumable upload support
- [ ] Create upload progress tracking
- [ ] Implement concurrent uploads
- [ ] Add upload rate limiting

### Phase 4: Image Processing

- [ ] Implement image resizing
- [ ] Create thumbnail generation
- [ ] Add format conversion (WebP, AVIF)
- [ ] Implement image optimization
- [ ] Create watermarking feature
- [ ] Add EXIF data handling
- [ ] Implement smart cropping
- [ ] Build batch processing

### Phase 5: Storage Management

- [ ] Create storage abstraction layer
- [ ] Implement file organization strategy
- [ ] Build metadata storage in PostgreSQL
- [ ] Create file deduplication
- [ ] Implement storage quotas
- [ ] Add storage analytics
- [ ] Create cleanup jobs
- [ ] Build migration tools

### Phase 6: CDN Integration

- [ ] Implement CDN URL generation
- [ ] Create signed URL support
- [ ] Build cache invalidation
- [ ] Implement edge location routing
- [ ] Add CDN failover
- [ ] Create CDN analytics
- [ ] Implement bandwidth optimization
- [ ] Setup CDN security headers

### Phase 7: API Implementation

- [ ] Create POST /api/media/upload
- [ ] Implement GET /api/media/:id
- [ ] Build DELETE /api/media/:id
- [ ] Add POST /api/media/bulk-upload
- [ ] Create GET /api/media/search
- [ ] Implement image transformation APIs
- [ ] Add metadata management APIs
- [ ] Build admin APIs

### Phase 8: Security Implementation

- [ ] Implement access control
- [ ] Add file type validation
- [ ] Create malware scanning
- [ ] Implement rate limiting
- [ ] Add IP whitelisting
- [ ] Create audit logging
- [ ] Implement encryption at rest
- [ ] Add DDoS protection

### Phase 9: Performance Optimization

- [ ] Implement lazy loading strategies
- [ ] Create image caching layers
- [ ] Add progressive image loading
- [ ] Implement CDN prefetching
- [ ] Optimize database queries
- [ ] Configure Istio DestinationRules for gRPC traffic management
- [ ] Create performance monitoring
- [ ] Implement auto-scaling

### Phase 10: Event Integration

- [ ] Setup Kafka integration
- [ ] Create media upload events
- [ ] Implement processing events
- [ ] Add deletion events
- [ ] Create analytics events
- [ ] Implement event replay
- [ ] Add event monitoring
- [ ] Build event-driven workflows

### Phase 11: Testing Strategy

- [ ] Setup unit test framework
- [ ] Create integration tests
- [ ] Implement upload tests
- [ ] Add performance tests
- [ ] Create security tests
- [ ] Build load tests
- [ ] Implement chaos tests
- [ ] Setup continuous testing

### Phase 12: Monitoring & Observability

- [ ] Implement Prometheus metrics
- [ ] Add custom business metrics
- [ ] Setup OpenTelemetry SDK with W3C TraceContext
- [ ] Configure OTLP exporter
- [ ] Add storage metrics
- [ ] Create bandwidth monitoring
- [ ] Build alerting rules
- [ ] Create dashboards

### Phase 13: Advanced Features

- [ ] Implement video processing
- [ ] Add document preview
- [ ] Create image recognition
- [ ] Build OCR capabilities
- [ ] Implement 360° image support
- [ ] Add AR/VR asset support
- [ ] Create dynamic resizing
- [ ] Build smart compression

### Phase 14: Integration Services

- [ ] Integrate with Product Service
- [ ] Connect to User Service
- [ ] Implement Review Service integration
- [ ] Add CMS integration
- [ ] Create backup integration
- [ ] Build analytics integration
- [ ] Implement third-party CDN
- [ ] Setup monitoring integration

### Phase 14.5: Service-to-Service Integration

- [ ] Implement internal Product Service integration
- [ ] Create internal Review Service integration
- [ ] Build media upload APIs for other services
- [ ] Add media variant generation for products
- [ ] Implement service authentication middleware
- [ ] Create correlation ID tracking
- [ ] Add internal API rate limiting
- [ ] Build service health monitoring

### Phase 15: Production Readiness

- [ ] Implement health checks
- [ ] Add graceful shutdown
- [ ] Create backup strategies
- [ ] Setup disaster recovery
- [ ] Implement feature flags
- [ ] Add performance profiling
- [ ] Create runbooks
- [ ] Final production audit

## API Endpoints & Services

Media Service akan mengekspos dua jenis antarmuka: HTTP API publik untuk upload dan manajemen, dan gRPC Service internal untuk integrasi dengan layanan lain.

### 1. Public HTTP Endpoints (via Kong)

Endpoint ini digunakan oleh klien (seperti frontend) untuk mengunggah media.

- `POST /api/media/upload`: Mengunggah satu file media. Mengembalikan ID media setelah berhasil.
- `POST /api/media/upload/bulk`: Mengunggah beberapa file sekaligus.
- `GET /api/media/:id/status`: Memeriksa status pemrosesan media (misalnya, pembuatan thumbnail).
- `DELETE /api/media/:id`: Menghapus file media.

_Catatan: Pengiriman file media aktual (`GET /media/path/to/file.jpg`) akan ditangani oleh CDN, bukan melalui layanan ini._

### 2. Internal gRPC Service Definition

Layanan ini digunakan oleh layanan lain (misalnya, Product Service) untuk mengelola media yang terkait dengan entitas mereka.

**File:** `media/v1/media.proto`

```protobuf
syntax = "proto3";

package media.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/media/v1;mediav1";

// MediaService menangani asosiasi media dengan entitas lain.
service MediaService {
  // AssociateMedia mengaitkan media yang sudah diunggah dengan entitas lain.
  rpc AssociateMedia(AssociateMediaRequest) returns (AssociateMediaResponse);

  // GetMediaForEntity mengambil daftar URL media untuk entitas tertentu.
  rpc GetMediaForEntity(GetMediaForEntityRequest) returns (GetMediaForEntityResponse);
}

enum EntityType {
  ENTITY_TYPE_UNSPECIFIED = 0;
  ENTITY_TYPE_PRODUCT = 1;
  ENTITY_TYPE_REVIEW = 2;
  ENTITY_TYPE_USER = 3;
}

message AssociateMediaRequest {
  string media_id = 1;
  EntityType entity_type = 2;
  string entity_id = 3;
}

message AssociateMediaResponse {
  bool success = 1;
}

message MediaURL {
  string variant_name = 1; // "thumbnail", "medium", "large", "original"
  string url = 2;
}

message GetMediaForEntityRequest {
  EntityType entity_type = 1;
  string entity_id = 2;
}

message GetMediaForEntityResponse {
  repeated MediaURL media_urls = 1;
}
```

## MinIO Configuration

```yaml
# minio-config.yaml
minio:
  endpoint: minio.azem-byte.local:9000
  access_key: ${MINIO_ACCESS_KEY}
  secret_key: ${MINIO_SECRET_KEY}
  use_ssl: true
  region: us-east-1

buckets:
  products:
    name: azem-products
    policy: public-read
    versioning: enabled
    lifecycle:
      - id: delete-old-versions
        days: 90

  users:
    name: azem-users
    policy: private
    versioning: enabled

  reviews:
    name: azem-reviews
    policy: public-read
    versioning: disabled

storage:
  max_file_size: 50MB
  allowed_types:
    - image/jpeg
    - image/png
    - image/webp
    - image/gif
    - video/mp4
    - application/pdf
```

## Image Processing Pipeline

```go
type ImageVariant struct {
    Name      string
    Width     int
    Height    int
    Quality   int
    Format    string
}

var ProductImageVariants = []ImageVariant{
    {Name: "thumbnail", Width: 150, Height: 150, Quality: 80, Format: "webp"},
    {Name: "small", Width: 300, Height: 300, Quality: 85, Format: "webp"},
    {Name: "medium", Width: 600, Height: 600, Quality: 85, Format: "webp"},
    {Name: "large", Width: 1200, Height: 1200, Quality: 90, Format: "webp"},
    {Name: "original", Width: 0, Height: 0, Quality: 100, Format: "original"},
}
```

## CDN URL Structure

```
https://cdn.azem-byte.com/{bucket}/{path}/{filename}_{variant}.{ext}

Examples:
- https://cdn.azem-byte.com/products/2024/01/laptop-asus_thumbnail.webp
- https://cdn.azem-byte.com/products/2024/01/laptop-asus_large.webp
- https://cdn.azem-byte.com/users/avatars/user123_medium.webp
```

## OpenTelemetry Configuration

```go
// otel/config.go
package otel

import (
    "context"
    "go.opentelemetry.io/otel"
    "go.opentelemetry.io/otel/exporters/otlp/otlptrace"
    "go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracegrpc"
    "go.opentelemetry.io/otel/propagation"
    "go.opentelemetry.io/otel/sdk/resource"
    "go.opentelemetry.io/otel/sdk/trace"
    semconv "go.opentelemetry.io/otel/semconv/v1.17.0"
)

func InitTracer(serviceName string) (*trace.TracerProvider, error) {
    exporter, err := otlptrace.New(
        context.Background(),
        otlptracegrpc.NewClient(
            otlptracegrpc.WithEndpoint("localhost:4317"),
            otlptracegrpc.WithInsecure(),
        ),
    )

    res, err := resource.New(
        context.Background(),
        resource.WithAttributes(
            semconv.ServiceName(serviceName),
            semconv.ServiceVersion("1.0.0"),
        ),
    )

    tp := trace.NewTracerProvider(
        trace.WithBatcher(exporter),
        trace.WithResource(res),
    )

    otel.SetTracerProvider(tp)
    otel.SetTextMapPropagator(
        propagation.NewCompositeTextMapPropagator(
            propagation.TraceContext{},
            propagation.Baggage{},
        ),
    )

    return tp, nil
}
```

## Estimated Timeline

- **Total Duration**: 6-8 weeks for a single developer
- **Phase 1-3**: Week 1-2 (Foundation & MinIO)
- **Phase 4-6**: Week 2-3 (Processing & CDN)
- **Phase 7-9**: Week 3-4 (APIs & Security)
- **Phase 10-12**: Week 4-5 (Integration & Monitoring)
- **Phase 13-15**: Week 5-6 (Advanced & Production)

## Success Criteria

1. < 100ms upload response time for images < 5MB
2. 99.9% uptime for media serving
3. Automatic image optimization reducing size by 40%+
4. Support for 10K+ concurrent uploads
5. CDN cache hit ratio > 90%
6. Zero data loss
7. Complete audit trail
8. Multi-region replication

## Dependencies

- **MinIO Cluster**: Sebagai object storage utama yang S3-compatible.
- **PostgreSQL**: Untuk menyimpan metadata file (misalnya, ID media, tipe entitas, ID entitas).
- **Redis**: Untuk caching URL media yang sering diakses.
- **Apache Kafka**: Untuk memublikasikan event (misalnya, `media.uploaded`, `media.processed`).
- **Product Service & Review Service**: Sebagai pemanggil utama dari gRPC service internal.

## Risk Mitigation

1. **Storage Failure**: MinIO replication across zones
2. **Performance Issues**: CDN caching and optimization
3. **Security Threats**: Malware scanning and access control
4. **Bandwidth Costs**: Image optimization and caching
5. **Data Loss**: Versioning and backup strategies
6. **Service Communication**: Configure Istio with retry policies, circuit breakers, and connection pooling for gRPC traffic management

## Integration Points

1.  **Product Service**: Memanggil `MediaService.AssociateMedia` (gRPC) setelah gambar produk diunggah dan `MediaService.GetMediaForEntity` (gRPC) untuk menampilkan gambar.
2.  **Review Service**: Memanggil `MediaService.AssociateMedia` (gRPC) ketika pengguna melampirkan gambar pada ulasan.
3.  **Frontend**: Mengunggah file langsung ke endpoint `POST /api/media/upload` (HTTP) dan menerima ID media, yang kemudian dikirim ke layanan backend lain (misalnya, saat membuat produk baru).

## Next Steps After Media Service

1. Setup MinIO cluster with replication
2. Configure CDN distribution
3. Implement image optimization pipeline
4. Create upload widgets for frontend
5. Plan mobile-optimized delivery
