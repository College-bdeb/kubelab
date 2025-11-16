# Setup script for Windows PowerShell
# Helps students configure their environment

Write-Host "=== Kubernetes Lab Setup - Windows ===" -ForegroundColor Cyan
Write-Host ""

# Check Docker
Write-Host "Checking Docker..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version
    Write-Host "✓ Docker found: $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker not found. Please install Docker Desktop." -ForegroundColor Red
    Write-Host "Download from: https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
    exit 1
}

# Check kubectl
Write-Host "Checking kubectl..." -ForegroundColor Yellow
try {
    $kubectlVersion = kubectl version --client=true --short 2>$null
    Write-Host "✓ kubectl found: $kubectlVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ kubectl not found." -ForegroundColor Red
    Write-Host "Install via: choco install kubernetes-cli" -ForegroundColor Yellow
    Write-Host "Or download from: https://kubernetes.io/docs/tasks/tools/install-kubectl-windows/" -ForegroundColor Yellow
}

# Check Git
Write-Host "Checking Git..." -ForegroundColor Yellow
try {
    $gitVersion = git --version
    Write-Host "✓ Git found: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Git not found. Please install Git." -ForegroundColor Red
    Write-Host "Download from: https://git-scm.com/download/win" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "=== Environment Setup ===" -ForegroundColor Cyan

# Setup kubeconfig directory
$kubeDir = "$env:USERPROFILE\.kube"
if (-not (Test-Path $kubeDir)) {
    New-Item -ItemType Directory -Path $kubeDir -Force | Out-Null
    Write-Host "✓ Created .kube directory" -ForegroundColor Green
} else {
    Write-Host "✓ .kube directory exists" -ForegroundColor Green
}

Write-Host ""
Write-Host "=== Next Steps ===" -ForegroundColor Cyan
Write-Host "1. Save your kubeconfig file as: $kubeDir\config-lab" -ForegroundColor White
Write-Host "2. Set environment variable:" -ForegroundColor White
Write-Host "   `$env:KUBECONFIG=`"$kubeDir\config-lab`"" -ForegroundColor Yellow
Write-Host ""
Write-Host "3. Test connection:" -ForegroundColor White
Write-Host "   kubectl get nodes" -ForegroundColor Yellow
Write-Host ""
Write-Host "4. Start Docker Desktop if not already running" -ForegroundColor White
Write-Host ""
Write-Host "5. Test the application locally:" -ForegroundColor White
Write-Host "   cd app" -ForegroundColor Yellow
Write-Host "   docker-compose up" -ForegroundColor Yellow
Write-Host ""
Write-Host "Ready to start the lab! 🚀" -ForegroundColor Green
