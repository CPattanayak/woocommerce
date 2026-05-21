#!/usr/bin/env powershell
# Podman Quick Setup Script for WooCommerce
# Run this once to initialize Podman and start WooCommerce

param(
    [switch]$SkipMachineSetup = $false
)

# Colors
$ErrorColor = "Red"
$SuccessColor = "Green"
$InfoColor = "Cyan"
$WarningColor = "Yellow"

function Write-Step {
    param([string]$Message)
    Write-Host "→ $Message" -ForegroundColor $InfoColor
}

function Write-Success {
    param([string]$Message)
    Write-Host "✓ $Message" -ForegroundColor $SuccessColor
}

function Write-Error-Custom {
    param([string]$Message)
    Write-Host "✗ $Message" -ForegroundColor $ErrorColor
}

# Banner
Write-Host "`n" -ForegroundColor $InfoColor
Write-Host "╔════════════════════════════════════════════╗" -ForegroundColor $InfoColor
Write-Host "║  WooCommerce Podman Quick Setup (Windows)  ║" -ForegroundColor $InfoColor
Write-Host "╚════════════════════════════════════════════╝" -ForegroundColor $InfoColor
Write-Host ""

# Check if Podman is installed
Write-Step "Checking Podman installation..."
if (Get-Command podman -ErrorAction SilentlyContinue) {
    $podmanVersion = podman --version
    Write-Success "$podmanVersion installed"
} else {
    Write-Error-Custom "Podman not found. Please install Podman first."
    Write-Host "Download from: https://podman.io/docs/installation/windows" -ForegroundColor $WarningColor
    exit 1
}

# Check if Podman Compose is installed
Write-Step "Checking Podman Compose installation..."
if (Get-Command podman-compose -ErrorAction SilentlyContinue) {
    $composeVersion = podman-compose --version
    Write-Success "$composeVersion installed"
} else {
    Write-Error-Custom "Podman Compose not found."
    Write-Host "Installing with pip..." -ForegroundColor $WarningColor
    pip install podman-compose
    if (-not (Get-Command podman-compose -ErrorAction SilentlyContinue)) {
        Write-Error-Custom "Failed to install Podman Compose"
        Write-Host "Try manual installation: pip install --user podman-compose" -ForegroundColor $WarningColor
        exit 1
    }
    Write-Success "Podman Compose installed"
}

# Initialize Podman Machine if needed
if (-not $SkipMachineSetup) {
    Write-Step "Checking Podman Machine..."
    $machines = podman machine list --quiet

    if (-not $machines) {
        Write-Host "No Podman machine found. Initializing..." -ForegroundColor $WarningColor

        Write-Step "Initializing Podman Machine (this may take a few minutes)..."
        podman machine init --cpus 4 --memory 4096 --disk-size 100

        if ($LASTEXITCODE -eq 0) {
            Write-Success "Podman Machine initialized"
        } else {
            Write-Error-Custom "Failed to initialize Podman Machine"
            exit 1
        }
    } else {
        Write-Success "Podman Machine exists"
    }

    # Start Podman Machine
    Write-Step "Starting Podman Machine..."
    $machineStatus = podman machine inspect --format '{{.Running}}' 2>/dev/null

    if ($machineStatus -ne "true") {
        podman machine start
        Start-Sleep -Seconds 3
        Write-Success "Podman Machine started"
    } else {
        Write-Success "Podman Machine is already running"
    }
}

# Verify Podman is working
Write-Step "Verifying Podman connectivity..."
$testRun = podman run --rm hello-world 2>&1 | Select-String "Hello from Docker"
if ($testRun) {
    Write-Success "Podman is working correctly"
} else {
    Write-Warning "Podman test failed. Trying to diagnose..."
    podman system info
}

# Get project directory
$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $projectDir
Write-Success "Project directory: $projectDir"

# Check if docker-compose.yml exists
if (-not (Test-Path "docker-compose.yml")) {
    Write-Error-Custom "docker-compose.yml not found in project directory"
    exit 1
}
Write-Success "docker-compose.yml found"

# Show what we're about to do
Write-Host "`n" -ForegroundColor $InfoColor
Write-Host "Ready to start WooCommerce with Podman!" -ForegroundColor $SuccessColor
Write-Host ""
Write-Host "Configuration Summary:" -ForegroundColor $WarningColor
Write-Host "  Project Directory: $projectDir"
Write-Host "  Container Runtime: Podman Compose"
    Write-Host "  Services:"
    Write-Host "    - MySQL Database (Port 3306)"
    Write-Host "    - WordPress (Port 8081, 443)"
    Write-Host "    - WP-CLI (for setup)"
Write-Host ""

# Start services
Write-Host "Starting services..." -ForegroundColor $InfoColor
podman-compose up -d

if ($LASTEXITCODE -eq 0) {
    Write-Success "Services started successfully!"

    Write-Host "`n" -ForegroundColor $InfoColor
    Write-Host "╔════════════════════════════════════════════╗" -ForegroundColor $SuccessColor
    Write-Host "║           Setup Complete!                  ║" -ForegroundColor $SuccessColor
    Write-Host "╚════════════════════════════════════════════╝" -ForegroundColor $SuccessColor
    Write-Host ""
    Write-Host "📍 Access your store:" -ForegroundColor $SuccessColor
    Write-Host "   Store Front:  http://localhost:8081" -ForegroundColor $InfoColor
    Write-Host "   Admin Panel:  http://localhost:8081/wp-admin" -ForegroundColor $InfoColor
    Write-Host ""
    Write-Host "👤 Login Credentials:" -ForegroundColor $SuccessColor
    Write-Host "   Username: admin" -ForegroundColor $InfoColor
    Write-Host "   Password: admin123" -ForegroundColor $InfoColor
    Write-Host ""
    Write-Host "⏱️  Initialization:" -ForegroundColor $SuccessColor
    Write-Host "   Full setup takes 2-3 minutes" -ForegroundColor $WarningColor
    Write-Host "   WooCommerce and products are created automatically" -ForegroundColor $WarningColor
    Write-Host ""
    Write-Host "📝 Common Commands:" -ForegroundColor $SuccessColor
    Write-Host "   View Status:    .\docker-helper.ps1 status" -ForegroundColor $InfoColor
    Write-Host "   View Logs:      .\docker-helper.ps1 logs" -ForegroundColor $InfoColor
    Write-Host "   Stop Services:  .\docker-helper.ps1 down" -ForegroundColor $InfoColor
    Write-Host "   Reset All:      .\docker-helper.ps1 reset" -ForegroundColor $InfoColor
    Write-Host ""
    Write-Host "📚 For more help:" -ForegroundColor $SuccessColor
    Write-Host "   Read: README.md" -ForegroundColor $InfoColor
    Write-Host "   Read: PODMAN_GUIDE.md" -ForegroundColor $InfoColor
    Write-Host ""
} else {
    Write-Error-Custom "Failed to start services"
    Write-Host "Check your Podman Machine is running: podman machine list" -ForegroundColor $WarningColor
    exit 1
}

