const pool = require('../config/db');

/**
 * GET /api/restaurants
 * Lists restaurants (active only by default, or all when ?includeInactive=true).
 */
async function getAllRestaurants(req, res, next) {
  try {
    const includeInactive = req.query.includeInactive === 'true';
    const search = req.query.search ? String(req.query.search).trim() : '';

    const conditions = [];
    const params = [];

    if (!includeInactive) {
      conditions.push('r.is_active = TRUE');
    }
    if (search) {
      conditions.push('(r.restaurant_name LIKE ? OR r.cuisine LIKE ? OR r.address LIKE ?)');
      const likePattern = `%${search}%`;
      params.push(likePattern, likePattern, likePattern);
    }

    const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';

    const [rows] = await pool.query(
      `SELECT
         r.restaurant_id,
         r.restaurant_name,
         r.description,
         r.address,
         r.cuisine,
         r.image_url,
         r.is_active,
         COUNT(CASE WHEN m.availability = TRUE THEN 1 END) AS available_items_count,
         COUNT(m.item_id) AS total_items_count
       FROM restaurants r
       LEFT JOIN menu_items m ON r.restaurant_id = m.restaurant_id
       ${whereClause}
       GROUP BY r.restaurant_id, r.restaurant_name, r.description, r.address, r.cuisine, r.image_url, r.is_active
       ORDER BY r.restaurant_id ASC`,
      params
    );

    return res.json({ restaurants: rows });
  } catch (err) {
    return next(err);
  }
}

/**
 * GET /api/restaurants/:id
 * Returns a single restaurant and its menu items.
 */
async function getRestaurantById(req, res, next) {
  try {
    const restaurantId = Number(req.params.id);
    if (!Number.isInteger(restaurantId) || restaurantId <= 0) {
      return res.status(400).json({ message: 'Invalid restaurant ID.' });
    }

    const [restaurantRows] = await pool.query(
      'SELECT restaurant_id, restaurant_name, description, address, cuisine, image_url, is_active FROM restaurants WHERE restaurant_id = ?',
      [restaurantId]
    );

    if (restaurantRows.length === 0) {
      return res.status(404).json({ message: 'Restaurant not found.' });
    }

    const [menuRows] = await pool.query(
      `SELECT
         m.item_id,
         m.restaurant_id,
         m.item_name,
         m.category,
         m.description,
         m.price,
         m.food_type,
         m.image_url,
         m.availability,
         r.restaurant_name
       FROM menu_items m
       INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
       WHERE m.restaurant_id = ?
       ORDER BY m.category ASC, m.price ASC`,
      [restaurantId]
    );

    return res.json({
      restaurant: restaurantRows[0],
      menu_items: menuRows,
    });
  } catch (err) {
    return next(err);
  }
}

/**
 * POST /api/restaurants (Admin)
 */
async function createRestaurant(req, res, next) {
  try {
    const { restaurant_name, description, address, cuisine, image_url, is_active } = req.body;

    if (!restaurant_name || String(restaurant_name).trim().length < 2) {
      return res.status(400).json({ message: 'Restaurant name must be at least 2 characters.' });
    }
    if (!address || String(address).trim().length < 4) {
      return res.status(400).json({ message: 'Restaurant address is required.' });
    }
    if (!cuisine || String(cuisine).trim().length < 2) {
      return res.status(400).json({ message: 'Cuisine type is required.' });
    }

    const activeFlag = is_active === undefined ? true : Boolean(is_active);
    const imgPath = image_url && String(image_url).trim() ? String(image_url).trim() : '/images/restaurant-default.svg';

    const [result] = await pool.query(
      `INSERT INTO restaurants (restaurant_name, description, address, cuisine, image_url, is_active)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [
        String(restaurant_name).trim(),
        description ? String(description).trim() : '',
        String(address).trim(),
        String(cuisine).trim(),
        imgPath,
        activeFlag,
      ]
    );

    const [created] = await pool.query('SELECT * FROM restaurants WHERE restaurant_id = ?', [
      result.insertId,
    ]);

    return res.status(201).json({
      message: 'Restaurant added successfully.',
      restaurant: created[0],
    });
  } catch (err) {
    return next(err);
  }
}

/**
 * PUT /api/restaurants/:id (Admin)
 */
async function updateRestaurant(req, res, next) {
  try {
    const restaurantId = Number(req.params.id);
    if (!Number.isInteger(restaurantId) || restaurantId <= 0) {
      return res.status(400).json({ message: 'Invalid restaurant ID.' });
    }

    const { restaurant_name, description, address, cuisine, image_url, is_active } = req.body;

    if (!restaurant_name || String(restaurant_name).trim().length < 2) {
      return res.status(400).json({ message: 'Restaurant name must be at least 2 characters.' });
    }
    if (!address || String(address).trim().length < 4) {
      return res.status(400).json({ message: 'Restaurant address is required.' });
    }
    if (!cuisine || String(cuisine).trim().length < 2) {
      return res.status(400).json({ message: 'Cuisine type is required.' });
    }

    const [existing] = await pool.query('SELECT restaurant_id FROM restaurants WHERE restaurant_id = ?', [
      restaurantId,
    ]);
    if (existing.length === 0) {
      return res.status(404).json({ message: 'Restaurant not found.' });
    }

    const activeFlag = is_active === undefined ? true : Boolean(is_active);
    const imgPath = image_url && String(image_url).trim() ? String(image_url).trim() : '/images/restaurant-default.svg';

    await pool.query(
      `UPDATE restaurants
       SET restaurant_name = ?, description = ?, address = ?, cuisine = ?, image_url = ?, is_active = ?
       WHERE restaurant_id = ?`,
      [
        String(restaurant_name).trim(),
        description ? String(description).trim() : '',
        String(address).trim(),
        String(cuisine).trim(),
        imgPath,
        activeFlag,
        restaurantId,
      ]
    );

    const [updated] = await pool.query('SELECT * FROM restaurants WHERE restaurant_id = ?', [
      restaurantId,
    ]);

    return res.json({
      message: 'Restaurant updated successfully.',
      restaurant: updated[0],
    });
  } catch (err) {
    return next(err);
  }
}

/**
 * DELETE /api/restaurants/:id (Admin)
 */
async function deleteRestaurant(req, res, next) {
  try {
    const restaurantId = Number(req.params.id);
    if (!Number.isInteger(restaurantId) || restaurantId <= 0) {
      return res.status(400).json({ message: 'Invalid restaurant ID.' });
    }

    const [existing] = await pool.query('SELECT restaurant_id FROM restaurants WHERE restaurant_id = ?', [
      restaurantId,
    ]);
    if (existing.length === 0) {
      return res.status(404).json({ message: 'Restaurant not found.' });
    }

    // Check if any menu item from this restaurant is referenced in historical orders
    const [orderRefs] = await pool.query(
      `SELECT COUNT(*) AS ref_count
       FROM order_items oi
       INNER JOIN menu_items m ON oi.item_id = m.item_id
       WHERE m.restaurant_id = ?`,
      [restaurantId]
    );

    if (orderRefs[0].ref_count > 0) {
      return res.status(409).json({
        message:
          'Cannot delete this restaurant because its items appear in existing customer orders. You can mark it inactive instead.',
      });
    }

    await pool.query('DELETE FROM restaurants WHERE restaurant_id = ?', [restaurantId]);
    return res.json({ message: 'Restaurant deleted successfully.' });
  } catch (err) {
    return next(err);
  }
}

module.exports = {
  getAllRestaurants,
  getRestaurantById,
  createRestaurant,
  updateRestaurant,
  deleteRestaurant,
};
