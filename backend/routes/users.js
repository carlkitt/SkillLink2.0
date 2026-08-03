const express = require('express');
const authenticate = require('../middleware/authenticate');
const { getUserById, getCurrentUser, updateCurrentUser } = require('../controllers/userController');

const router = express.Router();

router.get('/me', authenticate, (req, res) => getCurrentUser(req, res));
router.patch('/me', authenticate, (req, res) => updateCurrentUser(req, res));
router.get('/:id', authenticate, (req, res) => getUserById(req, res));

module.exports = router;
