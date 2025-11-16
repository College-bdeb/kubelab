#!/bin/bash

# Script pour vérifier la santé des déploiements Kubernetes

NAMESPACE=${1:-dev}

echo "=== Health Check for namespace: $NAMESPACE ==="
echo ""

# Vérifier les pods
echo "Checking pods..."
UNHEALTHY_PODS=$(kubectl get pods -n $NAMESPACE --field-selector=status.phase!=Running --no-headers 2>/dev/null | wc -l)

if [ "$UNHEALTHY_PODS" -eq 0 ]; then
    echo "✅ All pods are running"
    kubectl get pods -n $NAMESPACE
else
    echo "❌ Found $UNHEALTHY_PODS unhealthy pod(s)"
    kubectl get pods -n $NAMESPACE
    exit 1
fi

echo ""

# Vérifier les deployments
echo "Checking deployments..."
kubectl get deployments -n $NAMESPACE

echo ""

# Vérifier l'ingress
echo "Checking ingress..."
kubectl get ingress -n $NAMESPACE

echo ""

# Tester l'accès au backend
echo "Testing backend health endpoint..."
BACKEND_POD=$(kubectl get pods -n $NAMESPACE -l app=backend -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

if [ -n "$BACKEND_POD" ]; then
    kubectl exec $BACKEND_POD -n $NAMESPACE -- wget -q -O- http://localhost:5000/api/health
    echo ""
    echo "✅ Backend is healthy"
else
    echo "❌ Backend pod not found"
    exit 1
fi

echo ""
echo "=== Health check complete ==="
