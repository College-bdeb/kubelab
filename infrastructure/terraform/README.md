# Kubernetes Lab - DigitalOcean Infrastructure

This directory contains Terraform configuration to provision the Kubernetes cluster on DigitalOcean.

## Prerequisites

- Terraform >= 1.5.0
- DigitalOcean account
- DigitalOcean API token

## Usage

### 1. Setup

```bash
# Export your DigitalOcean token
export DIGITALOCEAN_TOKEN="your_do_token_here"

# Initialize Terraform
terraform init
```

### 2. Plan

```bash
terraform plan
```

### 3. Apply

```bash
terraform apply
```

### 4. Get cluster credentials

```bash
# Save the kubeconfig
terraform output kubeconfig > ~/.kube/config-lab

# Set KUBECONFIG
export KUBECONFIG=~/.kube/config-lab

# Verify
kubectl get nodes
```

## Resources Created

- 2 Master nodes (control-plane-1, control-plane-2)
- 2 Worker nodes (worker-1, worker-2)
- 1 Load Balancer
- VPC network
- Firewall rules

## Estimated Cost

- ~$4-5 per 3-4 hours
- ~$120 per month if left running

## Destroy

```bash
terraform destroy
```

⚠️ **Important**: Always destroy resources after the lab to avoid unnecessary costs!
