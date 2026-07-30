const express = require('express');
const authenticate = require('../middleware/authenticate');
const {
  applyRequest,
  hireRequest,
  listApplications,
  listHireRequests,
  updateRequestStatus
} = require('../controllers/requestController');

const router = express.Router();

router.post('/apply', authenticate, (req, res) => applyRequest(req, res));
router.post('/hire', authenticate, (req, res) => hireRequest(req, res));
router.get('/applications', authenticate, (req, res) => listApplications(req, res));
router.get('/hire-requests', authenticate, (req, res) => listHireRequests(req, res));
router.patch('/:id', authenticate, (req, res) => updateRequestStatus(req, res));

module.exports = router;
