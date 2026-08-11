const mongoose = require('mongoose');

const VALID_STATUSES = ['pending', 'viewed', 'accepted', 'declined'];
const STATUS_TRANSITIONS = {
  // allow recipient to accept/decline directly from pending for UX simplicity
  pending: ['viewed', 'accepted', 'declined'],
  viewed: ['accepted', 'declined'],
  accepted: [],
  declined: []
};

async function applyRequest(req, res, deps = {}) {
  try {
    const RequestModel = deps.Request || require('../models/request');
    const PostModel = deps.Post || require('../models/post');
    const postId = req.body.post;

    if (!postId) {
      return res.status(400).json({ message: 'post is required in the request body.' });
    }

    const post = await PostModel.findById(postId).lean().exec();
    if (!post) {
      return res.status(404).json({ message: 'Post not found.' });
    }

    if (post.type !== 'wanted_post') {
      return res.status(400).json({ message: 'Applications can only be made against wanted posts.' });
    }

    if (String(post.author) === String(req.user.sub)) {
      return res.status(400).json({ message: 'You cannot apply to your own post.' });
    }

    const existing = await RequestModel.findOne({
      type: 'application',
      requester: req.user.sub,
      post: post._id
    })
      .lean()
      .exec();

    if (existing) {
      return res.status(409).json({ message: 'A request for this post already exists.' });
    }

    const request = await RequestModel.create({
      type: 'application',
      requester: req.user.sub,
      recipient: post.author,
      post: post._id,
      message: req.body.message || '',
      skill: req.body.skill || post.category || ''
    });

    return res.status(201).json(request);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function hireRequest(req, res, deps = {}) {
  try {
    const RequestModel = deps.Request || require('../models/request');
    const PostModel = deps.Post || require('../models/post');
    const postId = req.body.post;

    if (!postId) {
      return res.status(400).json({ message: 'post is required in the request body.' });
    }

    const post = await PostModel.findById(postId).lean().exec();
    if (!post) {
      return res.status(404).json({ message: 'Post not found.' });
    }

    if (!['skill_showcase', 'availability'].includes(post.type)) {
      return res.status(400).json({ message: 'Hire requests can only be made against skill showcase or availability posts.' });
    }

    if (String(post.author) === String(req.user.sub)) {
      return res.status(400).json({ message: 'You cannot hire yourself.' });
    }

    const existing = await RequestModel.findOne({
      type: 'hire',
      requester: req.user.sub,
      post: post._id
    })
      .lean()
      .exec();

    if (existing) {
      return res.status(409).json({ message: 'A request for this post already exists.' });
    }

    const request = await RequestModel.create({
      type: 'hire',
      requester: req.user.sub,
      recipient: post.author,
      post: post._id,
      message: req.body.message || '',
      skill: req.body.skill || post.category || ''
    });

    return res.status(201).json(request);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function listRequests(type, req, res, deps = {}) {
  try {
    const RequestModel = deps.Request || require('../models/request');
    const userId = req.user.sub;
    const status = req.query.status;

    // For UX clarity: applications = requests the current user sent (requester)
    // hire requests = requests the current user received (recipient)
    const filter = { type };
    if (type === 'application') {
      filter.requester = userId;
    } else if (type === 'hire') {
      filter.recipient = userId;
    } else {
      // fallback to previous behaviour for unknown types
      filter.$or = [{ requester: userId }, { recipient: userId }];
    }

    if (status) {
      if (!VALID_STATUSES.includes(status)) {
        return res.status(400).json({ message: 'Invalid status filter.' });
      }
      filter.status = status;
    }

    let requests = await RequestModel.find(filter)
      .populate({ path: 'requester', select: 'name avatarUrl username' })
      .populate({ path: 'recipient', select: 'name avatarUrl username' })
      .populate({ path: 'post', select: 'title type category' })
      .sort('-createdAt')
      .lean()
      .exec();

    // Normalize id fields so clients can rely on `id` instead of `_id`.
    requests = requests.map((r) => {
      if (r == null) return r;
      // shallow copy to be safe
      const reqObj = Object.assign({}, r);
      if (reqObj._id) reqObj.id = reqObj._id.toString();
      if (reqObj.requester && reqObj.requester._id) {
        reqObj.requester = Object.assign({}, reqObj.requester);
        reqObj.requester.id = reqObj.requester._id.toString();
      }
      if (reqObj.recipient && reqObj.recipient._id) {
        reqObj.recipient = Object.assign({}, reqObj.recipient);
        reqObj.recipient.id = reqObj.recipient._id.toString();
      }
      // expose a `handle` alias used by the client UI (`username` -> `handle`)
      if (reqObj.requester && reqObj.requester.username) {
        reqObj.requester.handle = reqObj.requester.username;
      }
      if (reqObj.recipient && reqObj.recipient.username) {
        reqObj.recipient.handle = reqObj.recipient.username;
      }
      if (reqObj.post && reqObj.post._id) {
        reqObj.post = Object.assign({}, reqObj.post);
        reqObj.post.id = reqObj.post._id.toString();
      }
      return reqObj;
    });

    return res.status(200).json(requests);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

function listApplications(req, res, deps = {}) {
  return listRequests('application', req, res, deps);
}

function listHireRequests(req, res, deps = {}) {
  return listRequests('hire', req, res, deps);
}

async function updateRequestStatus(req, res, deps = {}) {
  try {
    // Validate request id early to avoid Mongoose CastError turning into 500
    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({ message: 'Invalid request id.' });
    }

    const RequestModel = deps.Request || require('../models/request');
    const request = await RequestModel.findById(req.params.id).exec();

    if (!request) {
      return res.status(404).json({ message: 'Request not found.' });
    }

    if (String(request.recipient) !== String(req.user.sub)) {
      return res.status(403).json({ message: 'Forbidden.' });
    }

    const nextStatus = req.body.status;
    if (!VALID_STATUSES.includes(nextStatus)) {
      return res.status(400).json({ message: 'Invalid status.' });
    }

    if (nextStatus === request.status) {
      return res.status(200).json(request);
    }

    const allowed = STATUS_TRANSITIONS[request.status] || [];
    if (!allowed.includes(nextStatus)) {
      return res.status(400).json({ message: 'Invalid status transition.' });
    }

    request.status = nextStatus;
    await request.save();

    return res.status(200).json(request);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

module.exports = {
  applyRequest,
  hireRequest,
  listApplications,
  listHireRequests,
  updateRequestStatus
};
