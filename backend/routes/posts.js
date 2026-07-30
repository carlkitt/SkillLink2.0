const express = require('express');
const authenticate = require('../middleware/authenticate');

const router = express.Router();
const {
  listPosts,
  getPost,
  createPost,
  sharePost,
  nearbyPosts,
  trendingSkills
} = require('../controllers/postController');

router.get('/', (req, res) => listPosts(req, res));
router.get('/nearby', (req, res) => nearbyPosts(req, res));
router.get('/trending', (req, res) => trendingSkills(req, res));
router.get('/:id', (req, res) => getPost(req, res));
router.post('/:id/comments', authenticate, (req, res) => require('../controllers/postController').createComment(req, res));
router.post('/', authenticate, (req, res) => createPost(req, res));
router.post('/:id/share', authenticate, (req, res) => sharePost(req, res));

module.exports = router;
