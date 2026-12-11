const express = require('express');
const {
  getAllMenuItems,
  getBudgetMeals,
  getMenuItemById,
  createMenuItem,
  updateMenuItem,
  deleteMenuItem,
} = require('../controllers/menuController');
const { authenticateToken, requireAdmin } = require('../middleware/authMiddleware');

const router = express.Router();

// /budget must be declared before /:id so "budget" is not treated as an ID
router.get('/budget', getBudgetMeals);
router.get('/', getAllMenuItems);
router.get('/:id', getMenuItemById);
router.post('/', authenticateToken, requireAdmin, createMenuItem);
router.put('/:id', authenticateToken, requireAdmin, updateMenuItem);
router.delete('/:id', authenticateToken, requireAdmin, deleteMenuItem);

module.exports = router;
