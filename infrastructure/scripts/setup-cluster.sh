#!/bin/bash

# Script de configuration complète du cluster Kubernetes
# À exécuter APRÈS le provisioning Terraform

set -e

echo "=== Kubernetes Lab Cluster Setup ==="
echo ""

# Vérifier que Terraform a été exécuté
if [ ! -f "../terraform/terraform.tfstate" ]; then
    echo "❌ Terraform state not found. Please run 'terraform apply' first."
    exit 1
fi

# Récupérer les IPs depuis Terraform
MASTER1_IP=$(terraform -chdir=../terraform output -raw master_ips | jq -r '.[0]')
MASTER1_PRIVATE_IP=$(terraform -chdir=../terraform output -raw master_private_ips | jq -r '.[0]')
MASTER2_IP=$(terraform -chdir=../terraform output -raw master_ips | jq -r '.[1]')
WORKER1_IP=$(terraform -chdir=../terraform output -raw worker_ips | jq -r '.[0]')
WORKER2_IP=$(terraform -chdir=../terraform output -raw worker_ips | jq -r '.[1]')
LB_IP=$(terraform -chdir=../terraform output -raw load_balancer_ip)

echo "Master 1: $MASTER1_IP (Private: $MASTER1_PRIVATE_IP)"
echo "Master 2: $MASTER2_IP"
echo "Worker 1: $WORKER1_IP"
echo "Worker 2: $WORKER2_IP"
echo "Load Balancer: $LB_IP"
echo ""

# 1. Initialiser le premier master
echo "=== Step 1: Initialize first master node ==="
ssh -o StrictHostKeyChecking=no root@$MASTER1_IP << 'ENDSSH'
kubeadm init \
  --pod-network-cidr=10.244.0.0/16 \
  --apiserver-advertise-address=$(hostname -I | awk '{print $1}') \
  --control-plane-endpoint=$(hostname -I | awk '{print $1}'):6443 \
  --upload-certs

# Configurer kubectl pour root
mkdir -p $HOME/.kube
cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
chown $(id -u):$(id -g) $HOME/.kube/config

# Installer Calico pour le réseau pod
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.26.1/manifests/calico.yaml

# Générer les commandes de join
kubeadm token create --print-join-command > /tmp/worker-join.sh
kubeadm init phase upload-certs --upload-certs 2>/dev/null | tail -1 > /tmp/cert-key.txt

echo "✅ Master 1 initialized"
ENDSSH

# Récupérer les commandes de join
echo "=== Step 2: Get join commands ==="
scp root@$MASTER1_IP:/tmp/worker-join.sh /tmp/
scp root@$MASTER1_IP:/tmp/cert-key.txt /tmp/
CERT_KEY=$(cat /tmp/cert-key.txt)
WORKER_JOIN=$(cat /tmp/worker-join.sh)

# 2. Joindre le deuxième master
echo "=== Step 3: Join second master node ==="
ssh -o StrictHostKeyChecking=no root@$MASTER2_IP << ENDSSH
$WORKER_JOIN --control-plane --certificate-key $CERT_KEY
mkdir -p \$HOME/.kube
cp -i /etc/kubernetes/admin.conf \$HOME/.kube/config
echo "✅ Master 2 joined"
ENDSSH

# 3. Joindre les workers
echo "=== Step 4: Join worker nodes ==="
for WORKER_IP in $WORKER1_IP $WORKER2_IP; do
    ssh -o StrictHostKeyChecking=no root@$WORKER_IP << ENDSSH
$WORKER_JOIN
echo "✅ Worker $WORKER_IP joined"
ENDSSH
done

# 4. Installer Nginx Ingress Controller
echo "=== Step 5: Install Nginx Ingress Controller ==="
ssh root@$MASTER1_IP << 'ENDSSH'
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.9.4/deploy/static/provider/baremetal/deploy.yaml

# Patcher le service pour utiliser NodePort
kubectl patch svc ingress-nginx-controller -n ingress-nginx -p '{"spec":{"type":"NodePort","ports":[{"port":80,"nodePort":30080,"name":"http"},{"port":443,"nodePort":30443,"name":"https"}]}}'

echo "✅ Nginx Ingress installed"
ENDSSH

# 5. Créer les namespaces
echo "=== Step 6: Create namespaces ==="
scp ../../kubernetes/base/namespace.yaml root@$MASTER1_IP:/tmp/
ssh root@$MASTER1_IP "kubectl apply -f /tmp/namespace.yaml"

# 6. Installer le monitoring
echo "=== Step 7: Install monitoring stack ==="
scp -r ../../kubernetes/monitoring root@$MASTER1_IP:/tmp/
ssh root@$MASTER1_IP << 'ENDSSH'
kubectl apply -f /tmp/monitoring/namespace.yaml
kubectl apply -f /tmp/monitoring/prometheus/
kubectl apply -f /tmp/monitoring/grafana/
kubectl apply -f /tmp/monitoring/loki/
kubectl apply -f /tmp/monitoring/ingress.yaml
echo "✅ Monitoring stack installed"
ENDSSH

# 7. Récupérer le kubeconfig
echo "=== Step 8: Download kubeconfig ==="
scp root@$MASTER1_IP:/etc/kubernetes/admin.conf ~/.kube/config-k8s-lab
export KUBECONFIG=~/.kube/config-k8s-lab

# Remplacer l'IP privée par l'IP publique dans kubeconfig
sed -i "s/$MASTER1_PRIVATE_IP/$MASTER1_IP/g" ~/.kube/config-k8s-lab

echo ""
echo "✅ Cluster setup complete!"
echo ""
echo "=== Next Steps ==="
echo "1. Export KUBECONFIG:"
echo "   export KUBECONFIG=~/.kube/config-k8s-lab"
echo ""
echo "2. Verify cluster:"
echo "   kubectl get nodes"
echo ""
echo "3. Access URLs (replace LOAD_BALANCER_IP with: $LB_IP):"
echo "   - Dev: http://dev.todo-app.$LB_IP.nip.io"
echo "   - Staging: http://staging.todo-app.$LB_IP.nip.io"
echo "   - Prod: http://prod.todo-app.$LB_IP.nip.io"
echo "   - Monitoring: http://monitoring.lab.$LB_IP.nip.io"
echo ""
echo "4. Update Ingress manifests with the Load Balancer IP"
echo ""
