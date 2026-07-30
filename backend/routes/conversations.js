const express = require('express');
const authenticate = require('../middleware/authenticate');
const {
  listConversations,
  getConversationMessages
} = require('../controllers/conversationController');

const router = express.Router();

router.get('/', authenticate, (req, res) => listConversations(req, res));
router.get('/:id/messages', authenticate, (req, res) => getConversationMessages(req, res));

module.exports = router;
