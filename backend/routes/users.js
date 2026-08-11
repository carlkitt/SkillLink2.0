const express = require('express');
const authenticate = require('../middleware/authenticate');
const {
  getUserById,
  getCurrentUser,
  getUserPosts,
  updateCurrentUser,
  searchUsers,
} = require('../controllers/userController');

const router = express.Router();

router.get('/me', authenticate, (req, res) => getCurrentUser(req, res));
router.get('/search', authenticate, (req, res) => searchUsers(req, res));
router.get('/:id/posts', authenticate, (req, res) => getUserPosts(req, res));
router.patch('/me', authenticate, (req, res) => updateCurrentUser(req, res));
router.get('/:id', authenticate, (req, res) => getUserById(req, res));

module.exports = router;
