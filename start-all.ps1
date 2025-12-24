# Start All Services for Food Delivery Application
# This script runs all services in separate PowerShell windows

Write-Host "Starting Food Delivery Application Services..." -ForegroundColor Green

# Start Service Gateway
Write-Host "Starting Service Gateway..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\service-gateway'; npm install; `$env:PORT=4000; node server.js"

Start-Sleep -Seconds 3

# Start Restaurant Service Instance 1
Write-Host "Starting Restaurant Service 1..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\restaurant-service'; pip install -r requirements.txt; `$env:PORT=3002; `$env:INSTANCE_ID='restaurant-service-1'; python server.py"

# Start Restaurant Service Instance 2
Write-Host "Starting Restaurant Service 2..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\restaurant-service'; `$env:PORT=3003; `$env:INSTANCE_ID='restaurant-service-2'; python server.py"

Start-Sleep -Seconds 3

# Start Order Service Instance 1
Write-Host "Starting Order Service 1..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\order-service'; npm install; `$env:PORT=3001; `$env:INSTANCE_ID='order-service-1'; `$env:SERVICE_GATEWAY='http://localhost:4000'; node server.js"

# Start Order Service Instance 2
Write-Host "Starting Order Service 2..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\order-service'; `$env:PORT=3004; `$env:INSTANCE_ID='order-service-2'; `$env:SERVICE_GATEWAY='http://localhost:4000'; node server.js"

# Start Order Service Instance 3
Write-Host "Starting Order Service 3..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\order-service'; `$env:PORT=3005; `$env:INSTANCE_ID='order-service-3'; `$env:SERVICE_GATEWAY='http://localhost:4000'; node server.js"

Start-Sleep -Seconds 5

# Start API Gateway (should start last)
Write-Host "Starting API Gateway..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\api-gateway'; npm install; `$env:PORT=8080; node server.js"

Start-Sleep -Seconds 2

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "All Services Started!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "`nAPI Gateway: http://localhost:8080" -ForegroundColor Cyan
Write-Host "Service Gateway: http://localhost:4000" -ForegroundColor Cyan
Write-Host "`nOrder Services: 3001, 3004, 3005" -ForegroundColor Gray
Write-Host "Restaurant Services: 3002, 3003" -ForegroundColor Gray
Write-Host "`nPress Ctrl+C in each window to stop services" -ForegroundColor Yellow
