const express = require('express');
const authenticate = require('../middleware/authenticate');
const {
  listConversations,
  getConversationMessages,
  sendMessage,
  markMessagesRead,
  archiveConversation,
  findOrCreateConversation
} = require('../controllers/conversationController');

const router = express.Router();

router.get('/', authenticate, (req, res) => listConversations(req, res));
router.get('/:id/messages', authenticate, (req, res) => getConversationMessages(req, res));
router.post('/:id/messages', authenticate, (req, res) => sendMessage(req, res));
router.post('/find-or-create', authenticate, (req, res) => findOrCreateConversation(req, res));
router.patch('/:id/read', authenticate, (req, res) => markMessagesRead(req, res));
router.delete('/:id', authenticate, (req, res) => archiveConversation(req, res));

module.exports = router;
