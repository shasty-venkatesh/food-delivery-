const express = require('express');
const axios = require('axios');
const bodyParser = require('body-parser');

const app = express();
const PORT = process.env.PORT || 4000;

// Enable CORS
app.use((req, res, next) => {
  res.header('Access-Control-Allow-Origin', '*');
  res.header('Access-Control-Allow-Methods', 'GET, POST, PATCH, DELETE, OPTIONS');
  res.header('Access-Control-Allow-Headers', 'Content-Type');
  if (req.method === 'OPTIONS') {
    return res.sendStatus(200);
  }
  next();
});

app.use(bodyParser.json());

// Service registry for inter-service communication
const serviceRegistry = {
  'order-service': [
    'http://localhost:3001',
    'http://localhost:3004',
    'http://localhost:3005'
  ],
  'restaurant-service': [
    'http://localhost:3002',
    'http://localhost:3003'
  ]
};

// Round-robin load balancing for services
const serviceIndexes = {
  'order-service': 0,
  'restaurant-service': 0
};

// Get next service instance using round-robin
function getServiceInstance(serviceName) {
  const instances = serviceRegistry[serviceName];
  if (!instances || instances.length === 0) {
    throw new Error(`Service ${serviceName} not found`);
  }
  
  const index = serviceIndexes[serviceName];
  const instance = instances[index];
  serviceIndexes[serviceName] = (index + 1) % instances.length;
  
  return instance;
}

// Middleware for logging
app.use((req, res, next) => {
  console.log(`[Service Gateway] ${req.method} ${req.path} - ${new Date().toISOString()}`);
  next();
});

// Health check
app.get('/health', (req, res) => {
  res.json({
    status: 'healthy',
    gateway: 'service-gateway',
    registeredServices: Object.keys(serviceRegistry)
  });
});

// Generic proxy route for inter-service communication
// Pattern: /service-name/path
app.all('/:serviceName/*', async (req, res) => {
  const { serviceName } = req.params;
  const path = req.params[0];
  
  try {
    const serviceInstance = getServiceInstance(serviceName);
    const url = `${serviceInstance}/${path}`;
    
    console.log(`[Service Gateway] Routing ${serviceName} request to: ${url}`);
    
    const config = {
      method: req.method,
      url,
      timeout: 5000,
      headers: {
        'X-Forwarded-By': 'service-gateway',
        'X-Original-Service': serviceName
      }
    };
    
    if (req.body && Object.keys(req.body).length > 0) {
      config.data = req.body;
    }
    
    if (req.query && Object.keys(req.query).length > 0) {
      config.params = req.query;
    }
    
    const response = await axios(config);
    res.status(response.status).json(response.data);
    
  } catch (error) {
    console.error(`[Service Gateway] Error routing to ${serviceName}:`, error.message);
    
    if (error.response) {
      res.status(error.response.status).json(error.response.data);
    } else {
      res.status(503).json({
        error: 'Service unavailable',
        service: serviceName,
        details: error.message
      });
    }
  }
});

// Service discovery endpoint
app.get('/services', (req, res) => {
  res.json({
    services: serviceRegistry,
    message: 'Available services for inter-service communication'
  });
});

// Register new service instance
app.post('/register', (req, res) => {
  const { serviceName, instanceUrl } = req.body;
  
  if (!serviceName || !instanceUrl) {
    return res.status(400).json({ error: 'serviceName and instanceUrl required' });
  }
  
  if (!serviceRegistry[serviceName]) {
    serviceRegistry[serviceName] = [];
    serviceIndexes[serviceName] = 0;
  }
  
  if (!serviceRegistry[serviceName].includes(instanceUrl)) {
    serviceRegistry[serviceName].push(instanceUrl);
  }
  
  res.json({
    message: 'Service registered successfully',
    service: serviceName,
    instances: serviceRegistry[serviceName]
  });
});

// Deregister service instance
app.post('/deregister', (req, res) => {
  const { serviceName, instanceUrl } = req.body;
  
  if (!serviceName || !instanceUrl) {
    return res.status(400).json({ error: 'serviceName and instanceUrl required' });
  }
  
  if (serviceRegistry[serviceName]) {
    serviceRegistry[serviceName] = serviceRegistry[serviceName].filter(
      url => url !== instanceUrl
    );
  }
  
  res.json({
    message: 'Service deregistered successfully',
    service: serviceName,
    remainingInstances: serviceRegistry[serviceName] || []
  });
});

app.listen(PORT, () => {
  console.log(`Service Gateway running on port ${PORT}`);
  console.log('Registered services:', Object.keys(serviceRegistry));
});
