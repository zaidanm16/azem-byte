# Recommendation Service Implementation Plan

## Overview

Recommendation Service adalah microservice yang menyediakan sistem rekomendasi produk menggunakan machine learning dalam aplikasi e-commerce Azem-Byte. Service ini mengimplementasikan berbagai algoritma rekomendasi seperti collaborative filtering, content-based filtering, dan hybrid approaches untuk memberikan pengalaman personalisasi yang optimal.

## Technology Stack

- **Language**: Python 3.11+
- **Framework**: FastAPI
- **ML Framework**: TensorFlow/PyTorch + Scikit-learn
- **Database**: PostgreSQL + Redis + MongoDB
- **Vector Database**: Pinecone/Weaviate
- **Message Queue**: Apache Kafka
- **Model Serving**: TensorFlow Serving/TorchServe
- **Feature Store**: Feast
- **Testing**: Pytest + MLflow
- **Tracing**: OpenTelemetry SDK with W3C TraceContext propagation

## Implementation Tasks

### Phase 1: Project Setup & Foundation

- [ ] Initialize Python project with Poetry
- [ ] Setup FastAPI application structure
- [ ] Configure ML project organization
- [ ] Setup experiment tracking with MLflow
- [ ] Configure environment management
- [ ] Create Docker configuration for ML
- [ ] Setup GPU support for training
- [ ] Configure development environment

### Phase 2: Data Infrastructure

- [ ] Design recommendation data schema
- [ ] Setup feature store architecture
- [ ] Create data pipeline infrastructure
- [ ] Implement data versioning
- [ ] Setup ETL processes
- [ ] Create data quality checks
- [ ] Implement data monitoring
- [ ] Setup batch and streaming ingestion

### Phase 3: Feature Engineering

- [ ] Create user feature extraction
- [ ] Build product feature engineering
- [ ] Implement interaction features
- [ ] Create temporal features
- [ ] Build categorical encodings
- [ ] Implement feature scaling
- [ ] Create feature selection
- [ ] Setup feature monitoring

### Phase 4: ML Models Development

- [ ] Implement collaborative filtering
- [ ] Build content-based filtering
- [ ] Create matrix factorization models
- [ ] Implement deep learning models
- [ ] Build ensemble methods
- [ ] Create real-time models
- [ ] Implement contextual bandits
- [ ] Setup A/B testing framework

### Phase 5: Model Training Pipeline

- [ ] Create training orchestration
- [ ] Implement distributed training
- [ ] Build hyperparameter tuning
- [ ] Create model validation
- [ ] Implement cross-validation
- [ ] Build model versioning
- [ ] Create training monitoring
- [ ] Setup automated retraining

### Phase 6: Model Serving

- [ ] Setup model serving infrastructure
- [ ] Implement model deployment
- [ ] Create prediction caching
- [ ] Build fallback mechanisms
- [ ] Implement model routing
- [ ] Create canary deployments
- [ ] Setup model monitoring
- [ ] Build performance optimization

### Phase 7: Recommendation APIs

- [ ] Create GET /api/recommendations/user
- [ ] Implement GET /api/recommendations/product/:id
- [ ] Build POST /api/recommendations/similar
- [ ] Add GET /api/recommendations/trending
- [ ] Create personalized home feed API
- [ ] Implement cross-sell recommendations
- [ ] Add upsell recommendations
- [ ] Build bundle recommendations

### Phase 8: Real-time Processing

- [ ] Setup Kafka streaming
- [ ] Implement event processing
- [ ] Create real-time features
- [ ] Build online learning
- [ ] Implement session-based recs
- [ ] Create real-time scoring
- [ ] Add streaming analytics
- [ ] Build event aggregation

### Phase 9: Personalization Engine

- [ ] Implement user segmentation
- [ ] Create preference learning
- [ ] Build context awareness
- [ ] Add multi-armed bandits
- [ ] Implement explore/exploit
- [ ] Create diversity optimization
- [ ] Build freshness balancing
- [ ] Add business rules engine

### Phase 10: Analytics & Metrics

- [ ] Implement recommendation metrics
- [ ] Create conversion tracking
- [ ] Build engagement analytics
- [ ] Add revenue attribution
- [ ] Implement A/B test analysis
- [ ] Create performance dashboards
- [ ] Build model metrics
- [ ] Add business KPIs
- [ ] Setup OpenTelemetry SDK with W3C TraceContext propagation
- [ ] Configure OTLP exporter for Jaeger/Zipkin
- [ ] Implement automatic instrumentation for FastAPI
- [ ] Add manual spans for ML operations
- [ ] Configure W3C Trace Context headers (traceparent, tracestate)
- [ ] Setup baggage propagation for cross-service context

### Phase 10.5: Service-to-Service Integration

- [ ] Implement internal Product Service client
- [ ] Create internal User Service integration
- [ ] Build internal Order Service integration
- [ ] Add user behavior tracking APIs
- [ ] Implement real-time recommendation updates
- [ ] Create service authentication middleware
- [ ] Add correlation ID tracking
- [ ] Build internal API monitoring

### Phase 11: Testing Strategy

- [ ] Setup unit tests for features
- [ ] Create model validation tests
- [ ] Implement integration tests
- [ ] Add performance benchmarks
- [ ] Create data quality tests
- [ ] Build A/B test framework
- [ ] Implement load tests
- [ ] Setup continuous testing

### Phase 12: Optimization

- [ ] Implement response caching
- [ ] Optimize model inference
- [ ] Create batch predictions
- [ ] Build index optimization
- [ ] Implement lazy loading
- [ ] Add result pre-computation
- [ ] Create CDN integration
- [ ] Optimize database queries

### Phase 13: Advanced Features

- [ ] Implement multi-objective optimization
- [ ] Create explanation generation
- [ ] Build visual recommendations
- [ ] Add voice-based recommendations
- [ ] Implement cross-domain transfer
- [ ] Create cold-start solutions
- [ ] Build reinforcement learning
- [ ] Add graph neural networks

### Phase 14: Privacy & Ethics

- [ ] Implement privacy preservation
- [ ] Create bias detection
- [ ] Build fairness metrics
- [ ] Add transparency features
- [ ] Implement GDPR compliance
- [ ] Create opt-out mechanisms
- [ ] Build audit trails
- [ ] Add ethical guidelines

### Phase 15: Production Readiness

- [ ] Implement model monitoring
- [ ] Create drift detection
- [ ] Build rollback mechanisms
- [ ] Setup alerting system
- [ ] Implement SLA monitoring
- [ ] Add disaster recovery
- [ ] Create documentation
- [ ] Final production audit

## API Endpoints & Services

Recommendation Service memiliki antarmuka HTTP untuk klien dan antarmuka gRPC untuk menerima data dari layanan lain.

### 1. Public HTTP Endpoints (via Kong)

Endpoint ini digunakan oleh klien (misalnya, Frontend) untuk mendapatkan rekomendasi.

- `GET /api/recommendations/user`: Rekomendasi yang dipersonalisasi untuk pengguna yang sedang login.
- `GET /api/recommendations/product/{product_id}`: Produk serupa atau komplementer.
- `GET /api/recommendations/trending`: Produk yang sedang tren.
- `POST /api/recommendations/feedback`: Mengirimkan umpan balik dari pengguna terhadap rekomendasi.

### 2. Internal gRPC Service Definition

Layanan gRPC ini digunakan untuk menerima data dan event penting dari layanan lain secara real-time.

**File:** `recommendation/v1/ingest.proto`

```protobuf
syntax = "proto3";

package recommendation.v1;

import "google/protobuf/timestamp.proto";
import "google/protobuf/struct.proto";


option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/recommendation/v1;recommendationv1";

// IngestionService menangani masukan data untuk mesin rekomendasi.
service IngestionService {
  // IngestUserEvent dipanggil oleh banyak layanan untuk mencatat interaksi pengguna.
  rpc IngestUserEvent(IngestUserEventRequest) returns (IngestUserEventResponse);
}

enum EventType {
  EVENT_TYPE_UNSPECIFIED = 0;
  EVENT_TYPE_VIEW_PRODUCT = 1;
  EVENT_TYPE_ADD_TO_CART = 2;
  EVENT_TYPE_PURCHASE = 3;
  EVENT_TYPE_SEARCH = 4;
}

message IngestUserEventRequest {
  string user_id = 1;
  EventType event_type = 2;
  string product_id = 3;
  google.protobuf.Timestamp timestamp = 4;
  google.protobuf.Struct context = 5; // Metadata tambahan (misalnya, query pencarian)
}

message IngestUserEventResponse {
  bool success = 1;
}
```

## ML Models Architecture

### Recommendation Algorithms

```python
class RecommendationModels:
    # Collaborative Filtering
    - User-Based CF
    - Item-Based CF
    - Matrix Factorization (SVD, NMF)
    - Deep Matrix Factorization

    # Content-Based
    - TF-IDF Similarity
    - Word2Vec/Doc2Vec
    - BERT Embeddings
    - Visual Similarity (CNN)

    # Hybrid Models
    - Weighted Hybrid
    - Switching Hybrid
    - Mixed Hybrid
    - Feature Combination

    # Deep Learning
    - Neural Collaborative Filtering
    - Wide & Deep Networks
    - Autoencoders
    - Transformer-based Models

    # Advanced
    - Graph Neural Networks
    - Reinforcement Learning
    - Multi-Task Learning
    - Meta-Learning
```

## Feature Store Schema

```python
# User Features
user_demographics
user_behavior_stats
user_preference_vector
user_interaction_history
user_session_features

# Product Features
product_attributes
product_embeddings
product_popularity_metrics
product_quality_scores
product_trend_indicators

# Contextual Features
temporal_features
device_context
location_features
seasonal_indicators
promotional_context
```

## Estimated Timeline

- **Total Duration**: 10-12 weeks for a team of 2-3 developers
- **Phase 1-3**: Week 1-2 (Foundation & Data)
- **Phase 4-6**: Week 3-4 (ML Development)
- **Phase 7-9**: Week 5-6 (APIs & Real-time)
- **Phase 10-12**: Week 7-8 (Analytics & Optimization)
- **Phase 13-15**: Week 9-10 (Advanced & Production)

## Success Criteria

1. < 100ms recommendation latency
2. > 20% improvement in CTR
3. > 15% increase in conversion
4. Model accuracy > 85%
5. Support for 100M+ recommendations/day
6. Real-time personalization
7. 99.9% uptime
8. Complete A/B testing framework

## Dependencies

- **Kafka**: Sebagai sumber utama untuk event streaming dari berbagai layanan (misalnya, `orders.completed`, `reviews.created`).
- **User Service, Product Service, Order Service**: Dipanggil melalui gRPC untuk mendapatkan data awal atau data yang tidak tersedia di event stream.
- **Vector Database (Pinecone/Weaviate)**: Untuk menyimpan dan mencari product/user embeddings.
- **Feature Store (Feast)**: Untuk mengelola dan menyajikan fitur ML secara konsisten.
- **PostgreSQL**: Untuk menyimpan metadata model dan hasil A/B test.

## Risk Mitigation

1. **Cold Start**: Content-based fallbacks
2. **Model Drift**: Continuous monitoring
3. **Scalability**: Distributed computing
4. **Privacy**: Federated learning options
5. **Bias**: Regular fairness audits
6. **Service Communication**: Configure Istio with retry policies, circuit breakers, and connection pooling for gRPC traffic management

## ML Pipeline Architecture

```
Data Sources → Feature Store → Training Pipeline → Model Registry
     ↓              ↓                                    ↓
Event Stream → Feature Serving → Model Serving → Recommendation API
     ↓              ↓                 ↓                  ↓
Analytics ← Monitoring ← A/B Testing ← User Feedback
```

## Performance Optimization

1. **Caching**: Multi-level caching strategy
2. **Pre-computation**: Batch predictions
3. **Indexing**: Approximate nearest neighbors
4. **Model Optimization**: Quantization, pruning
5. **Infrastructure**: GPU acceleration

## Integration Points

1.  **Product, User, Cart, Order, Review Services**: Recommendation Service akan mengonsumsi event dari layanan-layanan ini melalui **Kafka**. Untuk data yang tidak ada di event, layanan ini dapat memanggil endpoint gRPC dari layanan tersebut (misalnya `UserSerivce.GetUserDetails`).
2.  **Umpan Balik (Feedback Loop)**: Klien mengirimkan interaksi pengguna (klik, tayangan) ke endpoint `POST /api/recommendations/feedback` atau langsung ke `IngestionService.IngestUserEvent` (gRPC), yang digunakan untuk meningkatkan kualitas model.

## OpenTelemetry Configuration Example

```python
# otel_config.py
from opentelemetry import trace, baggage
from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor
from opentelemetry.instrumentation.requests import RequestsInstrumentor
from opentelemetry.instrumentation.sqlalchemy import SQLAlchemyInstrumentor
from opentelemetry.instrumentation.redis import RedisInstrumentor
from opentelemetry.instrumentation.pymongo import PymongoInstrumentor
from opentelemetry.instrumentation.kafka import KafkaInstrumentor
from opentelemetry.propagate import set_global_textmap
from opentelemetry.propagators.w3c import W3CTraceContextPropagator, W3CBaggagePropagator
from opentelemetry.propagators.composite import CompositePropagator
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor
import os

def configure_otel(app, service_name="recommendation-service"):
    # Configure W3C propagators
    set_global_textmap(
        CompositePropagator([
            W3CTraceContextPropagator(),
            W3CBaggagePropagator(),
        ])
    )

    # Configure resource with ML-specific attributes
    resource = Resource.create({
        "service.name": service_name,
        "service.version": "1.0.0",
        "deployment.environment": os.getenv("ENVIRONMENT", "development"),
        "ml.framework": "tensorflow",
        "ml.model.version": os.getenv("MODEL_VERSION", "v1")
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
    PymongoInstrumentor().instrument()
    KafkaInstrumentor().instrument()

    return trace.get_tracer(service_name)

# main.py
from fastapi import FastAPI, Request
from otel_config import configure_otel
from opentelemetry import trace
import time

app = FastAPI()
tracer = configure_otel(app)

# recommendation_service.py
class RecommendationService:
    def __init__(self, tracer):
        self.tracer = tracer

    async def get_recommendations(self, user_id: str, context: dict):
        with self.tracer.start_as_current_span("recommendation.generate") as span:
            span.set_attribute("user.id", user_id)
            span.set_attribute("recommendation.type", context.get("type", "user_based"))

            # Feature extraction with tracing
            with self.tracer.start_as_current_span("recommendation.feature_extraction"):
                features = await self.extract_features(user_id, context)
                span.set_attribute("features.count", len(features))

            # Model inference with tracing
            with self.tracer.start_as_current_span("recommendation.model_inference") as inference_span:
                start_time = time.time()
                predictions = await self.run_inference(features)
                inference_time = time.time() - start_time

                inference_span.set_attribute("model.name", self.model_name)
                inference_span.set_attribute("model.version", self.model_version)
                inference_span.set_attribute("inference.latency_ms", inference_time * 1000)
                inference_span.set_attribute("predictions.count", len(predictions))

            # Post-processing with tracing
            with self.tracer.start_as_current_span("recommendation.post_processing"):
                recommendations = await self.post_process(predictions, context)
                span.set_attribute("recommendations.count", len(recommendations))

            # Track recommendation event
            span.add_event("recommendations.generated", {
                "user_id": user_id,
                "count": len(recommendations),
                "model_version": self.model_version
            })

            return recommendations

    async def track_interaction(self, user_id: str, item_id: str, action: str):
        with self.tracer.start_as_current_span("recommendation.track_interaction") as span:
            span.set_attribute("user.id", user_id)
            span.set_attribute("item.id", item_id)
            span.set_attribute("interaction.action", action)

            # Store interaction for learning
            await self.store_interaction(user_id, item_id, action)

            # Update user embeddings if needed
            if action in ["purchase", "add_to_cart"]:
                with self.tracer.start_as_current_span("recommendation.update_embeddings"):
                    await self.update_user_embeddings(user_id)

# ml_pipeline.py
class MLPipeline:
    def __init__(self, tracer):
        self.tracer = tracer

    async def train_model(self, dataset_id: str):
        with self.tracer.start_as_current_span("ml.training.pipeline") as span:
            span.set_attribute("dataset.id", dataset_id)
            span.set_attribute("model.type", "collaborative_filtering")

            # Data loading
            with self.tracer.start_as_current_span("ml.data.loading"):
                data = await self.load_training_data(dataset_id)
                span.set_attribute("data.samples", len(data))

            # Feature engineering
            with self.tracer.start_as_current_span("ml.feature.engineering"):
                features = await self.engineer_features(data)

            # Model training
            with self.tracer.start_as_current_span("ml.model.training") as train_span:
                model = await self.train(features)
                train_span.set_attribute("model.parameters", model.count_params())
                train_span.set_attribute("training.epochs", self.epochs)

            # Model evaluation
            with self.tracer.start_as_current_span("ml.model.evaluation"):
                metrics = await self.evaluate(model, features)
                span.set_attribute("model.accuracy", metrics["accuracy"])
                span.set_attribute("model.auc", metrics["auc"])

            return model
```

## Next Steps After Recommendation Service

1. Setup A/B testing infrastructure
2. Implement continuous learning
3. Configure performance monitoring
4. Build recommendation analytics
5. Plan advanced ML features
