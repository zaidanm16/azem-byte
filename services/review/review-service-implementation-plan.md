# Review Service Implementation Plan

## Overview

Review Service adalah microservice yang mengelola sistem review dan rating produk dalam aplikasi e-commerce Azem-Byte. Service ini menyediakan fitur review dengan moderasi, analisis sentiment, dan agregasi rating. Dibangun menggunakan Ruby on Rails untuk produktivitas development yang tinggi dengan fitur-fitur built-in yang kaya.

## Technology Stack

- **Language**: Ruby 3.2+
- **Framework**: Ruby on Rails 7.x
- **Database**: PostgreSQL with Active Record
- **Cache**: Redis with Rails.cache
- **Search**: Elasticsearch
- **Background Jobs**: Sidekiq
- **Image Processing**: Active Storage + ImageMagick
- **Testing**: RSpec + FactoryBot
- **API**: Grape or Rails API mode
- **Tracing**: OpenTelemetry SDK with W3C TraceContext propagation

## Implementation Tasks

### Phase 1: Project Setup & Foundation

- [ ] Initialize Rails API application
- [ ] Setup PostgreSQL database configuration
- [ ] Configure Redis for caching and Sidekiq
- [ ] Setup RSpec testing framework
- [ ] Configure Rubocop for code quality
- [ ] Create Docker configuration
- [ ] Setup development environment
- [ ] Configure API versioning

### Phase 2: Database Design

- [ ] Design review schema with ratings
- [ ] Create review images association
- [ ] Design helpful votes system
- [ ] Implement review replies structure
- [ ] Setup database indexes
- [ ] Create database migrations
- [ ] Implement soft deletes
- [ ] Add full-text search indexes

### Phase 3: Core Models

- [ ] Create Review model with validations
- [ ] Implement Rating aggregation
- [ ] Build ReviewImage handling
- [ ] Create HelpfulVote model
- [ ] Implement ReviewReply feature
- [ ] Add ReviewFlag for reporting
- [ ] Create ReviewSummary cache
- [ ] Build model associations

### Phase 4: Review Management

- [ ] Implement review creation
- [ ] Build review validation rules
- [ ] Create verified purchase check
- [ ] Implement review editing
- [ ] Add review deletion
- [ ] Build review moderation
- [ ] Create review approval flow
- [ ] Implement spam detection

### Phase 5: Rating System

- [ ] Create rating calculation engine
- [ ] Implement weighted ratings
- [ ] Build rating distribution
- [ ] Add rating trends
- [ ] Create rating breakdowns
- [ ] Implement rating filters
- [ ] Build rating analytics
- [ ] Add rating predictions

### Phase 6: Content Moderation

- [ ] Implement profanity filter
- [ ] Create manual moderation queue
- [ ] Build auto-moderation rules
- [ ] Add sentiment analysis
- [ ] Implement review flagging
- [ ] Create moderation dashboard
- [ ] Build appeal system
- [ ] Add moderation metrics

### Phase 7: API Implementation

- [ ] Create GET /api/reviews/product/:id
- [ ] Implement POST /api/reviews
- [ ] Build PUT /api/reviews/:id
- [ ] Add DELETE /api/reviews/:id
- [ ] Create helpful vote endpoints
- [ ] Implement review search
- [ ] Add review analytics APIs
- [ ] Build moderation APIs

### Phase 8: Image Handling

- [ ] Setup Active Storage
- [ ] Implement image upload
- [ ] Create image validation
- [ ] Build image processing
- [ ] Add image moderation
- [ ] Implement CDN integration
- [ ] Create thumbnail generation
- [ ] Add image optimization

### Phase 9: Search & Filtering

- [ ] Setup Elasticsearch integration
- [ ] Implement review search
- [ ] Create advanced filters
- [ ] Build faceted search
- [ ] Add search suggestions
- [ ] Implement relevance scoring
- [ ] Create search analytics
- [ ] Add search optimization

### Phase 10: Analytics & Insights

- [ ] Create review analytics
- [ ] Build sentiment tracking
- [ ] Implement trend analysis
- [ ] Add product insights
- [ ] Create reviewer analytics
- [ ] Build quality metrics
- [ ] Implement NPS calculation
- [ ] Add competitive analysis

### Phase 11: Background Processing

- [ ] Setup Sidekiq workers
- [ ] Create moderation jobs
- [ ] Build notification jobs
- [ ] Implement analytics jobs
- [ ] Add image processing jobs
- [ ] Create cleanup jobs
- [ ] Build aggregation jobs
- [ ] Implement retry strategies

### Phase 12: Testing Implementation

- [ ] Setup RSpec configuration
- [ ] Write model specs
- [ ] Create controller specs
- [ ] Implement integration tests
- [ ] Add API tests
- [ ] Create factory definitions
- [ ] Build performance tests
- [ ] Setup continuous testing

### Phase 13: Caching Strategy & Observability

- [ ] Implement review caching
- [ ] Cache rating aggregations
- [ ] Add search result caching
- [ ] Create fragment caching
- [ ] Implement Russian doll caching
- [ ] Add CDN caching headers
- [ ] Build cache warming
- [ ] Create cache monitoring
- [ ] Setup OpenTelemetry SDK with W3C TraceContext propagation
- [ ] Configure OTLP exporter for Jaeger/Zipkin
- [ ] Implement automatic instrumentation for Rails
- [ ] Add manual spans for review operations
- [ ] Configure W3C Trace Context headers (traceparent, tracestate)
- [ ] Setup baggage propagation for cross-service context

### Phase 13.5: Service-to-Service Integration

- [ ] Implement internal Media Service client
- [ ] Create internal Product Service integration
- [ ] Build review summary APIs for Product Service
- [ ] Add media upload integration
- [ ] Implement service authentication middleware
- [ ] Create correlation ID tracking
- [ ] Add internal API rate limiting
- [ ] Build service health monitoring

### Phase 14: Advanced Features

- [ ] Implement review questions
- [ ] Add review comparisons
- [ ] Create review summaries
- [ ] Build AI-powered insights
- [ ] Implement review rewards
- [ ] Add review campaigns
- [ ] Create review widgets
- [ ] Build review syndication

### Phase 15: Production Readiness

- [ ] Implement health checks
- [ ] Add performance monitoring
- [ ] Create error tracking
- [ ] Setup log aggregation
- [ ] Implement rate limiting
- [ ] Add security headers
- [ ] Create deployment scripts
- [ ] Final production audit

## API Endpoints & Services

Review Service mengekspos endpoint HTTP untuk interaksi pengguna dan service gRPC untuk integrasi internal.

### 1. Public HTTP Endpoints (via Kong)

Endpoint ini digunakan oleh klien untuk membaca dan menulis ulasan.

- `GET /api/reviews/product/{product_id}`: Mendapatkan daftar ulasan untuk sebuah produk.
- `POST /api/reviews`: Mengirimkan ulasan baru.
- `PUT /api/reviews/{review_id}`: Memperbarui ulasan yang sudah ada.
- `DELETE /api/reviews/{review_id}`: Menghapus ulasan.
- `POST /api/reviews/{review_id}/helpful`: Memberikan suara "membantu" pada ulasan.

### 2. Internal gRPC Service Definition

Layanan gRPC ini digunakan oleh layanan lain untuk mendapatkan data agregat atau memverifikasi informasi.

**File:** `review/v1/review.proto`

```protobuf
syntax = "proto3";

package review.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/review/v1;reviewv1";

// ReviewService menyediakan data ulasan internal.
service ReviewService {
  // GetProductRatingSummary mengambil ringkasan rating untuk sebuah produk.
  rpc GetProductRatingSummary(GetProductRatingSummaryRequest) returns (GetProductRatingSummaryResponse);

  // VerifyPurchase menvalidasi apakah seorang pengguna telah membeli sebuah produk.
  rpc VerifyPurchase(VerifyPurchaseRequest) returns (VerifyPurchaseResponse);
}

message GetProductRatingSummaryRequest {
  string product_id = 1;
}

message GetProductRatingSummaryResponse {
  string product_id = 1;
  double average_rating = 2;
  int32 total_reviews = 3;
  map<int32, int32> rating_distribution = 4; // Kunci: 1-5, Nilai: jumlah
}

message VerifyPurchaseRequest {
    string user_id = 1;
    string product_id = 2;
}

message VerifyPurchaseResponse {
    bool is_verified = 1;
    string order_id = 2;
}
```

## Data Models

### Ruby Models

```ruby
class Review < ApplicationRecord
  belongs_to :user
  belongs_to :product
  belongs_to :order_item, optional: true
  has_many :review_images, dependent: :destroy
  has_many :helpful_votes, dependent: :destroy
  has_many :review_replies, dependent: :destroy

  validates :rating, presence: true, inclusion: { in: 1..5 }
  validates :title, presence: true, length: { maximum: 100 }
  validates :comment, presence: true, length: { minimum: 20, maximum: 5000 }

  scope :approved, -> { where(status: 'approved') }
  scope :verified_purchase, -> { where.not(order_item_id: nil) }

  enum status: {
    pending: 0,
    approved: 1,
    rejected: 2,
    flagged: 3
  }
end

class RatingSummary < ApplicationRecord
  belongs_to :product

  # Cached aggregated data
  # average_rating, total_reviews, rating_distribution, etc.
end
```

## Review Moderation Flow

```
New Review → Spam Check → Profanity Filter → Sentiment Analysis
    ↓             ↓              ↓                    ↓
Auto-Reject   Manual Review   Auto-Approve    Flag for Review
                  ↓                               ↓
              Moderator → Approve/Reject ← Admin Review
```

## Estimated Timeline

- **Total Duration**: 6-8 weeks for a single developer
- **Phase 1-3**: Week 1 (Foundation & Models)
- **Phase 4-6**: Week 2-3 (Core Features)
- **Phase 7-9**: Week 3-4 (APIs & Search)
- **Phase 10-12**: Week 4-5 (Analytics & Testing)
- **Phase 13-15**: Week 5-6 (Optimization & Production)

## Success Criteria

1. < 100ms response time for review queries
2. 99.9% uptime
3. Automated moderation for 80%+ reviews
4. Support for 10K+ reviews per product
5. Real-time rating updates
6. 90%+ test coverage
7. Complete analytics dashboard
8. Multi-language support

## Dependencies

- **Product Service**: Dipanggil untuk memvalidasi produk yang diulas; menerima pembaruan rating melalui **panggilan gRPC**.
- **User Service**: Untuk mendapatkan informasi detail pengguna yang menulis ulasan.
- **Order Service**: Dipanggil melalui **gRPC** untuk memverifikasi bahwa pengguna telah membeli produk.
- **Media Service**: Dipanggil melalui **gRPC** untuk mengasosiasikan gambar yang diunggah dengan sebuah ulasan.
- **PostgreSQL & Elasticsearch**: Sebagai penyimpanan utama.

## Risk Mitigation

1. **Spam/Fake Reviews**: ML-based detection
2. **Performance**: Aggressive caching
3. **Storage**: Image optimization, CDN
4. **Moderation Backlog**: Auto-moderation
5. **Data Integrity**: Transaction safety
6. **Service Communication**: Configure Istio with retry policies, circuit breakers, and connection pooling for gRPC traffic management

## Integration Points

1.  **Product Service**: Akan memanggil `ReviewService.GetProductRatingSummary` (gRPC) untuk menampilkan rating produk.
2.  **Order Service**: Review Service akan memanggil `OrderService.VerifyPurchase` (gRPC) untuk memastikan hanya pembeli yang dapat memberikan "ulasan terverifikasi".
3.  **Media Service**: Review Service akan memanggil `MediaService.AssociateMedia` (gRPC) setelah pengguna mengunggah gambar untuk ulasannya.
4.  **Notification Service**: Memublikasikan event ke Kafka atau memanggil gRPC untuk memberitahu pengguna saat ulasannya disetujui.
5.  **Recommendation Service**: Mengonsumsi event `review.created` dari Kafka sebagai sinyal untuk model ML.

## Performance Optimization

1. **Database**: Proper indexing, partitioning
2. **Caching**: Multi-level caching strategy
3. **Search**: Elasticsearch optimization
4. **Images**: CDN, lazy loading
5. **Background Jobs**: Efficient job processing

## OpenTelemetry Configuration Example

```ruby
# Gemfile
gem 'opentelemetry-sdk'
gem 'opentelemetry-exporter-otlp'
gem 'opentelemetry-instrumentation-all'
gem 'opentelemetry-propagator-w3c'

# config/initializers/opentelemetry.rb
require 'opentelemetry/sdk'
require 'opentelemetry/exporter/otlp'
require 'opentelemetry/instrumentation/all'

OpenTelemetry::SDK.configure do |c|
  # Configure service resource
  c.resource = OpenTelemetry::SDK::Resources::Resource.create({
    'service.name' => 'review-service',
    'service.version' => '1.0.0',
    'deployment.environment' => Rails.env
  })

  # Configure W3C Trace Context propagator
  c.propagators = [
    OpenTelemetry::Trace::Propagation::TraceContext.text_map_propagator,
    OpenTelemetry::Baggage::Propagation::TextMapPropagator.new
  ]

  # Configure OTLP exporter
  c.add_span_processor(
    OpenTelemetry::SDK::Trace::Export::BatchSpanProcessor.new(
      OpenTelemetry::Exporter::OTLP::Exporter.new(
        endpoint: ENV.fetch('OTEL_EXPORTER_OTLP_ENDPOINT', 'http://localhost:4317'),
        headers: {},
        compression: 'gzip'
      )
    )
  )

  # Use all available instrumentation
  c.use_all
end

# app/controllers/application_controller.rb
class ApplicationController < ActionController::API
  around_action :with_tracing

  private

  def with_tracing
    tracer = OpenTelemetry.tracer_provider.tracer('review-service')

    # Create span with W3C context
    tracer.in_span("#{controller_name}.#{action_name}") do |span|
      # Add custom attributes
      span.set_attribute('http.request_id', request.request_id)
      span.set_attribute('user.id', current_user&.id) if current_user

      yield
    end
  end
end

# app/models/review.rb
class Review < ApplicationRecord
  include OpenTelemetry::Instrumentation::ActiveSupport

  after_create :index_review
  after_update :update_rating_cache

  private

  def index_review
    tracer = OpenTelemetry.tracer_provider.tracer('review-service')

    tracer.in_span('review.index', attributes: {
      'review.id' => id,
      'review.product_id' => product_id,
      'review.rating' => rating
    }) do |span|
      # Elasticsearch indexing with automatic context propagation
      ReviewIndexer.perform_async(id)
      span.add_event('review.indexed')
    end
  end

  def update_rating_cache
    tracer = OpenTelemetry.tracer_provider.tracer('review-service')

    tracer.in_span('rating.cache.update') do |span|
      span.set_attribute('product.id', product_id)

      # Update cache with trace context
      Rails.cache.delete("product_rating_#{product_id}")
      RatingAggregator.new(product_id).calculate
    end
  end
end

# app/services/review_service.rb
class ReviewService
  def create_review(params)
    tracer = OpenTelemetry.tracer_provider.tracer('review-service')

    tracer.in_span('review.create') do |span|
      span.set_attribute('review.user_id', params[:user_id])
      span.set_attribute('review.product_id', params[:product_id])

      ActiveRecord::Base.transaction do
        review = Review.create!(params)

        # Sentiment analysis with trace propagation
        tracer.in_span('review.sentiment_analysis') do
          sentiment = SentimentAnalyzer.analyze(review.comment)
          review.update!(sentiment_score: sentiment)
        end

        # Moderation check
        tracer.in_span('review.moderation') do
          ModerationService.check(review)
        end

        span.set_attribute('review.id', review.id)
        span.set_attribute('review.status', review.status)

        review
      end
    end
  rescue => e
    span&.record_exception(e)
    span&.set_status(OpenTelemetry::Trace::Status.error(e.message))
    raise
  end
end

# config/application.rb
module ReviewService
  class Application < Rails::Application
    # Ensure W3C headers are propagated in all HTTP requests
    config.middleware.use OpenTelemetry::Instrumentation::Rack::Middlewares::TracerMiddleware
  end
end
```

## Next Steps After Review Service

1. Integrate with Product Service
2. Setup moderation workflow
3. Configure analytics dashboard
4. Implement review campaigns
5. Plan mobile review features
