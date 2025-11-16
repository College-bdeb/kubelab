#!/bin/bash

# Script de test rapide pour vérifier l'application localement

echo "=== Testing Todo App Locally ==="
echo ""

# Vérifier Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker not found. Please install Docker Desktop."
    exit 1
fi

# Vérifier Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo "❌ docker-compose not found. Please install docker-compose."
    exit 1
fi

echo "✅ Docker is installed"

# Démarrer l'application
echo "Starting application..."
cd app
docker-compose up -d

echo "Waiting for services to be ready..."
sleep 30

# Test backend health
echo "Testing backend..."
BACKEND_HEALTH=$(curl -s http://localhost:5000/api/health | grep -o '"status":"ok"')
if [ -n "$BACKEND_HEALTH" ]; then
    echo "✅ Backend is healthy"
else
    echo "❌ Backend health check failed"
    docker-compose logs backend
    exit 1
fi

# Test frontend
echo "Testing frontend..."
FRONTEND_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost)
if [ "$FRONTEND_STATUS" = "200" ]; then
    echo "✅ Frontend is accessible"
else
    echo "❌ Frontend not accessible (HTTP $FRONTEND_STATUS)"
    exit 1
fi

echo ""
echo "=== All tests passed! ==="
echo ""
echo "Access the application at: http://localhost"
echo ""
echo "To stop: docker-compose down"
