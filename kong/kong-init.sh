#!/bin/bash

# Kong Initialization Script
# This script loads the Kong declarative configuration after Kong starts

set -e

echo "Waiting for Kong to be ready..."

# Wait for Kong Admin API to be available
until curl -f http://kong:8001/ || curl -f http://localhost:8001/; do
  echo "Waiting for Kong Admin API..."
  sleep 2
done

echo "Kong Admin API is ready!"

# Load Kong declarative configuration
echo "Loading Kong configuration..."

if curl -f http://kong:8001/ || curl -f http://localhost:8001/; then
  # Use Kong's declarative config API to load configuration
  if curl -X POST http://kong:8001/config \
    -H "Content-Type: application/json" \
    -d @kong.yml; then
    echo "Kong configuration loaded successfully!"
  else
    echo "Failed to load Kong configuration"
    exit 1
  fi
else
  echo "Kong Admin API is not accessible"
  exit 1
fi

# Verify configuration was loaded
echo "Verifying Kong configuration..."

# Check if services are registered
SERVICES=$(curl -s http://kong:8001/services | jq -r '.data | length')
if [ "$SERVICES" -gt 0 ]; then
  echo "Found $SERVICES services registered in Kong"
else
  echo "No services found in Kong"
fi

# Check if routes are registered
ROUTES=$(curl -s http://kong:8001/routes | jq -r '.data | length')
if [ "$ROUTES" -gt 0 ]; then
  echo "Found $ROUTES routes registered in Kong"
else
  echo "No routes found in Kong"
fi

# Check if consumers are registered
CONSUMERS=$(curl -s http://kong:8001/consumers | jq -r '.data | length')
if [ "$CONSUMERS" -gt 0 ]; then
  echo "Found $CONSUMERS consumers registered in Kong"
else
  echo "No consumers found in Kong"
fi

echo "Kong initialization completed!"
echo ""
echo "Kong Status Summary:"
echo "   Services: $SERVICES"
echo "   Routes: $ROUTES"
echo "   Consumers: $CONSUMERS"
echo ""
echo "Kong is ready to accept requests!"
echo "   Proxy URL: http://kong:8000"
echo "   Admin API: http://kong:8001"
echo "   Admin GUI: http://kong:8002"