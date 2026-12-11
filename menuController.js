const pool = require('../config/db');

/**
 * GET /api/menu
 * Lists food items with optional filters:
 *   restaurant_id, category, food_type, search, max_price, min_price, includeUnavailable
 */
async function getAllMenuItems(req, res, next) {
  try {
    const {
      restaurant_id,
      category,
      food_type,
      search,
      max_price,
      min_price,
      includeUnavailable,
    } = req.query;

    const conditions = [];
    const params = [];

    if (includeUnavailable !== 'true') {
      conditions.push('m.availability = TRUE');
      conditions.push('r.is_active = TRUE');
    }

    if (restaurant_id) {
      const restId = Number(restaurant_id);
      if (!Number.isInteger(restId) || restId <= 0) {
        return res.status(400).json({ message: 'Invalid restaurant_id filter.' });
      }
      conditions.push('m.restaurant_id = ?');
      params.push(restId);
    }

    if (category && category !== 'All') {
      conditions.push('m.category = ?');
      params.push(String(category).trim());
    }

    if (food_type && food_type !== 'All') {
      conditions.push('m.food_type = ?');
      params.push(String(food_type).trim());
    }

    if (search && String(search).trim()) {
      const term = `%${String(search).trim()}%`;
      conditions.push('(m.item_name LIKE ? OR m.description LIKE ? OR m.category LIKE ? OR r.restaurant_name LIKE ?)');
      params.push(term, term, term, term);
    }

    if (min_price !== undefined && min_price !== '') {
      const minVal = Number(min_price);
      if (Number.isNaN(minVal) || minVal < 0) {
        return res.status(400).json({ message: 'Invalid min_price value.' });
      }
      conditions.push('m.price >= ?');
      params.push(minVal);
    }

    if (max_price !== undefined && max_price !== '') {
      const maxVal = Number(max_price);
      if (Number.isNaN(maxVal) || maxVal <= 0) {
        return res.status(400).json({ message: 'Invalid max_price value.' });
      }
      conditions.push('m.price <= ?');
      params.push(maxVal);
    }

    const whereClause = conditions.length > 0 ? `WHERE ${conditions.join(' AND ')}` : '';

    const [rows] = await pool.query(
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
         r.restaurant_name,
         r.cuisine,
         r.is_active AS restaurant_active
       FROM menu_items m
       INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
       ${whereClause}
       ORDER BY m.item_id ASC`,
      params
    );

    return res.json({ items: rows });
  } catch (err) {
    return next(err);
  }
}

/**
 * GET /api/menu/budget?maxBudget=150
 * Smart Budget Meal Finder: returns available items <= maxBudget sorted by price ASC.
 */
async function getBudgetMeals(req, res, next) {
  try {
    const rawBudget = req.query.maxBudget ?? req.query.budget;
    const maxBudget = Number(rawBudget);

    if (!rawBudget || Number.isNaN(maxBudget) || maxBudget <= 0) {
      return res.status(400).json({ message: 'Please enter a valid budget amount greater than ₹0.' });
    }

    const [rows] = await pool.query(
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
         r.restaurant_name,
         r.cuisine
       FROM menu_items m
       INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
       WHERE m.availability = TRUE
         AND r.is_active = TRUE
         AND m.price <= ?
       ORDER BY m.price ASC, m.item_name ASC`,
      [maxBudget]
    );

    return res.json({
      maxBudget,
      count: rows.length,
      items: rows,
    });
  } catch (err) {
    return next(err);
  }
}

/**
 * GET /api/menu/:id
 */
async function getMenuItemById(req, res, next) {
  try {
    const itemId = Number(req.params.id);
    if (!Number.isInteger(itemId) || itemId <= 0) {
      return res.status(400).json({ message: 'Invalid menu item ID.' });
    }

    const [rows] = await pool.query(
      `SELECT
         m.*,
         r.restaurant_name,
         r.cuisine
       FROM menu_items m
       INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
       WHERE m.item_id = ?`,
      [itemId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ message: 'Food item not found.' });
    }

    return res.json({ item: rows[0] });
  } catch (err) {
    return next(err);
  }
}

/**
 * POST /api/menu (Admin)
 */
async function createMenuItem(req, res, next) {
  try {
    const {
      restaurant_id,
      item_name,
      category,
      description,
      price,
      food_type,
      image_url,
      availability,
    } = req.body;

    const restId = Number(restaurant_id);
    const numPrice = Number(price);

    if (!Number.isInteger(restId) || restId <= 0) {
      return res.status(400).json({ message: 'Please select a valid restaurant.' });
    }
    if (!item_name || String(item_name).trim().length < 2) {
      return res.status(400).json({ message: 'Food item name must be at least 2 characters.' });
    }
    if (!category || String(category).trim().length < 2) {
      return res.status(400).json({ message: 'Food category is required.' });
    }
    if (Number.isNaN(numPrice) || numPrice <= 0) {
      return res.status(400).json({ message: 'Price must be greater than 0.' });
    }

    const validFoodType = food_type === 'Non-Veg' ? 'Non-Veg' : 'Veg';
    const isAvailable = availability === undefined ? true : Boolean(availability);
    const imgPath = image_url && String(image_url).trim() ? String(image_url).trim() : '/images/food-default.svg';

    const [restRows] = await pool.query('SELECT restaurant_id FROM restaurants WHERE restaurant_id = ?', [
      restId,
    ]);
    if (restRows.length === 0) {
      return res.status(404).json({ message: 'Selected restaurant does not exist.' });
    }

    const [result] = await pool.query(
      `INSERT INTO menu_items
         (restaurant_id, item_name, category, description, price, food_type, image_url, availability)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        restId,
        String(item_name).trim(),
        String(category).trim(),
        description ? String(description).trim() : '',
        numPrice,
        validFoodType,
        imgPath,
        isAvailable,
      ]
    );

    const [created] = await pool.query(
      `SELECT m.*, r.restaurant_name
       FROM menu_items m
       INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
       WHERE m.item_id = ?`,
      [result.insertId]
    );

    return res.status(201).json({
      message: 'Food item added successfully.',
      item: created[0],
    });
  } catch (err) {
    return next(err);
  }
}

/**
 * PUT /api/menu/:id (Admin)
 */
async function updateMenuItem(req, res, next) {
  try {
    const itemId = Number(req.params.id);
    if (!Number.isInteger(itemId) || itemId <= 0) {
      return res.status(400).json({ message: 'Invalid menu item ID.' });
    }

    const {
      restaurant_id,
      item_name,
      category,
      description,
      price,
      food_type,
      image_url,
      availability,
    } = req.body;

    const restId = Number(restaurant_id);
    const numPrice = Number(price);

    if (!Number.isInteger(restId) || restId <= 0) {
      return res.status(400).json({ message: 'Please select a valid restaurant.' });
    }
    if (!item_name || String(item_name).trim().length < 2) {
      return res.status(400).json({ message: 'Food item name must be at least 2 characters.' });
    }
    if (!category || String(category).trim().length < 2) {
      return res.status(400).json({ message: 'Food category is required.' });
    }
    if (Number.isNaN(numPrice) || numPrice <= 0) {
      return res.status(400).json({ message: 'Price must be greater than 0.' });
    }

    const [existing] = await pool.query('SELECT item_id FROM menu_items WHERE item_id = ?', [itemId]);
    if (existing.length === 0) {
      return res.status(404).json({ message: 'Food item not found.' });
    }

    const validFoodType = food_type === 'Non-Veg' ? 'Non-Veg' : 'Veg';
    const isAvailable = availability === undefined ? true : Boolean(availability);
    const imgPath = image_url && String(image_url).trim() ? String(image_url).trim() : '/images/food-default.svg';

    await pool.query(
      `UPDATE menu_items
       SET restaurant_id = ?, item_name = ?, category = ?, description = ?, price = ?, food_type = ?, image_url = ?, availability = ?
       WHERE item_id = ?`,
      [
        restId,
        String(item_name).trim(),
        String(category).trim(),
        description ? String(description).trim() : '',
        numPrice,
        validFoodType,
        imgPath,
        isAvailable,
        itemId,
      ]
    );

    const [updated] = await pool.query(
      `SELECT m.*, r.restaurant_name
       FROM menu_items m
       INNER JOIN restaurants r ON m.restaurant_id = r.restaurant_id
       WHERE m.item_id = ?`,
      [itemId]
    );

    return res.json({
      message: 'Food item updated successfully.',
      item: updated[0],
    });
  } catch (err) {
    return next(err);
  }
}

/**
 * DELETE /api/menu/:id (Admin)
 */
async function deleteMenuItem(req, res, next) {
  try {
    const itemId = Number(req.params.id);
    if (!Number.isInteger(itemId) || itemId <= 0) {
      return res.status(400).json({ message: 'Invalid menu item ID.' });
    }

    const [existing] = await pool.query('SELECT item_id FROM menu_items WHERE item_id = ?', [itemId]);
    if (existing.length === 0) {
      return res.status(404).json({ message: 'Food item not found.' });
    }

    const [refs] = await pool.query('SELECT COUNT(*) AS ref_count FROM order_items WHERE item_id = ?', [
      itemId,
    ]);
    if (refs[0].ref_count > 0) {
      return res.status(409).json({
        message:
          'Cannot delete this food item because it is part of past customer orders. You can mark it unavailable instead.',
      });
    }

    await pool.query('DELETE FROM menu_items WHERE item_id = ?', [itemId]);
    return res.json({ message: 'Food item deleted successfully.' });
  } catch (err) {
    return next(err);
  }
}

module.exports = {
  getAllMenuItems,
  getBudgetMeals,
  getMenuItemById,
  createMenuItem,
  updateMenuItem,
  deleteMenuItem,
};
