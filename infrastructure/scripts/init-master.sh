#!/bin/bash

# Script d'initialisation pour les masters (Control Plane)
# Ce script est exécuté automatiquement par Terraform via user_data

set -e

echo "=== Initializing Master Node ==="

# Mise à jour du système
apt-get update
apt-get upgrade -y

# Installation des dépendances
apt-get install -y apt-transport-https ca-certificates curl software-properties-common

# Désactiver le swap (requis pour Kubernetes)
swapoff -a
sed -i '/ swap / s/^/#/' /etc/fstab

# Installer containerd
cat <<EOF | tee /etc/modules-load.d/containerd.conf
overlay
br_netfilter
EOF

modprobe overlay
modprobe br_netfilter

# Configuration sysctl pour Kubernetes
cat <<EOF | tee /etc/sysctl.d/99-kubernetes-cri.conf
net.bridge.bridge-nf-call-iptables  = 1
net.ipv4.ip_forward                 = 1
net.bridge.bridge-nf-call-ip6tables = 1
EOF

sysctl --system

# Installer containerd
apt-get install -y containerd
mkdir -p /etc/containerd
containerd config default | tee /etc/containerd/config.toml
systemctl restart containerd
systemctl enable containerd

# Ajouter le repository Kubernetes
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.28/deb/Release.key | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.28/deb/ /' | tee /etc/apt/sources.list.d/kubernetes.list

# Installer kubeadm, kubelet et kubectl
apt-get update
apt-get install -y kubelet=1.28.0-1.1 kubeadm=1.28.0-1.1 kubectl=1.28.0-1.1
apt-mark hold kubelet kubeadm kubectl

# Activer kubelet
systemctl enable kubelet

echo "=== Master node initialized. Ready for kubeadm init ==="
echo "Run manually: kubeadm init --pod-network-cidr=10.244.0.0/16 --apiserver-advertise-address=<PRIVATE_IP>"
