-- ============================================================================
-- QuickBite - Online Food Ordering and Database Management System
-- Sample Data Script (sample_data.sql)
-- ============================================================================
-- Default Demo Credentials:
--   Admin:    admin@quickbite.in   / Admin@123
--   Customer: aarav@example.com    / Customer@123 (same password for all 10 sample customers)
-- ============================================================================

USE quickbite_db;

-- Clear existing data in dependency order and reset auto-increment counters
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE order_items;
TRUNCATE TABLE orders;
TRUNCATE TABLE menu_items;
TRUNCATE TABLE restaurants;
TRUNCATE TABLE users;
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- 1. Insert 1 Administrator + 10 Customers
-- ============================================================================
INSERT INTO users (user_id, name, email, password, phone, role) VALUES
(1,  'QuickBite Admin', 'admin@quickbite.in',  '$2a$10$AMaqpxyMM1To3RjQoGPVZO495KkMW5dfOCJXd/ZXiTHY3LW1Ecyni', '9876500001', 'admin'),
(2,  'Aarav Sharma',    'aarav@example.com',   '$2a$10$Uw5Kj76diNUYxB2NhwifsORDzUaK5p9OMWSY4IkctbUfWDQKqu5eW', '9876543210', 'customer'),
(3,  'Diya Nair',       'diya@example.com',    '$2a$10$Uw5Kj76diNUYxB2NhwifsORDzUaK5p9OMWSY4IkctbUfWDQKqu5eW', '9876543211', 'customer'),
(4,  'Rohan Verma',     'rohan@example.com',   '$2a$10$Uw5Kj76diNUYxB2NhwifsORDzUaK5p9OMWSY4IkctbUfWDQKqu5eW', '9876543212', 'customer'),
(5,  'Sneha Reddy',     'sneha@example.com',   '$2a$10$Uw5Kj76diNUYxB2NhwifsORDzUaK5p9OMWSY4IkctbUfWDQKqu5eW', '9876543213', 'customer'),
(6,  'Karthik Iyer',    'karthik@example.com', '$2a$10$Uw5Kj76diNUYxB2NhwifsORDzUaK5p9OMWSY4IkctbUfWDQKqu5eW', '9876543214', 'customer'),
(7,  'Ananya Gupta',    'ananya@example.com',  '$2a$10$Uw5Kj76diNUYxB2NhwifsORDzUaK5p9OMWSY4IkctbUfWDQKqu5eW', '9876543215', 'customer'),
(8,  'Vikram Patel',    'vikram@example.com',  '$2a$10$Uw5Kj76diNUYxB2NhwifsORDzUaK5p9OMWSY4IkctbUfWDQKqu5eW', '9876543216', 'customer'),
(9,  'Meera Krishnan',  'meera@example.com',   '$2a$10$Uw5Kj76diNUYxB2NhwifsORDzUaK5p9OMWSY4IkctbUfWDQKqu5eW', '9876543217', 'customer'),
(10, 'Arjun Menon',     'arjun@example.com',   '$2a$10$Uw5Kj76diNUYxB2NhwifsORDzUaK5p9OMWSY4IkctbUfWDQKqu5eW', '9876543218', 'customer'),
(11, 'Pooja Deshmukh',  'pooja@example.com',   '$2a$10$Uw5Kj76diNUYxB2NhwifsORDzUaK5p9OMWSY4IkctbUfWDQKqu5eW', '9876543219', 'customer');

-- ============================================================================
-- 2. Insert 5 Indian Restaurants
-- ============================================================================
INSERT INTO restaurants (restaurant_id, restaurant_name, description, address, cuisine, image_url, is_active) VALUES
(1, 'Paradise Biryani', 'Authentic Hyderabadi dum biryanis, kebabs, and classic royal desserts slow-cooked in traditional handis.', '14 Banjara Hills Road, Hyderabad', 'Hyderabadi, Biryani', '/images/biryani.svg', TRUE),
(2, 'Spice Garden',     'Rich North Indian curries, freshly baked tandoori breads, and flavourful Indo-Chinese starters.', '88 100 Feet Road, Indiranagar, Bengaluru', 'North Indian, Mughlai', '/images/curry.svg', TRUE),
(3, 'Dosa Corner',      'Crispy golden dosas, fluffy idlis, hot vadas, and traditional South Indian filter coffee.', '23 4th Block, Jayanagar, Bengaluru', 'South Indian', '/images/dosa.svg', TRUE),
(4, 'The Pizza House',  'Hand-tossed stone-baked pizzas loaded with mozzarella, fresh toppings, and warm garlic breads.', '51 80 Feet Road, Koramangala, Bengaluru', 'Italian, Fast Food', '/images/pizza.svg', TRUE),
(5, 'Andhra Meals',     'Homestyle spicy Andhra thalis, fiery fry-piece biryanis, and authentic coastal specialties.', '19 Pondy Bazaar, T. Nagar, Chennai', 'Andhra, South Indian', '/images/meals.svg', TRUE);

-- ============================================================================
-- 3. Insert 25 Food Items (5 per restaurant, INR pricing)
-- ============================================================================
INSERT INTO menu_items (item_id, restaurant_id, item_name, category, description, price, food_type, image_url, availability) VALUES
-- Paradise Biryani (1-5)
(1,  1, 'Hyderabadi Chicken Dum Biryani', 'Biryani',      'Aromatic basmati rice layered with marinated chicken, saffron, and fried onions.', 240.00, 'Non-Veg', '/images/biryani.svg',  TRUE),
(2,  1, 'Veg Zafrani Biryani',            'Biryani',      'Fragrant saffron-infused vegetable biryani served with mirchi ka salan and raita.', 180.00, 'Veg',     '/images/biryani.svg',  TRUE),
(3,  1, 'Chicken 65 Starter',             'Starters',     'Crispy deep-fried spicy chicken bites tempered with curry leaves and green chillies.', 190.00, 'Non-Veg', '/images/starter.svg',  TRUE),
(4,  1, 'Double Ka Meetha',               'Desserts',     'Classic Hyderabadi bread pudding soaked in saffron milk and garnished with dry fruits.', 90.00,  'Veg',     '/images/dessert.svg',  TRUE),
(5,  1, 'Irani Masala Chai',              'Beverages',    'Rich slow-brewed cardamom milk tea served piping hot.', 60.00,  'Veg',     '/images/beverage.svg', TRUE),

-- Spice Garden (6-10)
(6,  2, 'Paneer Butter Masala',           'Main Course',  'Soft cottage cheese cubes simmered in velvety tomato-cashew butter gravy.', 210.00, 'Veg',     '/images/curry.svg',    TRUE),
(7,  2, 'Butter Chicken',                 'Main Course',  'Tandoori chicken tikka cooked in creamy spiced makhani sauce.', 260.00, 'Non-Veg', '/images/curry.svg',    TRUE),
(8,  2, 'Garlic Naan (2 Pcs)',            'Breads',       'Soft tandoor-baked flatbread brushed with roasted garlic and butter.', 80.00,  'Veg',     '/images/bread.svg',    TRUE),
(9,  2, 'Veg Manchurian Dry',             'Starters',     'Crispy vegetable dumplings tossed in tangy soy-garlic sauce.', 140.00, 'Veg',     '/images/starter.svg',  TRUE),
(10, 2, 'Mango Lassi',                    'Beverages',    'Thick chilled yogurt smoothie blended with sweet Alphonso mangoes.', 95.00,  'Veg',     '/images/beverage.svg', TRUE),

-- Dosa Corner (11-15)
(11, 3, 'Masala Dosa',                    'South Indian', 'Golden crisp rice crepe filled with spiced potato masala, coconut chutney, and sambar.', 95.00,  'Veg',     '/images/dosa.svg',     TRUE),
(12, 3, 'Ghee Roast Dosa',                'South Indian', 'Extra crispy paper dosa roasted in pure cow ghee.', 120.00, 'Veg',     '/images/dosa.svg',     TRUE),
(13, 3, 'Idli Vada Combo',                'South Indian', 'Two steamed fluffy idlis paired with one crispy medu vada and chutneys.', 75.00,  'Veg',     '/images/dosa.svg',     TRUE),
(14, 3, 'Onion Uttapam',                  'South Indian', 'Thick savoury pancake topped with caramelized onions, tomatoes, and coriander.', 110.00, 'Veg',     '/images/dosa.svg',     TRUE),
(15, 3, 'Filter Coffee',                  'Beverages',    'Authentic South Indian frothy decoction coffee.', 55.00,  'Veg',     '/images/beverage.svg', TRUE),

-- The Pizza House (16-20)
(16, 4, 'Margherita Cheese Pizza',        'Pizza',        'Classic 9-inch crust topped with tangy tomato sauce and 100% mozzarella.', 199.00, 'Veg',     '/images/pizza.svg',    TRUE),
(17, 4, 'Farmhouse Veg Pizza',            'Pizza',        'Loaded with crisp capsicum, sweet corn, mushrooms, onions, and olives.', 299.00, 'Veg',     '/images/pizza.svg',    TRUE),
(18, 4, 'Pepper Barbecue Chicken Pizza',  'Pizza',        'Smoky barbecue chicken chunks with red onions and extra cheese.', 349.00, 'Non-Veg', '/images/pizza.svg',    TRUE),
(19, 4, 'Cheesy Garlic Bread',            'Starters',     'Warm oven-baked garlic breadsticks topped with melted mozzarella and herbs.', 129.00, 'Veg',     '/images/bread.svg',    TRUE),
(20, 4, 'Choco Lava Cake',                'Desserts',     'Warm chocolate sponge cake with a rich molten fudge center.', 99.00,  'Veg',     '/images/dessert.svg',  TRUE),

-- Andhra Meals (21-25)
(21, 5, 'Traditional Andhra Veg Meals',   'Meals',        'Steamed rice, pappu, sambar, rasam, two curries, gongura pickle, papad, and curd.', 150.00, 'Veg',     '/images/meals.svg',    TRUE),
(22, 5, 'Andhra Chicken Fry Biryani',     'Biryani',      'Spicy Guntur chilli roasted chicken served over fragrant biryani rice.', 250.00, 'Non-Veg', '/images/biryani.svg',  TRUE),
(23, 5, 'Gongura Mutton Curry',           'Main Course',  'Tender mutton slow-cooked with tangy sorrel leaves and Andhra spices.', 320.00, 'Non-Veg', '/images/curry.svg',    TRUE),
(24, 5, 'Pesarattu Upma',                 'South Indian', 'Protein-rich green moong dosa stuffed with savoury rava upma and ginger chutney.', 100.00, 'Veg',     '/images/dosa.svg',     TRUE),
(25, 5, 'Sweet Pongal',                   'Desserts',     'Traditional jaggery and moong dal dessert roasted with cashews and cardamom.', 85.00,  'Veg',     '/images/dessert.svg',  TRUE);

-- ============================================================================
-- 4. Insert 16 Sample Orders (across users 2..9; users 10 & 11 have 0 orders)
-- ============================================================================
INSERT INTO orders (order_id, user_id, order_date, total_amount, order_status, payment_method, delivery_address) VALUES
(1,  2, DATE_SUB(NOW(), INTERVAL 10 DAY), 330.00, 'Delivered',        'Cash on Delivery', '12 MG Road, Indiranagar, Bengaluru'),
(2,  3, DATE_SUB(NOW(), INTERVAL 9 DAY),  300.00, 'Delivered',        'Cash on Delivery', '45 5th Main, Jayanagar, Bengaluru'),
(3,  4, DATE_SUB(NOW(), INTERVAL 8 DAY),  370.00, 'Delivered',        'Cash on Delivery', '78 Koramangala 4th Block, Bengaluru'),
(4,  5, DATE_SUB(NOW(), INTERVAL 1 DAY),  428.00, 'Out for Delivery', 'Cash on Delivery', '91 HSR Layout Sector 2, Bengaluru'),
(5,  6, DATE_SUB(NOW(), INTERVAL 4 HOUR), 385.00, 'Preparing',        'Cash on Delivery', '33 BTM Layout 2nd Stage, Bengaluru'),
(6,  7, DATE_SUB(NOW(), INTERVAL 1 HOUR), 350.00, 'Pending',          'Cash on Delivery', '17 Malleswaram 8th Cross, Bengaluru'),
(7,  8, DATE_SUB(NOW(), INTERVAL 7 DAY),  515.00, 'Delivered',        'Cash on Delivery', '64 Whitefield Main Road, Bengaluru'),
(8,  9, DATE_SUB(NOW(), INTERVAL 6 DAY),  315.00, 'Delivered',        'Cash on Delivery', '22 JP Nagar 3rd Phase, Bengaluru'),
(9,  2, DATE_SUB(NOW(), INTERVAL 3 HOUR), 397.00, 'Preparing',        'Cash on Delivery', '12 MG Road, Indiranagar, Bengaluru'),
(10, 3, DATE_SUB(NOW(), INTERVAL 5 DAY),  480.00, 'Delivered',        'Cash on Delivery', '45 5th Main, Jayanagar, Bengaluru'),
(11, 4, DATE_SUB(NOW(), INTERVAL 4 DAY),  349.00, 'Cancelled',        'Cash on Delivery', '78 Koramangala 4th Block, Bengaluru'),
(12, 5, DATE_SUB(NOW(), INTERVAL 3 DAY),  430.00, 'Delivered',        'Cash on Delivery', '91 HSR Layout Sector 2, Bengaluru'),
(13, 6, DATE_SUB(NOW(), INTERVAL 2 HOUR), 350.00, 'Pending',          'Cash on Delivery', '33 BTM Layout 2nd Stage, Bengaluru'),
(14, 7, DATE_SUB(NOW(), INTERVAL 5 HOUR), 470.00, 'Out for Delivery', 'Cash on Delivery', '17 Malleswaram 8th Cross, Bengaluru'),
(15, 8, DATE_SUB(NOW(), INTERVAL 2 DAY),  330.00, 'Delivered',        'Cash on Delivery', '64 Whitefield Main Road, Bengaluru'),
(16, 9, DATE_SUB(NOW(), INTERVAL 30 MINUTE), 448.00, 'Pending',       'Cash on Delivery', '22 JP Nagar 3rd Phase, Bengaluru');

-- ============================================================================
-- 5. Insert Order Items matching each Order's total_amount
-- ============================================================================
INSERT INTO order_items (order_id, item_id, quantity, unit_price, subtotal) VALUES
-- Order 1: 240 + 90 = 330
(1,  1,  1, 240.00, 240.00),
(1,  4,  1, 90.00,  90.00),
-- Order 2: 95*2 + 55*2 = 300
(2,  11, 2, 95.00,  190.00),
(2,  15, 2, 55.00,  110.00),
-- Order 3: 210 + 80*2 = 370
(3,  6,  1, 210.00, 210.00),
(3,  8,  2, 80.00,  160.00),
-- Order 4: 299 + 129 = 428
(4,  17, 1, 299.00, 299.00),
(4,  19, 1, 129.00, 129.00),
-- Order 5: 150*2 + 85 = 385
(5,  21, 2, 150.00, 300.00),
(5,  25, 1, 85.00,  85.00),
-- Order 6: 250 + 100 = 350
(6,  22, 1, 250.00, 250.00),
(6,  24, 1, 100.00, 100.00),
-- Order 7: 260 + 80*2 + 95 = 515
(7,  7,  1, 260.00, 260.00),
(7,  8,  2, 80.00,  160.00),
(7,  10, 1, 95.00,  95.00),
-- Order 8: 120*2 + 75 = 315
(8,  12, 2, 120.00, 240.00),
(8,  13, 1, 75.00,  75.00),
-- Order 9: 199 + 99*2 = 397
(9,  16, 1, 199.00, 199.00),
(9,  20, 2, 99.00,  198.00),
-- Order 10: 180*2 + 60*2 = 480
(10, 2,  2, 180.00, 360.00),
(10, 5,  2, 60.00,  120.00),
-- Order 11: 349 = 349
(11, 18, 1, 349.00, 349.00),
-- Order 12: 190 + 240 = 430
(12, 3,  1, 190.00, 190.00),
(12, 1,  1, 240.00, 240.00),
-- Order 13: 140 + 210 = 350
(13, 9,  1, 140.00, 140.00),
(13, 6,  1, 210.00, 210.00),
-- Order 14: 320 + 150 = 470
(14, 23, 1, 320.00, 320.00),
(14, 21, 1, 150.00, 150.00),
-- Order 15: 110*2 + 55*2 = 330
(15, 14, 2, 110.00, 220.00),
(15, 15, 2, 55.00,  110.00),
-- Order 16: 349 + 99 = 448
(16, 18, 1, 349.00, 349.00),
(16, 20, 1, 99.00,  99.00);
