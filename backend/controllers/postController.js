const buildCommentTree = (comments = []) => {
  const nodes = (comments || []).map((comment) => ({
    ...comment,
    replies: []
  }));

  const lookup = new Map();
  nodes.forEach((comment) => {
    lookup.set(String(comment._id), comment);
  });

  const roots = [];

  nodes.forEach((comment) => {
    const parentId = comment.parentComment;
    if (!parentId) {
      roots.push(comment);
      return;
    }

    const parentKey = String(parentId);
    const parent = lookup.get(parentKey);
    if (parent) {
      parent.replies.push(comment);
    } else {
      roots.push(comment);
    }
  });

  return roots;
};

async function listPosts(req, res, deps = {}) {
  try {
    const PostModel = deps.Post || require('../models/post');

    const posts = await PostModel.find({})
      .populate({ path: 'author', select: 'name avatarUrl' })
      .populate({
        path: 'parentPost',
        populate: { path: 'author', select: 'name avatarUrl' }
      })
      .sort('-createdAt')
      .lean()
      .exec();

    return res.status(200).json(posts);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function getPost(req, res, deps = {}) {
  try {
    const PostModel = deps.Post || require('../models/post');
    const CommentModel = deps.Comment || require('../models/comment');

    const post = await PostModel.findById(req.params.id)
      .populate({ path: 'author', select: 'name avatarUrl' })
      .populate({
        path: 'parentPost',
        populate: { path: 'author', select: 'name avatarUrl' }
      })
      .lean()
      .exec();

    if (!post) {
      return res.status(404).json({ message: 'Post not found.' });
    }

    const comments = await CommentModel.find({ post: req.params.id })
      .populate({ path: 'author', select: 'name avatarUrl' })
      .lean()
      .exec();

    return res.status(200).json({
      ...post,
      comments: buildCommentTree(comments)
    });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function createPost(req, res, deps = {}) {
  try {
    const PostModel = deps.Post || require('../models/post');
    // Validate required fields and coerce friendly `type` values to schema enums.
    const body = req.body?.body || req.body?.message;
    if (!body || String(body).trim() === '') {
      return res.status(400).json({ message: 'Post `body` is required.' });
    }

    const rawType = req.body?.type || '';
    // map human-friendly values to internal enum values
    const typeMap = {
      'skill showcase': 'skill_showcase',
      'skill_showcase': 'skill_showcase',
      'wanted post': 'wanted_post',
      'wanted_post': 'wanted_post',
      'announcement': 'announcement',
      'availability': 'availability',
      'shop': 'shop'
    };

    const normalized = String(rawType || '').toLowerCase().trim();
    const type = typeMap[normalized] || 'announcement';

    const rawLocation = req.body.location;
    let normalizedLocation = rawLocation;
    if (rawLocation && typeof rawLocation === 'object') {
      const hasLat = rawLocation.lat !== undefined && rawLocation.lng !== undefined;
      const hasCoordinates = Array.isArray(rawLocation.coordinates) && rawLocation.coordinates.length >= 2;
      if (hasLat) {
        normalizedLocation = {
          type: 'Point',
          coordinates: [rawLocation.lng, rawLocation.lat]
        };
      } else if (hasCoordinates && !rawLocation.type) {
        normalizedLocation = {
          type: 'Point',
          coordinates: rawLocation.coordinates
        };
      }
    }

    const payload = {
      author: req.user?.sub,
      body: body,
      title: req.body.title,
      type: type,
      category: req.body.category,
      skills: req.body.skills || req.body.tags,
      images: req.body.images || [],
      location: normalizedLocation
    };

    try {
      const post = await PostModel.create(payload);
      return res.status(201).json(post);
    } catch (createErr) {
      // If Mongoose validation failed, return 400 with details to the client.
      if (createErr?.name === 'ValidationError') {
        return res.status(400).json({ message: 'Validation failed', errors: createErr.errors });
      }
      throw createErr;
    }
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function sharePost(req, res, deps = {}) {
  try {
    const PostModel = deps.Post || require('../models/post');

    const originalPost = await PostModel.findById(req.params.id)
      .populate({
        path: 'parentPost',
        populate: { path: 'author', select: 'name avatarUrl' }
      })
      .lean()
      .exec();

    if (!originalPost) {
      return res.status(404).json({ message: 'Post not found.' });
    }

    const sharedPost = await PostModel.create({
      author: req.user?.sub,
      body: req.body.message || 'Shared a post',
      parentPost: originalPost._id,
      type: 'announcement'
    });

    return res.status(201).json(sharedPost);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function createComment(req, res, deps = {}) {
  try {
    const CommentModel = deps.Comment || require('../models/comment');
    const postComment = await CommentModel.create({
      author: req.user?.sub,
      post: req.params.id,
      text: req.body.text,
      parentComment: req.body.parentComment || null
    });

    return res.status(201).json(postComment);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function replyComment(req, res, deps = {}) {
  try {
    const CommentModel = deps.Comment || require('../models/comment');
    const commentId = req.params.id;
    const parentComment = await CommentModel.findById(commentId).lean().exec();

    if (!parentComment) {
      return res.status(404).json({ message: 'Parent comment not found.' });
    }

    const postId = req.body.post || parentComment.post;
    if (!postId) {
      return res.status(400).json({ message: 'post is required in the request body or via parent comment.' });
    }

    const reply = await CommentModel.create({
      author: req.user?.sub,
      post: postId,
      parentComment: commentId,
      text: req.body.text
    });

    return res.status(201).json(reply);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function likeComment(req, res, deps = {}) {
  try {
    const CommentModel = deps.Comment || require('../models/comment');
    const comment = await CommentModel.findById(req.params.id);

    if (!comment) {
      return res.status(404).json({ message: 'Comment not found.' });
    }

    const userId = req.user?.sub;
    const liked = comment.likes.some((like) => String(like) === String(userId));
    if (liked) {
      comment.likes = comment.likes.filter((like) => String(like) !== String(userId));
    } else {
      comment.likes.push(userId);
    }

    await comment.save();
    return res.status(200).json(comment);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function nearbyPosts(req, res, deps = {}) {
  try {
    const PostModel = deps.Post || require('../models/post');

  const lat = Number(req.query.lat);
  const lng = Number(req.query.lng);
  const radiusKm = Number(req.query.radiusKm || 5);
  const skill = req.query.skill;

  const filter = {};
  if (!Number.isNaN(lat) && !Number.isNaN(lng)) {
    filter.location = {
      $near: {
        $geometry: {
          type: 'Point',
          coordinates: [lng, lat]
        },
        $maxDistance: radiusKm * 1000
      }
    };
  }

  if (skill) {
    filter.category = skill;
  }

    const query = PostModel.find(filter).populate({ path: 'author', select: 'name avatarUrl' });
    if (!filter.location) {
      query.sort('-createdAt');
    }

    const posts = await query.lean().exec();

    return res.status(200).json(posts);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function trendingSkills(req, res, deps = {}) {
  try {
    const PostModel = deps.Post || require('../models/post');
    const result = await PostModel.aggregate([
      { $unwind: '$skills' },
      { $sortByCount: '$skills' },
      { $limit: 10 },
      { $project: { _id: 0, name: '$_id', count: '$count' } }
    ]).exec();

    return res.status(200).json(result);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

module.exports = {
  listPosts,
  getPost,
  createPost,
  sharePost,
  createComment,
  replyComment,
  likeComment,
  nearbyPosts,
  trendingSkills
};
