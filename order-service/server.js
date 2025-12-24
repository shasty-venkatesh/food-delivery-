const express = require('express');
const axios = require('axios');
const bodyParser = require('body-parser');

const app = express();
const PORT = process.env.PORT || 3001;
const INSTANCE_ID = process.env.INSTANCE_ID || 'order-1';
const SERVICE_GATEWAY = process.env.SERVICE_GATEWAY || 'http://service-gateway:4000';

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

// In-memory order storage (HLD - use DB in production)
const orders = new Map();

// Health check endpoint for load balancer
app.get('/health', (req, res) => {
  res.json({ 
    status: 'healthy', 
    service: 'order-service',
    instance: INSTANCE_ID 
  });
});

// Get all orders
app.get('/orders', (req, res) => {
  res.json({ 
    orders: Array.from(orders.values()),
    instance: INSTANCE_ID 
  });
});

// Create new order
app.post('/orders', async (req, res) => {
  try {
    const { customerId, restaurantId, items } = req.body;
    
    // Validate restaurant via service gateway
    const restaurantResponse = await axios.get(
      `${SERVICE_GATEWAY}/restaurant-service/restaurants/${restaurantId}`
    );
    
    if (!restaurantResponse.data.restaurant) {
      return res.status(404).json({ error: 'Restaurant not found' });
    }
    
    const orderId = `ORD-${Date.now()}`;
    const order = {
      id: orderId,
      customerId,
      restaurantId,
      items,
      status: 'pending',
      createdAt: new Date().toISOString(),
      processedBy: INSTANCE_ID
    };
    
    orders.set(orderId, order);
    
    res.status(201).json({ 
      order,
      message: 'Order created successfully' 
    });
  } catch (error) {
    res.status(500).json({ 
      error: 'Failed to create order',
      details: error.message 
    });
  }
});

// Get order by ID
app.get('/orders/:orderId', (req, res) => {
  const order = orders.get(req.params.orderId);
  
  if (!order) {
    return res.status(404).json({ error: 'Order not found' });
  }
  
  res.json({ order, instance: INSTANCE_ID });
});

// Update order status
app.patch('/orders/:orderId/status', (req, res) => {
  const order = orders.get(req.params.orderId);
  
  if (!order) {
    return res.status(404).json({ error: 'Order not found' });
  }
  
  order.status = req.body.status;
  order.updatedAt = new Date().toISOString();
  
  res.json({ 
    order,
    instance: INSTANCE_ID 
  });
});

app.listen(PORT, () => {
  console.log(`Order Service [${INSTANCE_ID}] running on port ${PORT}`);
});
