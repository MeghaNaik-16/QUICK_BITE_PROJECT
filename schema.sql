-- ============================================================================
-- QuickBite - Online Food Ordering and Database Management System
-- Database Schema Script (schema.sql)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS quickbite_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE quickbite_db;

-- Drop existing views and tables in dependency order for clean re-runs
DROP VIEW IF EXISTS vw_restaurant_sales;
DROP VIEW IF EXISTS vw_available_menu;
DROP VIEW IF EXISTS vw_order_summary;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS menu_items;
DROP TABLE IF EXISTS restaurants;
DROP TABLE IF EXISTS users;

-- ============================================================================
-- Table 1: users
-- Stores customers and administrators
-- ============================================================================
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    role ENUM('customer', 'admin') NOT NULL DEFAULT 'customer',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_user_name CHECK (CHAR_LENGTH(TRIM(name)) >= 2)
);

-- ============================================================================
-- Table 2: restaurants
-- Stores partner restaurant details
-- ============================================================================
CREATE TABLE restaurants (
    restaurant_id INT PRIMARY KEY AUTO_INCREMENT,
    restaurant_name VARCHAR(150) NOT NULL,
    description TEXT,
    address VARCHAR(255) NOT NULL,
    cuisine VARCHAR(100) NOT NULL,
    image_url VARCHAR(500) DEFAULT '/images/restaurant-default.svg',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_restaurant_name CHECK (CHAR_LENGTH(TRIM(restaurant_name)) >= 2)
);

-- ============================================================================
-- Table 3: menu_items
-- Stores food items belonging to restaurants
-- ============================================================================
CREATE TABLE menu_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    restaurant_id INT NOT NULL,
    item_name VARCHAR(150) NOT NULL,
    category VARCHAR(80) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    food_type VARCHAR(20) NOT NULL DEFAULT 'Veg',
    image_url VARCHAR(500) DEFAULT '/images/food-default.svg',
    availability BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_menu_restaurant
        FOREIGN KEY (restaurant_id)
        REFERENCES restaurants(restaurant_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT chk_item_price CHECK (price > 0),
    CONSTRAINT chk_food_type CHECK (food_type IN ('Veg', 'Non-Veg'))
);

-- ============================================================================
-- Table 4: orders
-- Stores customer order headers
-- ============================================================================
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10, 2) NOT NULL,
    order_status VARCHAR(30) NOT NULL DEFAULT 'Pending',
    payment_method VARCHAR(50) NOT NULL DEFAULT 'Cash on Delivery',
    delivery_address VARCHAR(255) NOT NULL DEFAULT 'Pickup / Default Address',
    CONSTRAINT fk_order_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_total_amount CHECK (total_amount >= 0),
    CONSTRAINT chk_order_status CHECK (
        order_status IN ('Pending', 'Preparing', 'Out for Delivery', 'Delivered', 'Cancelled')
    )
);

-- ============================================================================
-- Table 5: order_items
-- Stores individual food items within each order
-- ============================================================================
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    item_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_menu
        FOREIGN KEY (item_id)
        REFERENCES menu_items(item_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_quantity CHECK (quantity > 0),
    CONSTRAINT chk_unit_price CHECK (unit_price > 0),
    CONSTRAINT chk_subtotal CHECK (subtotal > 0)
);

-- ============================================================================
-- Indexes for query optimization (Demonstrates CREATE INDEX)
-- ============================================================================
CREATE INDEX idx_menu_restaurant ON menu_items(restaurant_id);
CREATE INDEX idx_menu_price_avail ON menu_items(availability, price);
CREATE INDEX idx_menu_category ON menu_items(category);
CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_orders_status ON orders(order_status);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_item ON order_items(item_id);

-- ============================================================================
-- Views for reporting and simplified querying (Demonstrates CREATE VIEW)
-- ============================================================================
CREATE VIEW vw_available_menu AS
SELECT
    m.item_id,
    m.item_name,
    m.category,
    m.description,
    m.price,
    m.food_type,
    m.image_url,
    r.restaurant_id,
    r.restaurant_name,
    r.cuisine
FROM menu_items m
INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
WHERE m.availability = TRUE AND r.is_active = TRUE;

CREATE VIEW vw_order_summary AS
SELECT
    o.order_id,
    o.order_date,
    o.total_amount,
    o.order_status,
    o.payment_method,
    o.delivery_address,
    u.user_id,
    u.name AS customer_name,
    u.email AS customer_email,
    u.phone AS customer_phone
FROM orders o
INNER JOIN users u ON o.user_id = u.user_id;

CREATE VIEW vw_restaurant_sales AS
SELECT
    r.restaurant_id,
    r.restaurant_name,
    r.cuisine,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COALESCE(SUM(CASE WHEN o.order_id IS NOT NULL THEN oi.quantity ELSE 0 END), 0) AS total_items_sold,
    COALESCE(SUM(CASE WHEN o.order_id IS NOT NULL THEN oi.subtotal ELSE 0 END), 0.00) AS total_revenue
FROM restaurants r
LEFT JOIN menu_items m ON r.restaurant_id = m.restaurant_id
LEFT JOIN order_items oi ON m.item_id = oi.item_id
LEFT JOIN orders o ON oi.order_id = o.order_id AND o.order_status <> 'Cancelled'
GROUP BY r.restaurant_id, r.restaurant_name, r.cuisine;
