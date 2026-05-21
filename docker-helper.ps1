# WooCommerce Podman Compose Helper Script
# Usage: .\docker-helper.ps1 [command]
# Note: This script works with both Docker and Podman (auto-detects)

param(
    [string]$Command = "help"
)

# Detect container runtime (Docker or Podman)
$ContainerRuntime = "docker-compose"
if (-not (Get-Command docker-compose -ErrorAction SilentlyContinue)) {
    if (Get-Command podman-compose -ErrorAction SilentlyContinue) {
        $ContainerRuntime = "podman-compose"
        Write-Host "Using Podman Compose" -ForegroundColor Cyan
    }
}

function Show-Help {
    Write-Host "WooCommerce & Flowise Docker Compose Helper Commands:`n" -ForegroundColor Cyan
    Write-Host "Core Services:" -ForegroundColor White
    Write-Host "  up              - Start all services" -ForegroundColor Yellow
    Write-Host "  down            - Stop all services" -ForegroundColor Yellow
    Write-Host "  restart         - Restart all services" -ForegroundColor Yellow
    Write-Host "  ps              - Show running services" -ForegroundColor Yellow
    Write-Host "  status          - Show service status and access info" -ForegroundColor Yellow
    Write-Host "  reset           - Stop and remove all data (WARNING)" -ForegroundColor Red
    Write-Host "`nLogs:" -ForegroundColor White
    Write-Host "  logs            - View logs from all services" -ForegroundColor Yellow
    Write-Host "  logs-wp         - View WordPress logs" -ForegroundColor Yellow
    Write-Host "  logs-db         - View MySQL logs" -ForegroundColor Yellow
    Write-Host "  logs-flowise    - View Flowise logs" -ForegroundColor Yellow
    Write-Host "  logs-redis      - View Redis logs" -ForegroundColor Yellow
    Write-Host "`nContainers:" -ForegroundColor White
    Write-Host "  shell           - Open bash shell in WordPress container" -ForegroundColor Yellow
    Write-Host "  shell-flowise   - Open shell in Flowise container" -ForegroundColor Yellow
    Write-Host "  mysql           - Open MySQL shell" -ForegroundColor Yellow
    Write-Host "  redis           - Open Redis CLI" -ForegroundColor Yellow
    Write-Host "`nWP-CLI:" -ForegroundColor White
    Write-Host "  wp [cmd]        - Run WP-CLI command" -ForegroundColor Yellow
    Write-Host "  help            - Show this help message" -ForegroundColor Yellow
    Write-Host "`nExamples:`n" -ForegroundColor Cyan
    Write-Host "  .\docker-helper.ps1 up" -ForegroundColor Green
    Write-Host "  .\docker-helper.ps1 logs-flowise" -ForegroundColor Green
    Write-Host "  .\docker-helper.ps1 shell-flowise" -ForegroundColor Green
    Write-Host "  .\docker-helper.ps1 wp 'product list'" -ForegroundColor Green
}

function Start-Services {
    Write-Host "Starting WooCommerce services..." -ForegroundColor Green
    & $ContainerRuntime up -d
    Write-Host "Services started. Waiting for initialization..." -ForegroundColor Green
    Start-Sleep -Seconds 5
    Show-Status
}

function Stop-Services {
    Write-Host "Stopping WooCommerce services..." -ForegroundColor Yellow
    & $ContainerRuntime down
    Write-Host "Services stopped." -ForegroundColor Green
}

function Restart-Services {
    Write-Host "Restarting WooCommerce services..." -ForegroundColor Yellow
    & $ContainerRuntime restart
    Start-Sleep -Seconds 3
    Show-Status
}

function Show-Logs {
    & $ContainerRuntime logs -f
}

function Show-WPLogs {
    & $ContainerRuntime logs -f wordpress
}

function Show-DBLogs {
    docker-compose logs -f db
}

function Show-FlowiseLogs {
    docker-compose logs -f flowise
}

function Show-RedisLogs {
    docker-compose logs -f redis
}

function Show-ProcessStatus {
    docker-compose ps
}

function Show-Status {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "WooCommerce Store Information" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan

    Write-Host "Services Status:" -ForegroundColor Yellow
    & $ContainerRuntime ps

    Write-Host "`nAccess URLs:" -ForegroundColor Yellow
    Write-Host "  📱 Store Front:    http://localhost:8081" -ForegroundColor Green
    Write-Host "  🔑 Admin Panel:    http://localhost:8081/wp-admin" -ForegroundColor Green
    Write-Host "  🛍️  Shop Page:      http://localhost:8081/shop" -ForegroundColor Green
    Write-Host "  🤖 Flowise UI:     http://localhost:3000" -ForegroundColor Green

    Write-Host "`nWooCommerce Login:" -ForegroundColor Yellow
    Write-Host "  Username:     admin" -ForegroundColor Green
    Write-Host "  Password:     admin123" -ForegroundColor Green
    Write-Host "  Email:        admin@teststore.local" -ForegroundColor Green

    Write-Host "`nDatabase Access:" -ForegroundColor Yellow
    Write-Host "  Host:         localhost" -ForegroundColor Green
    Write-Host "  Port:         3306" -ForegroundColor Green
    Write-Host "  User:         wordpress" -ForegroundColor Green
    Write-Host "  Password:     wordpress123" -ForegroundColor Green
    Write-Host "  Databases:    wordpress, flowise" -ForegroundColor Green

    Write-Host "`nRedis Cache:" -ForegroundColor Yellow
    Write-Host "  Host:         localhost" -ForegroundColor Green
    Write-Host "  Port:         6379" -ForegroundColor Green

    Write-Host "`n========================================`n" -ForegroundColor Cyan
}

function Reset-Everything {
    Write-Host "WARNING: This will delete all data!" -ForegroundColor Red
    Write-Host "Type 'YES' to confirm: " -ForegroundColor Yellow -NoNewline
    $response = Read-Host

    if ($response -eq "YES") {
        Write-Host "Resetting container environment..." -ForegroundColor Red
        & $ContainerRuntime down -v
        Write-Host "All data deleted. Run '.\docker-helper.ps1 up' to start fresh." -ForegroundColor Green
    } else {
        Write-Host "Reset cancelled." -ForegroundColor Yellow
    }
}

function Open-WordPressShell {
    docker-compose exec wordpress bash
}

function Open-FloWiseShell {
    docker-compose exec flowise sh
}

function Open-MySQLShell {
    docker-compose exec db mysql -u wordpress -pwordpress123 wordpress
}

function Open-RedisShell {
    docker-compose exec redis redis-cli
}

function Run-WPCommand {
    param([string]$WPCmd)
    if ($WPCmd) {
        & $ContainerRuntime run --rm wp-cli wp --allow-root $WPCmd
    } else {
        Write-Host "Please provide a WP-CLI command. Example: .\docker-helper.ps1 wp 'product list'" -ForegroundColor Yellow
    }
}

# Route commands
switch ($Command.ToLower()) {
    "up" { Start-Services }
    "down" { Stop-Services }
    "restart" { Restart-Services }
    "logs" { Show-Logs }
    "logs-wp" { Show-WPLogs }
    "logs-db" { Show-DBLogs }
    "logs-flowise" { Show-FlowiseLogs }
    "logs-redis" { Show-RedisLogs }
    "ps" { Show-ProcessStatus }
    "status" { Show-Status }
    "reset" { Reset-Everything }
    "shell" { Open-WordPressShell }
    "shell-flowise" { Open-FloWiseShell }
    "mysql" { Open-MySQLShell }
    "redis" { Open-RedisShell }
    "wp" {
        $args = $args -join ' '
        Run-WPCommand $args
    }
    "help" { Show-Help }
    default {
        Write-Host "Unknown command: $Command`n" -ForegroundColor Red
        Show-Help
    }
}

