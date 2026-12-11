const express = require('express');
const {
  getAllRestaurants,
  getRestaurantById,
  createRestaurant,
  updateRestaurant,
  deleteRestaurant,
} = require('../controllers/restaurantController');
const { authenticateToken, requireAdmin } = require('../middleware/authMiddleware');

const router = express.Router();

router.get('/', getAllRestaurants);
router.get('/:id', getRestaurantById);
router.post('/', authenticateToken, requireAdmin, createRestaurant);
router.put('/:id', authenticateToken, requireAdmin, updateRestaurant);
router.delete('/:id', authenticateToken, requireAdmin, deleteRestaurant);

module.exports = router;
