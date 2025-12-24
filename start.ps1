# Simple startup script that runs all services sequentially
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Food Delivery Application Startup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Install dependencies
Write-Host "[1/7] Installing Service Gateway dependencies..." -ForegroundColor Yellow
cd "E:\System design\food delivery\service-gateway"
npm install --silent

Write-Host "[2/7] Installing API Gateway dependencies..." -ForegroundColor Yellow
cd "E:\System design\food delivery\api-gateway"
npm install --silent

Write-Host "[3/7] Installing Order Service dependencies..." -ForegroundColor Yellow
cd "E:\System design\food delivery\order-service"
npm install --silent

Write-Host "[4/7] Installing Restaurant Service dependencies..." -ForegroundColor Yellow
cd "E:\System design\food delivery\restaurant-service"
pip install -q -r requirements.txt

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  All dependencies installed!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

Write-Host "Starting services in new windows..." -ForegroundColor Cyan
Write-Host ""

# Start Service Gateway
Write-Host "Starting Service Gateway (Port 4000)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\service-gateway'; Write-Host 'Service Gateway Starting...' -ForegroundColor Cyan; `$env:PORT=4000; node server.js"

Start-Sleep -Seconds 3

# Start Restaurant Services
Write-Host "Starting Restaurant Service 1 (Port 3002)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\restaurant-service'; Write-Host 'Restaurant Service 1 Starting...' -ForegroundColor Cyan; `$env:PORT=3002; `$env:INSTANCE_ID='restaurant-service-1'; python server.py"

Write-Host "Starting Restaurant Service 2 (Port 3003)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\restaurant-service'; Write-Host 'Restaurant Service 2 Starting...' -ForegroundColor Cyan; `$env:PORT=3003; `$env:INSTANCE_ID='restaurant-service-2'; python server.py"

Start-Sleep -Seconds 3

# Start Order Services
Write-Host "Starting Order Service 1 (Port 3001)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\order-service'; Write-Host 'Order Service 1 Starting...' -ForegroundColor Cyan; `$env:PORT=3001; `$env:INSTANCE_ID='order-service-1'; `$env:SERVICE_GATEWAY='http://localhost:4000'; node server.js"

Write-Host "Starting Order Service 2 (Port 3004)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\order-service'; Write-Host 'Order Service 2 Starting...' -ForegroundColor Cyan; `$env:PORT=3004; `$env:INSTANCE_ID='order-service-2'; `$env:SERVICE_GATEWAY='http://localhost:4000'; node server.js"

Write-Host "Starting Order Service 3 (Port 3005)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\order-service'; Write-Host 'Order Service 3 Starting...' -ForegroundColor Cyan; `$env:PORT=3005; `$env:INSTANCE_ID='order-service-3'; `$env:SERVICE_GATEWAY='http://localhost:4000'; node server.js"

Start-Sleep -Seconds 5

# Start API Gateway (last)
Write-Host "Starting API Gateway (Port 8080)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'E:\System design\food delivery\api-gateway'; Write-Host 'API Gateway Starting...' -ForegroundColor Cyan; `$env:PORT=8080; node server.js"

Start-Sleep -Seconds 3

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  All Services Started Successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Dashboard URL: " -NoNewline -ForegroundColor Cyan
Write-Host "file:///E:/System%20design/food%20delivery/dashboard.html" -ForegroundColor White
Write-Host ""
Write-Host "API Gateway:     http://localhost:8080" -ForegroundColor White
Write-Host "Service Gateway: http://localhost:4000" -ForegroundColor White
Write-Host ""
Write-Host "Order Services:      3001, 3004, 3005" -ForegroundColor Gray
Write-Host "Restaurant Services: 3002, 3003" -ForegroundColor Gray
Write-Host ""
Write-Host "Opening dashboard in browser..." -ForegroundColor Cyan
Start-Sleep -Seconds 2

Start-Process "E:\System design\food delivery\dashboard.html"

Write-Host ""
Write-Host "Dashboard opened! You should now see the application." -ForegroundColor Green
Write-Host "Close the PowerShell windows to stop services." -ForegroundColor Yellow
