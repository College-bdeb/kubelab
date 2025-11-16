terraform {
  required_version = ">= 1.5.0"
  
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.34"
    }
  }
}

provider "digitalocean" {
  token = var.do_token
}

# VPC for cluster isolation
resource "digitalocean_vpc" "k8s_lab" {
  name     = "k8s-lab-vpc"
  region   = var.region
  ip_range = "10.10.0.0/16"
}

# SSH Key for accessing nodes
resource "digitalocean_ssh_key" "k8s_lab" {
  name       = "k8s-lab-key"
  public_key = file(var.ssh_public_key_path)
}

# Master Nodes (Control Plane)
resource "digitalocean_droplet" "master" {
  count  = 2
  name   = "master-${count.index + 1}"
  region = var.region
  size   = "s-2vcpu-4gb"  # 4GB RAM, 2 vCPUs
  image  = "ubuntu-22-04-x64"
  
  ssh_keys = [digitalocean_ssh_key.k8s_lab.id]
  vpc_uuid = digitalocean_vpc.k8s_lab.id
  
  tags = ["k8s-lab", "master", "control-plane"]
  
  user_data = file("${path.module}/../scripts/init-master.sh")
}

# Worker Nodes
resource "digitalocean_droplet" "worker" {
  count  = 2
  name   = "worker-${count.index + 1}"
  region = var.region
  size   = "s-2vcpu-4gb"  # 4GB RAM, 2 vCPUs
  image  = "ubuntu-22-04-x64"
  
  ssh_keys = [digitalocean_ssh_key.k8s_lab.id]
  vpc_uuid = digitalocean_vpc.k8s_lab.id
  
  tags = ["k8s-lab", "worker"]
  
  user_data = file("${path.module}/../scripts/init-worker.sh")
}

# Load Balancer for Ingress
resource "digitalocean_loadbalancer" "k8s_lab" {
  name   = "k8s-lab-lb"
  region = var.region
  vpc_uuid = digitalocean_vpc.k8s_lab.id
  
  forwarding_rule {
    entry_port     = 80
    entry_protocol = "http"
    
    target_port     = 30080
    target_protocol = "http"
  }
  
  forwarding_rule {
    entry_port     = 443
    entry_protocol = "https"
    
    target_port     = 30443
    target_protocol = "https"
    
    tls_passthrough = true
  }
  
  healthcheck {
    port     = 30080
    protocol = "http"
    path     = "/healthz"
  }
  
  droplet_tag = "worker"
  
  depends_on = [digitalocean_droplet.worker]
}

# Firewall rules
resource "digitalocean_firewall" "k8s_lab" {
  name = "k8s-lab-firewall"
  
  droplet_ids = concat(
    digitalocean_droplet.master[*].id,
    digitalocean_droplet.worker[*].id
  )
  
  # Allow SSH from anywhere (for lab purposes)
  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }
  
  # Allow Kubernetes API (6443) from anywhere
  inbound_rule {
    protocol         = "tcp"
    port_range       = "6443"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }
  
  # Allow HTTP/HTTPS from Load Balancer
  inbound_rule {
    protocol                  = "tcp"
    port_range                = "30000-32767"
    source_load_balancer_uids = [digitalocean_loadbalancer.k8s_lab.id]
  }
  
  # Allow all traffic within VPC
  inbound_rule {
    protocol         = "tcp"
    port_range       = "1-65535"
    source_addresses = [digitalocean_vpc.k8s_lab.ip_range]
  }
  
  inbound_rule {
    protocol         = "udp"
    port_range       = "1-65535"
    source_addresses = [digitalocean_vpc.k8s_lab.ip_range]
  }
  
  # Allow all outbound traffic
  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
  
  outbound_rule {
    protocol              = "udp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
  
  outbound_rule {
    protocol              = "icmp"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}
