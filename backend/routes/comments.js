const express = require('express');
const authenticate = require('../middleware/authenticate');

const router = express.Router();
const {
  createComment,
  replyComment,
  likeComment
} = require('../controllers/postController');

router.post('/:id', authenticate, (req, res) => createComment(req, res));
router.post('/:id/reply', authenticate, (req, res) => replyComment(req, res));
router.post('/:id/like', authenticate, (req, res) => likeComment(req, res));

module.exports = router;
