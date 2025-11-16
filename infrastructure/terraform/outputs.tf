output "master_ips" {
  description = "Public IP addresses of master nodes"
  value       = digitalocean_droplet.master[*].ipv4_address
}

output "master_private_ips" {
  description = "Private IP addresses of master nodes"
  value       = digitalocean_droplet.master[*].ipv4_address_private
}

output "worker_ips" {
  description = "Public IP addresses of worker nodes"
  value       = digitalocean_droplet.worker[*].ipv4_address
}

output "worker_private_ips" {
  description = "Private IP addresses of worker nodes"
  value       = digitalocean_droplet.worker[*].ipv4_address_private
}

output "load_balancer_ip" {
  description = "Load Balancer IP address"
  value       = digitalocean_loadbalancer.k8s_lab.ip
}

output "vpc_id" {
  description = "VPC ID"
  value       = digitalocean_vpc.k8s_lab.id
}

output "connection_commands" {
  description = "Commands to connect to nodes"
  value = <<-EOT
    Master 1: ssh root@${digitalocean_droplet.master[0].ipv4_address}
    Master 2: ssh root@${digitalocean_droplet.master[1].ipv4_address}
    Worker 1: ssh root@${digitalocean_droplet.worker[0].ipv4_address}
    Worker 2: ssh root@${digitalocean_droplet.worker[1].ipv4_address}
    
    Load Balancer IP: ${digitalocean_loadbalancer.k8s_lab.ip}
    
    Access URLs:
    - Dev: http://dev.todo-app.${digitalocean_loadbalancer.k8s_lab.ip}.nip.io
    - Staging: http://staging.todo-app.${digitalocean_loadbalancer.k8s_lab.ip}.nip.io
    - Prod: http://prod.todo-app.${digitalocean_loadbalancer.k8s_lab.ip}.nip.io
    - Monitoring: http://monitoring.lab.${digitalocean_loadbalancer.k8s_lab.ip}.nip.io
  EOT
}
