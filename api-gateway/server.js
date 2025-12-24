const express = require('express');
const axios = require('axios');
const bodyParser = require('body-parser');

const app = express();
const PORT = process.env.PORT || 8080;

// Enable CORS for web dashboard
app.use((req, res, next) => {
  res.header('Access-Control-Allow-Origin', '*');
  res.header('Access-Control-Allow-Methods', 'GET, POST, PATCH, DELETE, OPTIONS');
  res.header('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  if (req.method === 'OPTIONS') {
    return res.sendStatus(200);
  }
  next();
});

app.use(bodyParser.json());

// Load balancer configuration
class LoadBalancer {
  constructor(serviceName, instances) {
    this.serviceName = serviceName;
    this.instances = instances;
    this.currentIndex = 0;
  }

  // Round-robin load balancing
  getNextInstance() {
    const instance = this.instances[this.currentIndex];
    this.currentIndex = (this.currentIndex + 1) % this.instances.length;
    return instance;
  }

  async healthCheck() {
    const healthPromises = this.instances.map(async (instance) => {
      try {
        const response = await axios.get(`${instance}/health`, { timeout: 2000 });
        return { instance, healthy: response.status === 200 };
      } catch (error) {
        return { instance, healthy: false };
      }
    });
    
    return Promise.all(healthPromises);
  }
}

// Define backend service instances
const orderServiceLB = new LoadBalancer('order-service', [
  'http://localhost:3001',
  'http://localhost:3004',
  'http://localhost:3005'
]);

const restaurantServiceLB = new LoadBalancer('restaurant-service', [
  'http://localhost:3002',
  'http://localhost:3003'
]);

// Middleware for request logging
app.use((req, res, next) => {
  console.log(`[API Gateway] ${req.method} ${req.path} - ${new Date().toISOString()}`);
  next();
});

// Health check endpoint
app.get('/health', async (req, res) => {
  const orderHealth = await orderServiceLB.healthCheck();
  const restaurantHealth = await restaurantServiceLB.healthCheck();
  
  res.json({
    status: 'healthy',
    gateway: 'api-gateway',
    services: {
      orderService: orderHealth,
      restaurantService: restaurantHealth
    }
  });
});

// Proxy function with load balancing
async function proxyRequest(loadBalancer, path, method, data = null) {
  const instance = loadBalancer.getNextInstance();
  const url = `${instance}${path}`;
  
  console.log(`[Load Balancer] Routing to: ${url}`);
  
  try {
    const config = {
      method,
      url,
      timeout: 5000
    };
    
    if (data) {
      config.data = data;
    }
    
    const response = await axios(config);
    return response.data;
  } catch (error) {
    throw new Error(`Service error: ${error.message}`);
  }
}

// ===== Order Service Routes =====

// Get all orders
app.get('/api/orders', async (req, res) => {
  try {
    const data = await proxyRequest(orderServiceLB, '/orders', 'GET');
    res.json(data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Create order
app.post('/api/orders', async (req, res) => {
  try {
    const data = await proxyRequest(orderServiceLB, '/orders', 'POST', req.body);
    res.status(201).json(data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get order by ID
app.get('/api/orders/:orderId', async (req, res) => {
  try {
    const data = await proxyRequest(orderServiceLB, `/orders/${req.params.orderId}`, 'GET');
    res.json(data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Update order status
app.patch('/api/orders/:orderId/status', async (req, res) => {
  try {
    const data = await proxyRequest(
      orderServiceLB, 
      `/orders/${req.params.orderId}/status`, 
      'PATCH', 
      req.body
    );
    res.json(data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ===== Restaurant Service Routes =====

// Get all restaurants
app.get('/api/restaurants', async (req, res) => {
  try {
    const data = await proxyRequest(restaurantServiceLB, '/restaurants', 'GET');
    res.json(data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get restaurant by ID
app.get('/api/restaurants/:restaurantId', async (req, res) => {
  try {
    const data = await proxyRequest(
      restaurantServiceLB, 
      `/restaurants/${req.params.restaurantId}`, 
      'GET'
    );
    res.json(data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Create restaurant
app.post('/api/restaurants', async (req, res) => {
  try {
    const data = await proxyRequest(restaurantServiceLB, '/restaurants', 'POST', req.body);
    res.status(201).json(data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get restaurant menu
app.get('/api/restaurants/:restaurantId/menu', async (req, res) => {
  try {
    const data = await proxyRequest(
      restaurantServiceLB, 
      `/restaurants/${req.params.restaurantId}/menu`, 
      'GET'
    );
    res.json(data);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Error handling
app.use((err, req, res, next) => {
  console.error('Gateway Error:', err);
  res.status(500).json({ error: 'Internal gateway error' });
});

app.listen(PORT, () => {
  console.log(`API Gateway running on port ${PORT}`);
  console.log(`Frontend should connect to: http://localhost:${PORT}`);
});
