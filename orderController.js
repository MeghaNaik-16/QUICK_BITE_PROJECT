const pool = require('../config/db');

const VALID_STATUSES = ['Pending', 'Preparing', 'Out for Delivery', 'Delivered', 'Cancelled'];

/**
 * Helper to attach nested order_items to a list of order rows.
 */
async function attachOrderItems(orders) {
  if (orders.length === 0) {
    return [];
  }

  const orderIds = orders.map((o) => o.order_id);
  const placeholders = orderIds.map(() => '?').join(', ');

  const [itemRows] = await pool.query(
    `SELECT
       oi.order_item_id,
       oi.order_id,
       oi.item_id,
       oi.quantity,
       oi.unit_price,
       oi.subtotal,
       m.item_name,
       m.image_url,
       m.food_type,
       r.restaurant_name
     FROM order_items oi
     INNER JOIN menu_items m ON oi.item_id = m.item_id
     INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
     WHERE oi.order_id IN (${placeholders})
     ORDER BY oi.order_item_id ASC`,
    orderIds
  );

  const itemsByOrder = {};
  for (const row of itemRows) {
    if (!itemsByOrder[row.order_id]) {
      itemsByOrder[row.order_id] = [];
    }
    itemsByOrder[row.order_id].push(row);
  }

  return orders.map((order) => ({
    ...order,
    items: itemsByOrder[order.order_id] || [],
  }));
}

/**
 * POST /api/orders
 * Places a new order inside a MySQL transaction (COMMIT on success, ROLLBACK on error).
 */
async function placeOrder(req, res, next) {
  const { items, delivery_address, payment_method } = req.body;

  if (!Array.isArray(items) || items.length === 0) {
    return res.status(400).json({ message: 'Your cart is empty. Add food items before placing an order.' });
  }

  if (!delivery_address || String(delivery_address).trim().length < 5) {
    return res.status(400).json({ message: 'Please provide a complete delivery address.' });
  }

  // Aggregate quantities by item_id to avoid duplicate lines for the same item
  const quantityMap = new Map();
  for (const entry of items) {
    const itemId = Number(entry.item_id);
    const qty = Number(entry.quantity);
    if (!Number.isInteger(itemId) || itemId <= 0 || !Number.isInteger(qty) || qty <= 0) {
      return res.status(400).json({ message: 'Each cart item must have a valid item ID and positive quantity.' });
    }
    quantityMap.set(itemId, (quantityMap.get(itemId) || 0) + qty);
  }

  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const itemIds = Array.from(quantityMap.keys());
    const placeholders = itemIds.map(() => '?').join(', ');

    const [menuRows] = await connection.query(
      `SELECT m.item_id, m.item_name, m.price, m.availability, r.is_active
       FROM menu_items m
       INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
       WHERE m.item_id IN (${placeholders})`,
      itemIds
    );

    if (menuRows.length !== itemIds.length) {
      await connection.rollback();
      connection.release();
      return res.status(400).json({ message: 'One or more items in your cart no longer exist.' });
    }

    let totalAmount = 0;
    const preparedItems = [];

    for (const menu of menuRows) {
      if (!menu.availability || !menu.is_active) {
        await connection.rollback();
        connection.release();
        return res.status(400).json({
          message: `"${menu.item_name}" is currently unavailable. Please remove it from your cart.`,
        });
      }

      const qty = quantityMap.get(menu.item_id);
      const unitPrice = Number(menu.price);
      const subtotal = Number((unitPrice * qty).toFixed(2));
      totalAmount = Number((totalAmount + subtotal).toFixed(2));

      preparedItems.push({
        item_id: menu.item_id,
        quantity: qty,
        unit_price: unitPrice,
        subtotal,
      });
    }

    const cleanAddress = String(delivery_address).trim();
    const cleanPayment = payment_method ? String(payment_method).trim() : 'Cash on Delivery';

    const [orderResult] = await connection.query(
      `INSERT INTO orders (user_id, total_amount, order_status, payment_method, delivery_address)
       VALUES (?, ?, 'Pending', ?, ?)`,
      [req.user.user_id, totalAmount, cleanPayment, cleanAddress]
    );

    const newOrderId = orderResult.insertId;

    for (const line of preparedItems) {
      await connection.query(
        `INSERT INTO order_items (order_id, item_id, quantity, unit_price, subtotal)
         VALUES (?, ?, ?, ?, ?)`,
        [newOrderId, line.item_id, line.quantity, line.unit_price, line.subtotal]
      );
    }

    await connection.commit();
    connection.release();

    const [createdOrders] = await pool.query(
      'SELECT * FROM orders WHERE order_id = ?',
      [newOrderId]
    );
    const enriched = await attachOrderItems(createdOrders);

    return res.status(201).json({
      message: 'Order placed successfully!',
      order: enriched[0],
    });
  } catch (err) {
    try {
      await connection.rollback();
    } catch (_) {
      // Ignore rollback errors if transaction had not started
    }
    connection.release();
    return next(err);
  }
}

/**
 * GET /api/orders/my-orders
 * Returns order history and live status for the authenticated customer.
 */
async function getMyOrders(req, res, next) {
  try {
    const [orders] = await pool.query(
      `SELECT
         order_id,
         user_id,
         order_date,
         total_amount,
         order_status,
         payment_method,
         delivery_address
       FROM orders
       WHERE user_id = ?
       ORDER BY order_date DESC, order_id DESC`,
      [req.user.user_id]
    );

    const enriched = await attachOrderItems(orders);
    return res.json({ orders: enriched });
  } catch (err) {
    return next(err);
  }
}

/**
 * GET /api/orders (Admin)
 * Returns all customer orders and aggregate revenue/order stats.
 */
async function getAllOrders(req, res, next) {
  try {
    const statusFilter = req.query.status;
    const params = [];
    let whereClause = '';

    if (statusFilter && statusFilter !== 'All') {
      whereClause = 'WHERE o.order_status = ?';
      params.push(statusFilter);
    }

    const [orders] = await pool.query(
      `SELECT
         o.order_id,
         o.user_id,
         o.order_date,
         o.total_amount,
         o.order_status,
         o.payment_method,
         o.delivery_address,
         u.name AS customer_name,
         u.email AS customer_email,
         u.phone AS customer_phone
       FROM orders o
       INNER JOIN users u ON o.user_id = u.user_id
       ${whereClause}
       ORDER BY o.order_date DESC, o.order_id DESC`,
      params
    );

    const [statsRows] = await pool.query(
      `SELECT
         COUNT(*) AS total_orders,
         SUM(CASE WHEN order_status <> 'Cancelled' THEN 1 ELSE 0 END) AS active_orders,
         COALESCE(SUM(CASE WHEN order_status <> 'Cancelled' THEN total_amount ELSE 0 END), 0) AS total_revenue,
         COALESCE(ROUND(AVG(CASE WHEN order_status <> 'Cancelled' THEN total_amount END), 2), 0) AS avg_order_value,
         SUM(CASE WHEN order_status = 'Pending' THEN 1 ELSE 0 END) AS pending_orders,
         SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders
       FROM orders`
    );

    const [restaurantCounts] = await pool.query(
      `SELECT
         (SELECT COUNT(*) FROM restaurants WHERE is_active = TRUE) AS active_restaurants,
         (SELECT COUNT(*) FROM menu_items WHERE availability = TRUE) AS available_items,
         (SELECT COUNT(*) FROM users WHERE role = 'customer') AS total_customers`
    );

    const enriched = await attachOrderItems(orders);

    return res.json({
      orders: enriched,
      stats: {
        ...statsRows[0],
        ...restaurantCounts[0],
      },
    });
  } catch (err) {
    return next(err);
  }
}

/**
 * PUT /api/orders/:id/status (Admin)
 */
async function updateOrderStatus(req, res, next) {
  try {
    const orderId = Number(req.params.id);
    const { order_status } = req.body;

    if (!Number.isInteger(orderId) || orderId <= 0) {
      return res.status(400).json({ message: 'Invalid order ID.' });
    }

    if (!VALID_STATUSES.includes(order_status)) {
      return res.status(400).json({
        message: `Invalid status. Allowed values: ${VALID_STATUSES.join(', ')}.`,
      });
    }

    const [existing] = await pool.query('SELECT order_id FROM orders WHERE order_id = ?', [orderId]);
    if (existing.length === 0) {
      return res.status(404).json({ message: 'Order not found.' });
    }

    await pool.query('UPDATE orders SET order_status = ? WHERE order_id = ?', [order_status, orderId]);

    const [updated] = await pool.query(
      `SELECT o.*, u.name AS customer_name, u.email AS customer_email, u.phone AS customer_phone
       FROM orders o
       INNER JOIN users u ON o.user_id = u.user_id
       WHERE o.order_id = ?`,
      [orderId]
    );

    return res.json({
      message: `Order #${orderId} status updated to "${order_status}".`,
      order: updated[0],
    });
  } catch (err) {
    return next(err);
  }
}

module.exports = {
  placeOrder,
  getMyOrders,
  getAllOrders,
  updateOrderStatus,
};
