-- ============================================================================
-- QuickBite - Online Food Ordering and Database Management System
-- SQL Queries Demonstrating Core DBMS Concepts (queries.sql)
-- ============================================================================

USE quickbite_db;

-- ============================================================================
-- 1. CREATE DATABASE & CREATE TABLE (DDL Reference)
-- ============================================================================
-- CREATE DATABASE IF NOT EXISTS quickbite_db;
-- CREATE TABLE example (see schema.sql for all 5 tables with PK, FK, CHECK, UNIQUE):
-- CREATE TABLE IF NOT EXISTS demo_feedback (
--     feedback_id INT PRIMARY KEY AUTO_INCREMENT,
--     user_id INT NOT NULL,
--     rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
--     FOREIGN KEY (user_id) REFERENCES users(user_id)
-- );

-- ============================================================================
-- 2. SELECT: Display all active restaurants
-- ============================================================================
SELECT
    restaurant_id,
    restaurant_name,
    cuisine,
    address,
    is_active
FROM restaurants
WHERE is_active = TRUE
ORDER BY restaurant_name ASC;

-- ============================================================================
-- 3. INNER JOIN + WHERE + ORDER BY: Display all available food items with restaurant names
-- ============================================================================
SELECT
    m.item_id,
    m.item_name,
    r.restaurant_name,
    m.category,
    m.food_type,
    m.price
FROM menu_items m
INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
WHERE m.availability = TRUE AND r.is_active = TRUE
ORDER BY r.restaurant_name ASC, m.price ASC;

-- ============================================================================
-- 4. Smart Budget Meal Finder (WHERE + ORDER BY + INNER JOIN)
-- Find all available food items within a ₹150 budget, sorted lowest price first
-- ============================================================================
SELECT
    m.item_id,
    m.item_name,
    r.restaurant_name,
    m.category,
    m.food_type,
    m.price
FROM menu_items m
INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
WHERE m.availability = TRUE
  AND r.is_active = TRUE
  AND m.price <= 150.00
ORDER BY m.price ASC, m.item_name ASC;

-- ============================================================================
-- 5. Subquery: Find the most expensive food item(s)
-- ============================================================================
SELECT
    m.item_id,
    m.item_name,
    r.restaurant_name,
    m.price
FROM menu_items m
INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
WHERE m.price = (
    SELECT MAX(price) FROM menu_items
);

-- ============================================================================
-- 6. INNER JOIN + WHERE + ORDER BY: Display customer order history (for user_id = 2)
-- ============================================================================
SELECT
    o.order_id,
    o.order_date,
    o.order_status,
    o.payment_method,
    o.total_amount,
    m.item_name,
    oi.quantity,
    oi.unit_price,
    oi.subtotal
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN menu_items m ON oi.item_id = m.item_id
WHERE o.user_id = 2
ORDER BY o.order_date DESC;

-- ============================================================================
-- 7. INNER JOIN: Display all orders with customer names
-- ============================================================================
SELECT
    o.order_id,
    u.name AS customer_name,
    u.phone,
    o.order_date,
    o.total_amount,
    o.order_status,
    o.payment_method
FROM orders o
INNER JOIN users u ON o.user_id = u.user_id
ORDER BY o.order_date DESC;

-- ============================================================================
-- 8. LEFT JOIN + GROUP BY + COUNT: Calculate total orders per restaurant
-- ============================================================================
SELECT
    r.restaurant_id,
    r.restaurant_name,
    COUNT(DISTINCT oi.order_id) AS total_orders
FROM restaurants r
LEFT JOIN menu_items m ON r.restaurant_id = m.restaurant_id
LEFT JOIN order_items oi ON m.item_id = oi.item_id
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY total_orders DESC;

-- ============================================================================
-- 9. GROUP BY + SUM + ORDER BY: Find the most ordered food items
-- ============================================================================
SELECT
    m.item_id,
    m.item_name,
    r.restaurant_name,
    SUM(oi.quantity) AS total_quantity_ordered,
    SUM(oi.subtotal) AS item_revenue
FROM order_items oi
INNER JOIN menu_items m ON oi.item_id = m.item_id
INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY m.item_id, m.item_name, r.restaurant_name
ORDER BY total_quantity_ordered DESC
LIMIT 5;

-- ============================================================================
-- 10. COUNT, SUM, AVG: Calculate total orders, total revenue, and average order value
-- ============================================================================
SELECT
    COUNT(order_id) AS total_valid_orders,
    COALESCE(SUM(total_amount), 0.00) AS total_revenue,
    COALESCE(ROUND(AVG(total_amount), 2), 0.00) AS average_order_value
FROM orders
WHERE order_status <> 'Cancelled';

-- ============================================================================
-- 11. LEFT JOIN + WHERE IS NULL: Find customers who have not placed any orders
-- ============================================================================
SELECT
    u.user_id,
    u.name,
    u.email,
    u.phone
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id
WHERE u.role = 'customer'
  AND o.order_id IS NULL;

-- ============================================================================
-- 12. WHERE + GROUP BY + COUNT: Display orders grouped by status
-- ============================================================================
SELECT
    order_status,
    COUNT(order_id) AS order_count,
    SUM(total_amount) AS status_revenue
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

-- ============================================================================
-- 13. Subquery: Find the highest-value order(s) with customer name
-- ============================================================================
SELECT
    o.order_id,
    u.name AS customer_name,
    o.total_amount,
    o.order_status,
    o.order_date
FROM orders o
INNER JOIN users u ON o.user_id = u.user_id
WHERE o.total_amount = (
    SELECT MAX(total_amount) FROM orders
);

-- ============================================================================
-- 14. GROUP BY + HAVING: Restaurants whose total revenue exceeds ₹500
-- ============================================================================
SELECT
    r.restaurant_id,
    r.restaurant_name,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    SUM(oi.subtotal) AS total_sales
FROM restaurants r
INNER JOIN menu_items m ON r.restaurant_id = m.restaurant_id
INNER JOIN order_items oi ON m.item_id = oi.item_id
INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY r.restaurant_id, r.restaurant_name
HAVING SUM(oi.subtotal) > 500.00
ORDER BY total_sales DESC;

-- ============================================================================
-- 15. Subquery (IN / AVG): Food items priced above the overall average menu price
-- ============================================================================
SELECT
    m.item_id,
    m.item_name,
    r.restaurant_name,
    m.price
FROM menu_items m
INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
WHERE m.price > (
    SELECT AVG(price) FROM menu_items
)
ORDER BY m.price DESC;

-- ============================================================================
-- 16. Views: Querying pre-defined database views (from schema.sql)
-- ============================================================================
SELECT * FROM vw_available_menu WHERE price <= 200 ORDER BY price ASC;
SELECT * FROM vw_restaurant_sales ORDER BY total_revenue DESC;
SELECT * FROM vw_order_summary WHERE order_status = 'Pending';

-- ============================================================================
-- 17. Indexes: Inspecting indexes created on tables
-- ============================================================================
SHOW INDEX FROM menu_items;
SHOW INDEX FROM orders;

-- ============================================================================
-- 18. INSERT, UPDATE, DELETE & Transactions (COMMIT / ROLLBACK)
-- Demonstrates atomic order placement and rollback safety
-- ============================================================================

-- Example A: Successful Transaction with COMMIT
START TRANSACTION;

INSERT INTO orders (user_id, total_amount, order_status, payment_method, delivery_address)
VALUES (2, 340.00, 'Pending', 'Cash on Delivery', '42 MG Road, Bengaluru');

SET @new_order_id = LAST_INSERT_ID();

INSERT INTO order_items (order_id, item_id, quantity, unit_price, subtotal)
VALUES
    (@new_order_id, 1, 1, 240.00, 240.00),
    (@new_order_id, 3, 1, 100.00, 100.00);

UPDATE orders
SET order_status = 'Preparing'
WHERE order_id = @new_order_id;

COMMIT;

-- Clean up the demo order created above (Demonstrates DELETE)
DELETE FROM orders WHERE order_id = @new_order_id;

-- Example B: Transaction with ROLLBACK (e.g., if order validation fails)
START TRANSACTION;

INSERT INTO orders (user_id, total_amount, order_status, payment_method, delivery_address)
VALUES (3, 150.00, 'Pending', 'Cash on Delivery', '18 Anna Nagar, Chennai');

-- Suppose an item was unavailable or invalid; roll back the entire order
ROLLBACK;
