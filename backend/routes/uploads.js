const express = require('express');
const multer = require('multer');
const authenticate = require('../middleware/authenticate');
const { uploadImage } = require('../controllers/uploadController');

const router = express.Router();
const upload = multer({ storage: multer.memoryStorage() });

// POST /uploads - protected route; expects multipart form-data 'file'
router.post('/', authenticate, upload.single('file'), (req, res) => uploadImage(req, res));

module.exports = router;
