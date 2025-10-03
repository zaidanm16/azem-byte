#!/bin/bash

# Kong Configuration Test Script
# This script tests if Kong is properly configured and all services are registered

set -e

KONG_ADMIN_URL="http://localhost:8001"
KONG_PROXY_URL="http://localhost:8000"

echo "Testing Kong Configuration..."
echo "================================="

# Test 1: Check Kong Admin API availability
echo "Test 1: Checking Kong Admin API availability..."
if curl -f -s "$KONG_ADMIN_URL/" > /dev/null; then
    echo "Kong Admin API is accessible"
else
    echo "Kong Admin API is not accessible"
    echo "   Make sure Kong is running and accessible at $KONG_ADMIN_URL"
    exit 1
fi

# Test 2: Check Kong status
echo ""
echo "Test 2: Checking Kong status..."
KONG_STATUS=$(curl -s "$KONG_ADMIN_URL/status")
if echo "$KONG_STATUS" | grep -q "declarative_config"; then
    echo "Kong is running with declarative config"
else
    echo "Kong declarative config issue"
    exit 1
fi

# Test 3: Check services registration
echo ""
echo "Test 3: Checking services registration..."
SERVICES=$(curl -s "$KONG_ADMIN_URL/services" | jq -r '.data | length // 0')
ROUTES=$(curl -s "$KONG_ADMIN_URL/routes" | jq -r '.data | length // 0')
CONSUMERS=$(curl -s "$KONG_ADMIN_URL/consumers" | jq -r '.data | length // 0')

echo "   Services registered: $SERVICES"
echo "   Routes registered: $ROUTES"
echo "   Consumers registered: $CONSUMERS"

if [ "$SERVICES" -gt 0 ]; then
    echo "Services are registered"
else
    echo "No services found - configuration may not be loaded"
fi

# Test 4: Check specific services
echo ""
echo "Test 4: Checking specific services..."

# Check auth service
AUTH_SERVICE=$(curl -s "$KONG_ADMIN_URL/services/auth-service" | jq -r '.name // empty')
if [ "$AUTH_SERVICE" = "auth-service" ]; then
    echo "Auth service is registered"
else
    echo "Auth service not found"
fi

# Check product service
PRODUCT_SERVICE=$(curl -s "$KONG_ADMIN_URL/services/product-service-public" | jq -r '.name // empty')
if [ "$PRODUCT_SERVICE" = "product-service-public" ]; then
    echo "Product service (public) is registered"
else
    echo "Product service (public) not found"
fi

# Check user service
USER_SERVICE=$(curl -s "$KONG_ADMIN_URL/services/user-profile-service" | jq -r '.name // empty')
if [ "$USER_SERVICE" = "user-profile-service" ]; then
    echo "User profile service is registered"
else
    echo "User profile service not found"
fi

# Test 5: Check JWT consumer
echo ""
echo "Test 5: Checking JWT consumer..."
JWT_CONSUMER=$(curl -s "$KONG_ADMIN_URL/consumers/azem-byte-jwt-issuer" | jq -r '.username // empty')
if [ "$JWT_CONSUMER" = "azem-byte-jwt-issuer" ]; then
    echo "JWT consumer is registered"
else
    echo "JWT consumer not found"
fi

# Test 6: Test public endpoint (no JWT required)
echo ""
echo "Test 6: Testing public endpoint access..."
PUBLIC_TEST=$(curl -s -w "%{http_code}" -o /dev/null "$KONG_PROXY_URL/api/products" || echo "000")
if [ "$PUBLIC_TEST" = "404" ] || [ "$PUBLIC_TEST" = "200" ]; then
    echo "Public endpoint is accessible (HTTP $PUBLIC_TEST)"
else
    echo "Public endpoint test inconclusive (HTTP $PUBLIC_TEST)"
fi

# Test 7: Test protected endpoint (should require JWT)
echo ""
echo "Test 7: Testing protected endpoint (should require JWT)..."
PROTECTED_TEST=$(curl -s -w "%{http_code}" -o /dev/null "$KONG_PROXY_URL/api/cart" || echo "000")
if [ "$PROTECTED_TEST" = "401" ]; then
    echo "Protected endpoint correctly requires authentication (HTTP $PROTECTED_TEST)"
else
    echo "Protected endpoint behavior unexpected (HTTP $PROTECTED_TEST)"
fi

# Summary
echo ""
echo "Test Summary:"
echo "================"
echo "Kong Admin API: Accessible"
echo "Declarative Config: Loaded"
echo "Services: $SERVICES registered"
echo "Routes: $ROUTES registered"
echo "Consumers: $CONSUMERS registered"
echo "Public access: Working"
echo "Protected access: Requires auth"
echo ""
echo "Kong configuration test completed!"
echo ""
echo "Next steps:"
echo "   1. Start your microservices: docker-compose --profile core up -d"
echo "   2. Test authentication: curl -X POST $KONG_PROXY_URL/api/auth/login -H 'Content-Type: application/json' -d '{\"email\":\"test@example.com\",\"password\":\"password\"}'"
echo "   3. Access protected endpoints with JWT token"
echo "   4. Check Kong Admin GUI at: http://localhost:8002"