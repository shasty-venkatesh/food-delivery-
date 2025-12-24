# Run All Services in Current Terminal with Background Jobs
Write-Host "Installing dependencies..." -ForegroundColor Green

# Install Node.js dependencies
Push-Location "E:\System design\food delivery\service-gateway"
npm install --silent
Pop-Location

Push-Location "E:\System design\food delivery\api-gateway"
npm install --silent
Pop-Location

Push-Location "E:\System design\food delivery\order-service"
npm install --silent
Pop-Location

# Install Python dependencies
Push-Location "E:\System design\food delivery\restaurant-service"
pip install -q -r requirements.txt
Pop-Location

Write-Host "`nStarting all services..." -ForegroundColor Green

# Start Service Gateway
$serviceGateway = Start-Job -ScriptBlock {
    Set-Location "E:\System design\food delivery\service-gateway"
    $env:PORT=4000
    node server.js
}
Write-Host "✓ Service Gateway started (Port 4000)" -ForegroundColor Cyan

Start-Sleep -Seconds 2

# Start Restaurant Services
$restaurant1 = Start-Job -ScriptBlock {
    Set-Location "E:\System design\food delivery\restaurant-service"
    $env:PORT=3002
    $env:INSTANCE_ID="restaurant-service-1"
    python server.py
}
Write-Host "✓ Restaurant Service 1 started (Port 3002)" -ForegroundColor Cyan

$restaurant2 = Start-Job -ScriptBlock {
    Set-Location "E:\System design\food delivery\restaurant-service"
    $env:PORT=3003
    $env:INSTANCE_ID="restaurant-service-2"
    python server.py
}
Write-Host "✓ Restaurant Service 2 started (Port 3003)" -ForegroundColor Cyan

Start-Sleep -Seconds 2

# Start Order Services
$order1 = Start-Job -ScriptBlock {
    Set-Location "E:\System design\food delivery\order-service"
    $env:PORT=3001
    $env:INSTANCE_ID="order-service-1"
    $env:SERVICE_GATEWAY="http://localhost:4000"
    node server.js
}
Write-Host "✓ Order Service 1 started (Port 3001)" -ForegroundColor Cyan

$order2 = Start-Job -ScriptBlock {
    Set-Location "E:\System design\food delivery\order-service"
    $env:PORT=3004
    $env:INSTANCE_ID="order-service-2"
    $env:SERVICE_GATEWAY="http://localhost:4000"
    node server.js
}
Write-Host "✓ Order Service 2 started (Port 3004)" -ForegroundColor Cyan

$order3 = Start-Job -ScriptBlock {
    Set-Location "E:\System design\food delivery\order-service"
    $env:PORT=3005
    $env:INSTANCE_ID="order-service-3"
    $env:SERVICE_GATEWAY="http://localhost:4000"
    node server.js
}
Write-Host "✓ Order Service 3 started (Port 3005)" -ForegroundColor Cyan

Start-Sleep -Seconds 3

# Start API Gateway
$apiGateway = Start-Job -ScriptBlock {
    Set-Location "E:\System design\food delivery\api-gateway"
    $env:PORT=8080
    node server.js
}
Write-Host "✓ API Gateway started (Port 8080)" -ForegroundColor Cyan

Start-Sleep -Seconds 2

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "   All Services Running!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "`nAPI Gateway:     http://localhost:8080" -ForegroundColor Yellow
Write-Host "Service Gateway: http://localhost:4000" -ForegroundColor Yellow
Write-Host "`nOrder Services:      3001, 3004, 3005" -ForegroundColor Gray
Write-Host "Restaurant Services: 3002, 3003" -ForegroundColor Gray
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "Monitoring service output..." -ForegroundColor Cyan
Write-Host "Press Ctrl+C to stop all services`n" -ForegroundColor Red

# Monitor jobs and show output
$jobs = @($serviceGateway, $apiGateway, $order1, $order2, $order3, $restaurant1, $restaurant2)

try {
    while ($true) {
        foreach ($job in $jobs) {
            $output = Receive-Job -Job $job -ErrorAction SilentlyContinue
            if ($output) {
                Write-Host $output
            }
            
            if ($job.State -eq "Failed") {
                Write-Host "Job $($job.Name) failed!" -ForegroundColor Red
            }
        }
        Start-Sleep -Milliseconds 500
    }
}
finally {
    Write-Host "`n`nStopping all services..." -ForegroundColor Yellow
    $jobs | Stop-Job
    $jobs | Remove-Job
    Write-Host "All services stopped." -ForegroundColor Green
}
