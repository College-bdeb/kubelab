#!/bin/bash

# Script de nettoyage complet

set -e

echo "=== Kubernetes Lab Cleanup ==="
echo ""
echo "⚠️  This will destroy all resources!"
read -p "Are you sure? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Cleanup cancelled"
    exit 0
fi

# 1. Supprimer les ressources Kubernetes
echo "=== Cleaning up Kubernetes resources ==="
if [ -n "$KUBECONFIG" ] && kubectl cluster-info &>/dev/null; then
    kubectl delete namespace dev staging prod monitoring --ignore-not-found=true
    echo "✅ Namespaces deleted"
fi

# 2. Détruire l'infrastructure Terraform
echo "=== Destroying Terraform infrastructure ==="
cd ../terraform
terraform destroy -auto-approve
cd -

# 3. Nettoyer les fichiers locaux
echo "=== Cleaning up local files ==="
rm -f ~/.kube/config-k8s-lab
rm -rf ./student-kubeconfigs
rm -f /tmp/worker-join.sh /tmp/cert-key.txt

echo ""
echo "✅ Cleanup complete!"
