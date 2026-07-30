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
    const payload = {
      author: req.user?.sub,
      body: req.body.body,
      title: req.body.title,
      type: req.body.type,
      category: req.body.category,
      skills: req.body.skills,
      images: req.body.images || [],
      location: req.body.location
    };

    const post = await PostModel.create(payload);
    return res.status(201).json(post);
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
    const postId = req.body.post;

    if (!postId) {
      return res.status(400).json({ message: 'post is required in the request body.' });
    }

    const reply = await CommentModel.create({
      author: req.user?.sub,
      post: postId,
      parentComment: req.params.id,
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
