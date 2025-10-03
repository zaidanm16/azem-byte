# Cart Service Implementation Plan

## Overview

Cart Service adalah microservice yang mengelola shopping cart functionality dalam aplikasi e-commerce Azem-Byte. Service ini menyediakan operasi cart yang cepat dan reliable menggunakan Redis untuk session storage. Dibangun dengan Go dan Fiber framework untuk performa maksimal.

## Technology Stack

- **Language**: Go 1.21+
- **Framework**: Fiber v2 (Fast HTTP framework)
- **Primary Storage**: Redis (for cart sessions)
- **Database**: PostgreSQL (for persistent cart data)
- **Message Queue**: Apache Kafka
- **Serialization**: JSON / Protocol Buffers
- **Testing**: Go testing + Testify + Gomock
- **Monitoring**: Prometheus + OpenTelemetry
- **Tracing**: OpenTelemetry SDK with W3C TraceContext propagation

## Implementation Tasks

### Phase 1: Project Setup & Foundation

- [ ] Initialize Go module with proper structure
- [ ] Setup Fiber framework with middleware
- [ ] Configure project layout (handlers, services, repositories)
- [ ] Setup configuration management
- [ ] Implement structured logging with zerolog
- [ ] Create Dockerfile with minimal image
- [ ] Setup development environment
- [ ] Configure error handling

### Phase 2: Data Model Design

- [ ] Design cart data structure
- [ ] Create cart item model
- [ ] Design session-based storage schema
- [ ] Implement cart serialization/deserialization
- [ ] Create cart validation rules
- [ ] Design cart expiration strategy
- [ ] Setup data migration approach
- [ ] Create test data generators

### Phase 3: Redis Integration

- [ ] Setup Redis connection pool
- [ ] Implement cart session management
- [ ] Create cart CRUD operations in Redis
- [ ] Implement cart expiration logic
- [ ] Add Redis transaction support
- [ ] Create cart locking mechanism
- [ ] Implement Redis pub/sub for updates
- [ ] Setup Redis cluster support

### Phase 4: Core Cart Operations

- [ ] Implement add to cart functionality
- [ ] Create update cart item quantity
- [ ] Build remove from cart feature
- [ ] Implement clear cart operation
- [ ] Add cart merge functionality
- [ ] Create cart calculation service
- [ ] Implement cart validation
- [ ] Add inventory checking

### Phase 5: Session Management

- [ ] Implement guest cart sessions
- [ ] Create authenticated cart handling
- [ ] Build cart migration (guest to user)
- [ ] Implement multi-device cart sync
- [ ] Add session timeout handling
- [ ] Create cart recovery mechanism
- [ ] Implement cart persistence options
- [ ] Add session security

### Phase 6: API Implementation

- [ ] Create GET /api/cart endpoint
- [ ] Implement POST /api/cart/add
- [ ] Build PUT /api/cart/update/:itemId
- [ ] Create DELETE /api/cart/remove/:itemId
- [ ] Implement DELETE /api/cart/clear
- [ ] Add POST /api/cart/merge
- [ ] Create cart summary endpoint
- [ ] Implement bulk operations

### Phase 7: Integration Services

- [ ] Integrate with Product Service for details
- [ ] Connect to Inventory Service for stock
- [ ] Implement User Service integration
- [ ] Add pricing service integration
- [ ] Create promotion engine integration
- [ ] Implement tax calculation
- [ ] Add shipping estimation
- [ ] Setup event publishing

### Phase 7.5: Service-to-Service Integration

- [ ] Implement internal Product Service client
- [ ] Create internal Inventory Service integration
- [ ] Build internal User Service client
- [ ] Add cart validation with Product Service
- [ ] Implement real-time stock checking
- [ ] Create cart merge functionality for User Service
- [ ] Add service authentication middleware
- [ ] Build correlation ID tracking

### Phase 8: Business Logic

- [ ] Implement quantity limits
- [ ] Add product availability checking
- [ ] Create cart rules engine
- [ ] Implement promotional logic
- [ ] Add bundle handling
- [ ] Create cart recommendations
- [ ] Implement saved for later
- [ ] Add wishlist integration

### Phase 9: Performance Optimization

- [ ] Implement cart caching strategies
- [ ] Optimize Redis operations
- [ ] Add batch processing
- [ ] Implement lazy loading
- [ ] Create cart compression
- [ ] Optimize API response times
- [ ] Configure Istio DestinationRules for gRPC traffic management
- [ ] Implement request coalescing

### Phase 10: Event-Driven Architecture

- [ ] Setup Apache Kafka integration
- [ ] Implement cart events publishing
- [ ] Create event schemas with Avro/Protobuf
- [ ] Add event versioning
- [ ] Implement event replay from Kafka topics
- [ ] Create dead letter topic handling
- [ ] Add event monitoring with Kafka metrics
- [ ] Setup event-driven workflows

### Phase 11: Testing Strategy

- [ ] Setup unit test framework
- [ ] Create integration tests
- [ ] Implement Redis mock testing
- [ ] Add API endpoint tests
- [ ] Create load testing scenarios
- [ ] Implement chaos testing
- [ ] Add performance benchmarks
- [ ] Setup continuous testing

### Phase 12: Monitoring & Observability

- [ ] Implement Prometheus metrics
- [ ] Add custom business metrics
- [ ] Setup OpenTelemetry SDK with W3C TraceContext propagation
- [ ] Configure OTLP exporter for Jaeger/Zipkin
- [ ] Implement automatic instrumentation for Fiber
- [ ] Add manual spans for business operations
- [ ] Configure W3C Trace Context headers (traceparent, tracestate)
- [ ] Setup baggage propagation for cross-service context
- [ ] Create performance monitoring
- [ ] Implement error tracking
- [ ] Add cart analytics
- [ ] Create alerting rules
- [ ] Build operational dashboards

### Phase 13: Security Implementation

- [ ] Implement cart session security
- [ ] Add rate limiting per user
- [ ] Create cart tampering prevention
- [ ] Implement input validation
- [ ] Add cart encryption at rest
- [ ] Create audit logging
- [ ] Implement CSRF protection
- [ ] Add security headers

### Phase 14: Advanced Features

- [ ] Implement cart abandonment tracking
- [ ] Create cart recovery emails
- [ ] Add multi-currency support
- [ ] Implement cart sharing
- [ ] Create cart templates
- [ ] Add subscription handling
- [ ] Implement pre-orders
- [ ] Create cart analytics API

### Phase 15: Production Readiness

- [ ] Implement graceful shutdown
- [ ] Configure Istio circuit breaker policies via DestinationRules
- [ ] Create health check endpoints
- [ ] Setup backup strategies
- [ ] Implement feature flags
- [ ] Add performance profiling
- [ ] Create runbook documentation
- [ ] Final production audit

## API Endpoints & Services

Cart Service akan mengekspos dua jenis antarmuka: HTTP API publik dan gRPC Service internal.

### 1. Public HTTP Endpoints (via Kong)

Endpoint ini diakses oleh klien eksternal (misalnya, Frontend Service) melalui Kong Gateway dan diamankan dengan JWT.

- `GET /api/cart`: Mengambil isi keranjang belanja pengguna saat ini.
- `POST /api/cart/add`: Menambahkan item baru ke keranjang.
- `PUT /api/cart/update/:itemId`: Memperbarui kuantitas item di keranjang.
- `DELETE /api/cart/remove/:itemId`: Menghapus item dari keranjang.
- `DELETE /api/cart/clear`: Mengosongkan seluruh keranjang.

### 2. Internal gRPC Service Definition

Layanan ini digunakan untuk komunikasi langsung antar microservice (misalnya, dari Order Service atau User Service) dan diamankan dengan mTLS.

**File:** `cart/v1/cart.proto`

```protobuf
syntax = "proto3";

package cart.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/cart/v1;cartv1";

// CartService menyediakan fungsionalitas keranjang internal.
service CartService {
  // GetCartContents mengambil item dari keranjang untuk proses checkout.
  rpc GetCartContents(GetCartContentsRequest) returns (GetCartContentsResponse);

  // MergeCarts menggabungkan keranjang tamu dengan keranjang pengguna setelah login.
  rpc MergeCarts(MergeCartsRequest) returns (MergeCartsResponse);
}

message CartItem {
  string product_id = 1;
  string variant_id = 2;
  int32 quantity = 3;
  int64 price_per_unit = 4;
}

message GetCartContentsRequest {
  string user_id = 1;
}

message GetCartContentsResponse {
  string cart_id = 1;
  string user_id = 2;
  repeated CartItem items = 3;
}

message MergeCartsRequest {
  string user_id = 1;
  string guest_session_id = 2;
}

message MergeCartsResponse {
  bool success = 1;
  int32 merged_items_count = 2;
}
```

## Data Models

### Cart Structure

```go
type Cart struct {
    ID          string    `json:"id"`
    UserID      string    `json:"user_id,omitempty"`
    SessionID   string    `json:"session_id"`
    Items       []CartItem `json:"items"`
    CreatedAt   time.Time `json:"created_at"`
    UpdatedAt   time.Time `json:"updated_at"`
    ExpiresAt   time.Time `json:"expires_at"`
}

type CartItem struct {
    ProductID   string  `json:"product_id"`
    VariantID   string  `json:"variant_id,omitempty"`
    Quantity    int     `json:"quantity"`
    Price       float64 `json:"price"`
    AddedAt     time.Time `json:"added_at"`
}
```

## Estimated Timeline

- **Total Duration**: 5-7 weeks for a single developer
- **Phase 1-3**: Week 1 (Foundation & Redis)
- **Phase 4-6**: Week 2 (Core Features)
- **Phase 7-9**: Week 3 (Integration & Optimization)
- **Phase 10-12**: Week 4 (Events & Monitoring)
- **Phase 13-15**: Week 5 (Security & Production)

## Success Criteria

1. < 50ms response time for cart operations
2. Support for 100K+ concurrent carts
3. 99.9% uptime
4. Zero data loss
5. Real-time inventory sync
6. 95%+ test coverage
7. Complete API documentation
8. Seamless guest to user migration

## Dependencies

- **Product Service**: Untuk validasi produk (harga, keberadaan) melalui **panggilan gRPC**.
- **Inventory Service**: Untuk memeriksa ketersediaan stok secara real-time melalui **panggilan gRPC**.
- **User Service**: Untuk informasi pengguna terkait keranjang.
- **Redis Cluster**: Penyimpanan utama untuk sesi keranjang belanja.
- **PostgreSQL**: Untuk persistensi data keranjang (opsional, jika diperlukan).
- **Apache Kafka**: Untuk memublikasikan event terkait keranjang (misalnya, `cart_updated`, `item_added`).

## Risk Mitigation

1.  **Redis Failure**: Terapkan strategi fallback ke database PostgreSQL untuk data keranjang yang lebih persisten.
2.  **Performance Bottleneck**: Gunakan caching di sisi klien (gRPC client) untuk data produk yang sering diakses.
3.  **Data Consistency**: Terapkan distributed locking saat memodifikasi keranjang untuk mencegah race conditions.
4.  **Service Unavailability**: Gunakan Istio untuk kebijakan `retry` dan `circuit breaker` pada panggilan gRPC ke layanan lain.

## Performance Targets

- Add to cart: < 30ms
- Get cart: < 20ms
- Update quantity: < 30ms
- Cart calculation: < 50ms
- Concurrent users: 100K+
- Cart size limit: 100 items

## Integration Points

1.  **Product Service**: Memanggil `ProductService.ValidateItems` (gRPC) untuk memvalidasi item sebelum ditambahkan ke keranjang.
2.  **Inventory Service**: Memanggil `InventoryService.CheckAvailability` (gRPC) untuk memeriksa stok secara real-time.
3.  **User Service**: Menerima panggilan `CartService.MergeCarts` (gRPC) saat pengguna login.
4.  **Order Service**: Memanggil `CartService.GetCartContents` (gRPC) saat pengguna memulai proses checkout.

## OpenTelemetry Configuration Example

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
    "go.opentelemetry.io/contrib/instrumentation/github.com/gofiber/fiber/v2/otelfiber"
    "google.golang.org/grpc"
)

func InitTracer(serviceName string) (*trace.TracerProvider, error) {
    // Create OTLP exporter
    exporter, err := otlptrace.New(
        context.Background(),
        otlptracegrpc.NewClient(
            otlptracegrpc.WithEndpoint("localhost:4317"),
            otlptracegrpc.WithInsecure(),
            otlptracegrpc.WithDialOption(grpc.WithBlock()),
        ),
    )
    if err != nil {
        return nil, err
    }

    // Create resource
    res, err := resource.New(
        context.Background(),
        resource.WithAttributes(
            semconv.ServiceName(serviceName),
            semconv.ServiceVersion("1.0.0"),
            semconv.DeploymentEnvironment("production"),
        ),
    )
    if err != nil {
        return nil, err
    }

    // Create tracer provider
    tp := trace.NewTracerProvider(
        trace.WithBatcher(exporter),
        trace.WithResource(res),
    )

    // Set global tracer provider
    otel.SetTracerProvider(tp)

    // Set W3C Trace Context propagator
    otel.SetTextMapPropagator(
        propagation.NewCompositeTextMapPropagator(
            propagation.TraceContext{},  // W3C Trace Context
            propagation.Baggage{},        // W3C Baggage
        ),
    )

    return tp, nil
}

// main.go
package main

import (
    "github.com/gofiber/fiber/v2"
    "go.opentelemetry.io/contrib/instrumentation/github.com/gofiber/fiber/v2/otelfiber"
    "your-module/otel"
)

func main() {
    // Initialize tracer
    tp, err := otel.InitTracer("cart-service")
    if err != nil {
        log.Fatal(err)
    }
    defer tp.Shutdown(context.Background())

    // Create Fiber app
    app := fiber.New()

    // Add OpenTelemetry middleware
    app.Use(otelfiber.Middleware("cart-service"))

    // Custom middleware to ensure W3C headers are propagated
    app.Use(func(c *fiber.Ctx) error {
        // W3C headers (traceparent, tracestate) are automatically handled
        ctx := c.UserContext()
        tracer := otel.Tracer("cart-service")
        ctx, span := tracer.Start(ctx, "cart.request")
        defer span.End()

        c.SetUserContext(ctx)
        return c.Next()
    })

    // Routes
    app.Get("/api/cart", getCart)
    app.Post("/api/cart/add", addToCart)

    app.Listen(":8002")
}
```

## Kong Authentication Middleware Implementation

### Go Fiber Authentication Middleware

```go
// middleware/kong_auth.go
package middleware

import (
    "strings"
    "github.com/gofiber/fiber/v2"
    "github.com/sirupsen/logrus"
)

type UserContext struct {
    ID       string   `json:"id"`
    Email    string   `json:"email"`
    Roles    []string `json:"roles"`
}

func KongAuthMiddleware() fiber.Handler {
    return func(c *fiber.Ctx) error {
        // Extract user context from Kong headers
        userID := c.Get("X-User-ID")
        userEmail := c.Get("X-User-Email")
        userRoles := c.Get("X-User-Roles")
        requestID := c.Get("X-Request-ID")

        if userID == "" {
            return c.Status(401).JSON(fiber.Map{
                "error": "Unauthorized - Missing user context from Kong",
            })
        }

        // Parse roles
        var roles []string
        if userRoles != "" {
            roles = strings.Split(userRoles, ",")
        }

        // Set user context
        user := UserContext{
            ID:    userID,
            Email: userEmail,
            Roles: roles,
        }

        c.Locals("user", user)
        c.Locals("userID", userID)
        c.Locals("requestID", requestID)

        // Setup logging context
        logger := logrus.WithFields(logrus.Fields{
            "userId":    userID,
            "requestId": requestID,
            "service":   "cart-service",
        })
        c.Locals("logger", logger)

        return c.Next()
    }
}

// Helper function to get user from context
func GetUser(c *fiber.Ctx) UserContext {
    user, ok := c.Locals("user").(UserContext)
    if !ok {
        return UserContext{}
    }
    return user
}

// Helper function to get logger from context
func GetLogger(c *fiber.Ctx) *logrus.Entry {
    logger, ok := c.Locals("logger").(*logrus.Entry)
    if !ok {
        return logrus.NewEntry(logrus.StandardLogger())
    }
    return logger
}
```

### Protected Route Implementation

```go
// handlers/cart.go
package handlers

import (
    "github.com/gofiber/fiber/v2"
    "your-module/middleware"
    "your-module/models"
    "your-module/services"
)

type CartHandler struct {
    cartService *services.CartService
}

func NewCartHandler(cartService *services.CartService) *CartHandler {
    return &CartHandler{
        cartService: cartService,
    }
}

// Get user's cart
func (h *CartHandler) GetCart(c *fiber.Ctx) error {
    user := middleware.GetUser(c)
    logger := middleware.GetLogger(c)

    logger.Info("Fetching user cart")

    cart, err := h.cartService.GetCartByUserID(user.ID)
    if err != nil {
        logger.WithError(err).Error("Failed to fetch cart")
        return c.Status(500).JSON(fiber.Map{
            "error": "Failed to fetch cart",
        })
    }

    return c.JSON(fiber.Map{
        "cart": cart,
        "user_id": user.ID,
    })
}

// Add item to cart
func (h *CartHandler) AddToCart(c *fiber.Ctx) error {
    user := middleware.GetUser(c)
    logger := middleware.GetLogger(c)

    var req struct {
        ProductID string `json:"product_id" validate:"required"`
        VariantID string `json:"variant_id"`
        Quantity  int    `json:"quantity" validate:"required,min=1"`
    }

    if err := c.BodyParser(&req); err != nil {
        return c.Status(400).JSON(fiber.Map{
            "error": "Invalid request body",
        })
    }

    logger.WithFields(logrus.Fields{
        "productId": req.ProductID,
        "quantity":  req.Quantity,
    }).Info("Adding item to cart")

    cartItem := &models.CartItem{
        ProductID: req.ProductID,
        VariantID: req.VariantID,
        Quantity:  req.Quantity,
        UserID:    user.ID,
    }

    err := h.cartService.AddToCart(user.ID, cartItem)
    if err != nil {
        logger.WithError(err).Error("Failed to add item to cart")
        return c.Status(500).JSON(fiber.Map{
            "error": "Failed to add item to cart",
        })
    }

    return c.JSON(fiber.Map{
        "message": "Item added to cart successfully",
        "item":    cartItem,
    })
}

// Update cart item quantity
func (h *CartHandler) UpdateCartItem(c *fiber.Ctx) error {
    user := middleware.GetUser(c)
    logger := middleware.GetLogger(c)

    itemID := c.Params("itemId")

    var req struct {
        Quantity int `json:"quantity" validate:"required,min=0"`
    }

    if err := c.BodyParser(&req); err != nil {
        return c.Status(400).JSON(fiber.Map{
            "error": "Invalid request body",
        })
    }

    logger.WithFields(logrus.Fields{
        "itemId":   itemID,
        "quantity": req.Quantity,
    }).Info("Updating cart item")

    err := h.cartService.UpdateCartItem(user.ID, itemID, req.Quantity)
    if err != nil {
        logger.WithError(err).Error("Failed to update cart item")
        return c.Status(500).JSON(fiber.Map{
            "error": "Failed to update cart item",
        })
    }

    return c.JSON(fiber.Map{
        "message": "Cart item updated successfully",
    })
}

// Remove item from cart
func (h *CartHandler) RemoveFromCart(c *fiber.Ctx) error {
    user := middleware.GetUser(c)
    logger := middleware.GetLogger(c)

    itemID := c.Params("itemId")

    logger.WithField("itemId", itemID).Info("Removing item from cart")

    err := h.cartService.RemoveFromCart(user.ID, itemID)
    if err != nil {
        logger.WithError(err).Error("Failed to remove item from cart")
        return c.Status(500).JSON(fiber.Map{
            "error": "Failed to remove item from cart",
        })
    }

    return c.JSON(fiber.Map{
        "message": "Item removed from cart successfully",
    })
}

// Clear entire cart
func (h *CartHandler) ClearCart(c *fiber.Ctx) error {
    user := middleware.GetUser(c)
    logger := middleware.GetLogger(c)

    logger.Info("Clearing user cart")

    err := h.cartService.ClearCart(user.ID)
    if err != nil {
        logger.WithError(err).Error("Failed to clear cart")
        return c.Status(500).JSON(fiber.Map{
            "error": "Failed to clear cart",
        })
    }

    return c.JSON(fiber.Map{
        "message": "Cart cleared successfully",
    })
}
```

### Route Setup with Authentication

```go
// main.go
package main

import (
    "github.com/gofiber/fiber/v2"
    "github.com/gofiber/fiber/v2/middleware/cors"
    "github.com/gofiber/fiber/v2/middleware/logger"
    "your-module/handlers"
    "your-module/middleware"
    "your-module/services"
)

func main() {
    app := fiber.New(fiber.Config{
        ErrorHandler: func(ctx *fiber.Ctx, err error) error {
            code := fiber.StatusInternalServerError
            if e, ok := err.(*fiber.Error); ok {
                code = e.Code
            }
            return ctx.Status(code).JSON(fiber.Map{
                "error": err.Error(),
            })
        },
    })

    // Global middleware
    app.Use(logger.New())
    app.Use(cors.New())

    // Initialize services
    cartService := services.NewCartService()
    cartHandler := handlers.NewCartHandler(cartService)

    // Public routes (health check, etc.)
    app.Get("/health", func(c *fiber.Ctx) error {
        return c.JSON(fiber.Map{"status": "healthy"})
    })

    // Protected cart routes - require Kong authentication
    cartRoutes := app.Group("/api/cart", middleware.KongAuthMiddleware())
    cartRoutes.Get("/", cartHandler.GetCart)
    cartRoutes.Post("/add", cartHandler.AddToCart)
    cartRoutes.Put("/update/:itemId", cartHandler.UpdateCartItem)
    cartRoutes.Delete("/remove/:itemId", cartHandler.RemoveFromCart)
    cartRoutes.Delete("/clear", cartHandler.ClearCart)

    app.Listen(":8002")
}
```

## Next Steps After Cart Service

1. Implement Order Service for checkout
2. Setup Payment Service integration
3. Configure inventory reservation
4. Implement cart analytics
5. Plan mobile app cart sync
