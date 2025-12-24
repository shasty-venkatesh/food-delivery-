# Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                            FRONTEND                                  │
│                      (Web/Mobile Application)                        │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                             │ HTTP Requests
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────────┐
│                         API GATEWAY                                  │
│                         (Port 8080)                                  │
│                                                                       │
│  ┌────────────────────────────────────────────────────────────┐    │
│  │           LOAD BALANCER (Round-Robin)                       │    │
│  │  - Health Checks                                            │    │
│  │  - Request Routing                                          │    │
│  │  - Instance Selection                                       │    │
│  └────────────────────────────────────────────────────────────┘    │
└──────┬────────────────────────────────────────────────┬─────────────┘
       │                                                 │
       │                                                 │
       ▼                                                 ▼
┌──────────────────────────────┐         ┌──────────────────────────────┐
│   ORDER SERVICE (Node.js)    │         │ RESTAURANT SERVICE (Python)  │
│                              │         │                              │
│  ┌────────────────────────┐ │         │  ┌────────────────────────┐ │
│  │  Instance 1 (Port 3001) │◄┼─────────┼─►│  Instance 1 (Port 3002) │ │
│  └────────────────────────┘ │         │  └────────────────────────┘ │
│                              │         │                              │
│  ┌────────────────────────┐ │         │  ┌────────────────────────┐ │
│  │  Instance 2 (Port 3001) │◄┼─────────┼─►│  Instance 2 (Port 3002) │ │
│  └────────────────────────┘ │         │  └────────────────────────┘ │
│                              │         │                              │
│  ┌────────────────────────┐ │         └──────────────────────────────┘
│  │  Instance 3 (Port 3001) │ │
│  └────────────────────────┘ │                      ▲
│                              │                      │
└──────────────┬───────────────┘                      │
               │                                      │
               │    Inter-Service Communication       │
               │                                      │
               └──────────────────┬───────────────────┘
                                  │
                                  ▼
                    ┌──────────────────────────────┐
                    │    SERVICE GATEWAY           │
                    │      (Port 4000)             │
                    │                              │
                    │  ┌────────────────────────┐ │
                    │  │   Service Registry     │ │
                    │  │   - order-service      │ │
                    │  │   - restaurant-service │ │
                    │  └────────────────────────┘ │
                    │                              │
                    │  ┌────────────────────────┐ │
                    │  │  Load Balancer         │ │
                    │  │  (Round-Robin)         │ │
                    │  └────────────────────────┘ │
                    └──────────────────────────────┘


COMMUNICATION FLOW:
═══════════════════

1. FRONTEND ➜ API GATEWAY
   - All frontend requests go through API Gateway
   - API Gateway applies load balancing

2. API GATEWAY ➜ BACKEND SERVICES
   - Distributes requests across service instances
   - Round-robin algorithm ensures even distribution

3. BACKEND SERVICE ➜ SERVICE GATEWAY ➜ OTHER BACKEND SERVICE
   - Order Service validates restaurant via Service Gateway
   - Service Gateway routes to Restaurant Service instances
   - Load balanced inter-service communication


LOAD BALANCING STRATEGY:
═════════════════════════

API Gateway (Frontend Traffic):
  Order Service: 3 instances (1 → 2 → 3 → 1 ...)
  Restaurant Service: 2 instances (1 → 2 → 1 ...)

Service Gateway (Backend Traffic):
  All Services: Round-robin across available instances


KEY FEATURES:
═════════════

✓ Multi-language backend (Node.js + Python)
✓ Horizontal scaling (multiple instances)
✓ Round-robin load balancing
✓ Separate gateways (frontend vs backend)
✓ Service discovery and registry
✓ Health monitoring
✓ Fault tolerance
```
