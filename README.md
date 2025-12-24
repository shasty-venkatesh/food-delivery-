# Food Delivery Application - High Level Design

## Architecture Overview

This is a microservices-based food delivery application with load balancing and inter-service communication capabilities.

### Components

1. **API Gateway** (Port 8080)
   - Handles all frontend requests
   - Implements round-robin load balancing
   - Routes requests to backend services
   - Health check monitoring

2. **Service Gateway** (Port 4000)
   - Enables inter-service communication
   - Service registry and discovery
   - Load balancing for backend-to-backend calls
   - Dynamic service registration/deregistration

3. **Order Service** (Node.js) - 3 instances
   - Manages order creation and tracking
   - Communicates with Restaurant Service via Service Gateway
   - Instances: order-service-1, order-service-2, order-service-3

4. **Restaurant Service** (Python) - 2 instances
   - Manages restaurant data and menus
   - Instances: restaurant-service-1, restaurant-service-2

## Load Balancing

### API Gateway Load Balancing
- **Algorithm**: Round-robin
- **Targets**: Order Service (3 instances), Restaurant Service (2 instances)
- **Health Checks**: Automatic health monitoring of backend services

### Service Gateway Load Balancing
- **Algorithm**: Round-robin
- **Purpose**: Inter-service communication
- **Dynamic Registration**: Services can register/deregister at runtime

## Architecture Diagram

```
Frontend
   |
   v
API Gateway (Port 8080) - Load Balancer
   |
   +---> Order Service 1 (Node.js) ---+
   |                                  |
   +---> Order Service 2 (Node.js) ---+---> Service Gateway (Port 4000)
   |                                  |            |
   +---> Order Service 3 (Node.js) ---+            |
   |                                               v
   +---> Restaurant Service 1 (Python) <-----------+
   |                                               |
   +---> Restaurant Service 2 (Python) <-----------+
```

## Running the Application

### Prerequisites
- Docker
- Docker Compose

### Start All Services
```bash
docker-compose up --build
```

### Stop All Services
```bash
docker-compose down
```

## API Endpoints

### Frontend API (via API Gateway - Port 8080)

#### Orders
- `GET /api/orders` - Get all orders
- `POST /api/orders` - Create new order
  ```json
  {
    "customerId": "CUST-123",
    "restaurantId": "REST-1",
    "items": ["Pizza", "Pasta"]
  }
  ```
- `GET /api/orders/:orderId` - Get specific order
- `PATCH /api/orders/:orderId/status` - Update order status
  ```json
  {
    "status": "delivered"
  }
  ```

#### Restaurants
- `GET /api/restaurants` - Get all restaurants
- `GET /api/restaurants/:restaurantId` - Get specific restaurant
- `POST /api/restaurants` - Create new restaurant
- `GET /api/restaurants/:restaurantId/menu` - Get restaurant menu

### Service Gateway (Port 4000)
- `GET /health` - Health check
- `GET /services` - List registered services
- `POST /register` - Register new service instance
- `POST /deregister` - Remove service instance
- `/:serviceName/*` - Proxy requests to service

## Testing Load Balancing

### Test API Gateway Load Balancing
```bash
# Create multiple orders and observe which instance handles each request
curl -X POST http://localhost:8080/api/orders \
  -H "Content-Type: application/json" \
  -d '{"customerId": "CUST-1", "restaurantId": "REST-1", "items": ["Pizza"]}'
```

### Check Health Status
```bash
# API Gateway health
curl http://localhost:8080/health

# Service Gateway health
curl http://localhost:4000/health
```

## Key Features

1. **Multi-Language Support**: Node.js and Python services
2. **Horizontal Scalability**: Multiple instances per service
3. **Load Balancing**: Round-robin distribution
4. **Service Discovery**: Dynamic service registry
5. **Health Monitoring**: Automatic health checks
6. **Inter-Service Communication**: Dedicated gateway for backend services
7. **Fault Tolerance**: Automatic failover to healthy instances

## Design Decisions

- **Round-Robin Load Balancing**: Simple and fair distribution
- **Separate Gateways**: API Gateway for frontend, Service Gateway for backend
- **Stateless Services**: Easy horizontal scaling
- **Docker Compose**: Simple orchestration for development
- **In-Memory Storage**: HLD - replace with database in production
