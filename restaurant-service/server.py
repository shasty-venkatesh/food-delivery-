from flask import Flask, request, jsonify
import os
from datetime import datetime
from flask_cors import CORS

app = Flask(__name__)
CORS(app)  # Enable CORS for all routes
PORT = int(os.getenv('PORT', 3002))
INSTANCE_ID = os.getenv('INSTANCE_ID', 'restaurant-1')

# In-memory restaurant storage (HLD - use DB in production)
restaurants = {
    'REST-1': {
        'id': 'REST-1',
        'name': 'Pizza Palace',
        'cuisine': 'Italian',
        'rating': 4.5,
        'menu': ['Margherita Pizza', 'Pepperoni Pizza', 'Pasta']
    },
    'REST-2': {
        'id': 'REST-2',
        'name': 'Burger Hub',
        'cuisine': 'American',
        'rating': 4.2,
        'menu': ['Classic Burger', 'Cheese Burger', 'Fries']
    }
}

# Health check endpoint for load balancer
@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({
        'status': 'healthy',
        'service': 'restaurant-service',
        'instance': INSTANCE_ID
    })

# Get all restaurants
@app.route('/restaurants', methods=['GET'])
def get_restaurants():
    return jsonify({
        'restaurants': list(restaurants.values()),
        'instance': INSTANCE_ID
    })

# Get restaurant by ID
@app.route('/restaurants/<restaurant_id>', methods=['GET'])
def get_restaurant(restaurant_id):
    restaurant = restaurants.get(restaurant_id)
    
    if not restaurant:
        return jsonify({'error': 'Restaurant not found'}), 404
    
    return jsonify({
        'restaurant': restaurant,
        'instance': INSTANCE_ID
    })

# Create new restaurant
@app.route('/restaurants', methods=['POST'])
def create_restaurant():
    data = request.get_json()
    
    restaurant_id = f"REST-{len(restaurants) + 1}"
    restaurant = {
        'id': restaurant_id,
        'name': data.get('name'),
        'cuisine': data.get('cuisine'),
        'rating': data.get('rating', 0.0),
        'menu': data.get('menu', []),
        'createdAt': datetime.now().isoformat(),
        'processedBy': INSTANCE_ID
    }
    
    restaurants[restaurant_id] = restaurant
    
    return jsonify({
        'restaurant': restaurant,
        'message': 'Restaurant created successfully'
    }), 201

# Update restaurant
@app.route('/restaurants/<restaurant_id>', methods=['PATCH'])
def update_restaurant(restaurant_id):
    restaurant = restaurants.get(restaurant_id)
    
    if not restaurant:
        return jsonify({'error': 'Restaurant not found'}), 404
    
    data = request.get_json()
    restaurant.update(data)
    restaurant['updatedAt'] = datetime.now().isoformat()
    
    return jsonify({
        'restaurant': restaurant,
        'instance': INSTANCE_ID
    })

# Get restaurant menu
@app.route('/restaurants/<restaurant_id>/menu', methods=['GET'])
def get_menu(restaurant_id):
    restaurant = restaurants.get(restaurant_id)
    
    if not restaurant:
        return jsonify({'error': 'Restaurant not found'}), 404
    
    return jsonify({
        'menu': restaurant.get('menu', []),
        'restaurantId': restaurant_id,
        'instance': INSTANCE_ID
    })

if __name__ == '__main__':
    print(f"Restaurant Service [{INSTANCE_ID}] running on port {PORT}")
    app.run(host='0.0.0.0', port=PORT, debug=False)
