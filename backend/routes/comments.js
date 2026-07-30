const express = require('express');

const router = express.Router();
const {
  createComment,
  replyComment,
  likeComment
} = require('../controllers/postController');

router.post('/:id', (req, res) => createComment(req, res));
router.post('/:id/reply', (req, res) => replyComment(req, res));
router.post('/:id/like', (req, res) => likeComment(req, res));

module.exports = router;
