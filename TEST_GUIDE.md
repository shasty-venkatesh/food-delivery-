# Test Scripts for Food Delivery Application

## Prerequisites
Ensure all services are running:
```bash
docker-compose up --build
```

## Test Load Balancing

### Test Order Service Load Balancing
Run this multiple times to see different instances handling requests:

```bash
curl -X POST http://localhost:8080/api/orders \
  -H "Content-Type: application/json" \
  -d '{
    "customerId": "CUST-001",
    "restaurantId": "REST-1",
    "items": ["Margherita Pizza", "Pepperoni Pizza"]
  }'
```

Each response will show which instance processed the request.

### Test Restaurant Service Load Balancing
```bash
curl http://localhost:8080/api/restaurants
```

Run multiple times to see load distribution across restaurant service instances.

### Test Inter-Service Communication
Create an order that validates restaurant via Service Gateway:

```bash
curl -X POST http://localhost:8080/api/orders \
  -H "Content-Type: application/json" \
  -d '{
    "customerId": "CUST-002",
    "restaurantId": "REST-2",
    "items": ["Classic Burger", "Fries"]
  }'
```

## Health Checks

### API Gateway Health
```bash
curl http://localhost:8080/health
```

### Service Gateway Health
```bash
curl http://localhost:4000/health
```

## Full Test Workflow

1. **Get all restaurants**
```bash
curl http://localhost:8080/api/restaurants
```

2. **Get specific restaurant**
```bash
curl http://localhost:8080/api/restaurants/REST-1
```

3. **Get restaurant menu**
```bash
curl http://localhost:8080/api/restaurants/REST-1/menu
```

4. **Create order**
```bash
curl -X POST http://localhost:8080/api/orders \
  -H "Content-Type: application/json" \
  -d '{
    "customerId": "CUST-003",
    "restaurantId": "REST-1",
    "items": ["Margherita Pizza", "Pasta"]
  }'
```

5. **Get all orders**
```bash
curl http://localhost:8080/api/orders
```

6. **Update order status**
```bash
# Replace ORDER_ID with actual order ID from previous response
curl -X PATCH http://localhost:8080/api/orders/ORDER_ID/status \
  -H "Content-Type: application/json" \
  -d '{"status": "preparing"}'
```

## Load Testing

### Automated Load Test
Run multiple requests to observe load balancing:

```bash
# Linux/Mac
for i in {1..10}; do
  curl -X POST http://localhost:8080/api/orders \
    -H "Content-Type: application/json" \
    -d "{\"customerId\": \"CUST-$i\", \"restaurantId\": \"REST-1\", \"items\": [\"Pizza\"]}"
  echo ""
done
```

```powershell
# Windows PowerShell
1..10 | ForEach-Object {
  $body = @{
    customerId = "CUST-$_"
    restaurantId = "REST-1"
    items = @("Pizza")
  } | ConvertTo-Json
  
  Invoke-RestMethod -Uri "http://localhost:8080/api/orders" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body
}
```

## Service Gateway Tests

### List registered services
```bash
curl http://localhost:4000/services
```

### Direct service-to-service call
```bash
curl http://localhost:4000/restaurant-service/restaurants/REST-1
```

## Expected Results

- Each request should be handled by different service instances (round-robin)
- Response JSON will include `"instance"` field showing which instance processed the request
- Health checks should show all service instances as healthy
- Load should be distributed evenly across all instances
