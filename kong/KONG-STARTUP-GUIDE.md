# Kong API Gateway Startup Guide

## Overview

This guide explains how to start and configure Kong API Gateway for the Azem-Byte microservices project. Kong serves as the single entry point for all microservices with JWT authentication, rate limiting, and request routing.

## Quick Start

### 1. Environment Setup

Copy the environment file and configure your secrets:

```bash
cp .env.example .env
```

Edit `.env` file and update the following values for production:

```bash
# JWT Configuration (CHANGE THIS!)
JWT_SECRET=your-super-secure-jwt-secret-at-least-32-characters-long

# Database Passwords (CHANGE THESE!)
DB_PASSWORD=your-secure-database-password
KONG_DB_PASSWORD=your-kong-database-password
MONGO_PASSWORD=your-mongo-password

# MinIO Credentials (CHANGE THESE!)
MINIO_USER=your-minio-user
MINIO_PASSWORD=your-minio-password

# Payment Gateway Keys (ADD YOUR REAL KEYS!)
PAYMENT_GATEWAY_API_KEY=your-real-payment-gateway-key
EMAIL_SERVICE_API_KEY=your-real-email-service-key
SMS_SERVICE_API_KEY=your-real-sms-service-key
```

### 2. Start Kong with Infrastructure

Start only the infrastructure services and Kong:

```bash
# Start infrastructure + Kong only
docker compose up -d postgres-product postgres-user postgres-order postgres-payment postgres-inventory postgres-review redis-cart redis-session mongodb-notification elasticsearch kafka zookeeper minio kong

# Or start with specific profiles
docker compose --profile core up -d
```

### 3. Verify Kong Configuration

Run the Kong configuration test:

```bash
chmod +x test-kong-config.sh
./test-kong-config.sh
```

Expected output:

```
Testing Kong Configuration...
=================================
Test 1: Checking Kong Admin API availability...
Kong Admin API is accessible

Test 2: Checking Kong status...
Kong is running with declarative config

Test 3: Checking services registration...
   Services registered: 11
   Routes registered: 11
   Consumers registered: 11

Kong configuration test completed!
```

### 4. Access Kong Interfaces

- **Kong Proxy**: http://localhost:8000
- **Kong Admin API**: http://localhost:8001
- **Kong Admin GUI**: http://localhost:8002

## Service Registration Details

Kong is configured with the following services:

### Public Services (No Authentication Required)

| Service                  | Routes                     | Rate Limit         |
| ------------------------ | -------------------------- | ------------------ |
| Product Service (Public) | `GET /api/products`        | 200/min, 2000/hour |
| Review Service (Public)  | `GET /api/reviews`         | 100/min, 1000/hour |
| Recommendation Service   | `GET /api/recommendations` | 150/min, 1500/hour |
| Media Service (Public)   | `GET /api/media`           | No limit           |

### Protected Services (JWT Required)

| Service              | Routes                                   | Description        |
| -------------------- | ---------------------------------------- | ------------------ |
| Auth Service         | `POST /api/auth/*`                       | Login/Register     |
| Product Service      | `POST/PUT/DELETE /api/products`          | Admin operations   |
| Cart Service         | `GET/POST/PUT/DELETE /api/cart`          | Shopping cart      |
| Order Service        | `GET/POST/PUT/DELETE /api/orders`        | Order management   |
| Payment Service      | `GET/POST/PUT/DELETE /api/payments`      | Payment processing |
| Review Service       | `POST/PUT/DELETE /api/reviews`           | Write reviews      |
| User Profile Service | `GET/PUT/DELETE /api/users`              | Profile management |
| Notification Service | `GET/POST/PUT/DELETE /api/notifications` | Notifications      |
| Media Service        | `POST/PUT/DELETE /api/media`             | Upload media       |

## Authentication Flow

### 1. User Registration/Login

```bash
# Register new user
curl -X POST http://localhost:8000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "securepassword",
    "name": "John Doe"
  }'

# Login and get JWT token
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "securepassword"
  }'
```

Response:

```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "user-123",
    "email": "user@example.com",
    "roles": ["customer"]
  }
}
```

### 2. Using JWT Token

```bash
# Set JWT token
export JWT_TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."

# Access protected endpoints
curl -X GET http://localhost:8000/api/cart \
  -H "Authorization: Bearer $JWT_TOKEN"

# Add item to cart
curl -X POST http://localhost:8000/api/cart/add \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "product_id": "prod-123",
    "quantity": 2
  }'
```

## Kong Admin Operations

### View Registered Services

```bash
# List all services
curl http://localhost:8001/services | jq '.'

# Get specific service details
curl http://localhost:8001/services/product-service-public | jq '.'
```

### View Routes

```bash
# List all routes
curl http://localhost:8001/routes | jq '.'

# Get routes for specific service
curl http://localhost:8001/services/product-service-public/routes | jq '.'
```

### View Consumers

```bash
# List all consumers
curl http://localhost:8001/consumers | jq '.'

# Get JWT consumer details
curl http://localhost:8001/consumers/azem-byte-jwt-issuer | jq '.'
```

## Monitoring Kong

### Prometheus Metrics

Kong exposes Prometheus metrics at: http://localhost:8001/metrics

### Access Logs

Kong access logs are available in the container logs:

```bash
docker compose logs kong
```

### Kong Admin GUI

Access the Kong Admin GUI at: http://localhost:8002

## Troubleshooting

### Common Issues

1. **Kong Admin API not accessible**

   ```bash
   # Check if Kong container is running
   docker compose ps kong

   # Check Kong logs
   docker compose logs kong

   # Check Kong health
   curl http://localhost:8001/status
   ```

2. **Services not registered**

   ```bash
   # Check Kong logs for configuration loading
   docker compose logs kong

   # Verify declarative config file exists
   ls -la kong/kong.yml
   ```

3. **JWT authentication failing**

   ```bash
   # Verify JWT secret in environment
   echo $JWT_SECRET

   # Check Kong configuration is loaded
   curl http://localhost:8001/services | jq '.'
   ```

4. **Service unavailable errors**

   ```bash
   # Check if target services are running
   docker compose ps product-service user-service

   # Check service health endpoints
   curl http://localhost:8003/health  # Product service
   curl http://localhost:8001/health  # User service
   ```

### Debug Mode

Enable Kong debug logging:

```bash
# Update compose.yml temporarily
environment:
  KONG_LOG_LEVEL: debug

# Restart Kong
docker compose restart kong
```

## Production Deployment

For production deployment:

1. **Update all secrets** in `.env` file
2. **Use proper SSL certificates** in `kong/kong.yml`
3. **Enable database mode** for better performance and features (uncomment kong-database and kong-migration services in compose.yml)
4. **Set up load balancing** with multiple Kong instances
5. **Configure monitoring** and alerting
6. **Use external PostgreSQL database** for Kong's runtime configuration

## Next Steps

1. Kong configuration created and tested
2. Start microservices: `docker compose --profile core up -d`
3. Test authentication flow
4. Test protected endpoints
5. Set up monitoring and alerting
6. Plan production deployment

## Support

For issues and questions:

- Check Kong documentation: https://docs.konghq.com/
- Review Kong configuration: `./kong/kong.yml`
- Run tests: `./kong/test-kong-config.sh`
- Check logs: `docker compose logs kong`
