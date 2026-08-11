const mongoose = require('mongoose');

const { normalizePhone } = require('../utils/phone');

function _normalizeTextField(value) {
  return String(value ?? '').trim();
}

function _normalizeArrayField(value) {
  if (Array.isArray(value)) {
    return value
      .filter((item) => typeof item === 'string')
      .map((item) => item.trim())
      .filter((item) => item.length > 0);
  }

  if (typeof value === 'string') {
    return value
      .split(',')
      .map((item) => item.trim())
      .filter((item) => item.length > 0);
  }

  return undefined;
}

async function getUserById(req, res, deps = {}) {
  try {
    const UserModel = deps.User || require('../models/user');
    const userId = req.params.id;

    if (!mongoose.isValidObjectId(userId)) {
      return res.status(400).json({ message: 'Invalid user id.' });
    }

    const user = await UserModel.findById(userId).select('-password').lean().exec();
    if (!user) {
      return res.status(404).json({ message: 'User not found.' });
    }

    if (req.user && String(req.user.sub) === String(user._id)) {
      return res.status(200).json(user);
    }

    const { email, phone, ...publicUser } = user;
    return res.status(200).json(publicUser);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function getCurrentUser(req, res, deps = {}) {
  try {
    const UserModel = deps.User || require('../models/user');
    const user = await UserModel.findById(req.user.sub).select('-password').lean().exec();
    if (!user) {
      return res.status(404).json({ message: 'User not found.' });
    }

    return res.status(200).json(user);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

function _buildUpdates(body) {
  const name = body.hasOwnProperty('name') ? _normalizeTextField(body.name) : undefined;
  const username = body.hasOwnProperty('username') ? _normalizeTextField(body.username) : undefined;
  const email = body.hasOwnProperty('email') ? _normalizeTextField(body.email) : undefined;
  const rawPhone = body.hasOwnProperty('phone') ? _normalizeTextField(body.phone) : undefined;
  const phone = rawPhone === undefined ? undefined : normalizePhone(rawPhone);
  const avatarUrl = body.hasOwnProperty('avatarUrl') ? _normalizeTextField(body.avatarUrl) : undefined;
  const coverUrl = body.hasOwnProperty('coverUrl') ? _normalizeTextField(body.coverUrl) : undefined;
  const bio = body.hasOwnProperty('bio') ? _normalizeTextField(body.bio) : undefined;
  const location = body.hasOwnProperty('location') ? _normalizeTextField(body.location) : undefined;
  const education = body.hasOwnProperty('education') ? _normalizeTextField(body.education) : undefined;
  const work = body.hasOwnProperty('work') ? _normalizeTextField(body.work) : undefined;
  const skills = body.hasOwnProperty('skills') ? _normalizeArrayField(body.skills) : undefined;
  const interests = body.hasOwnProperty('interests') ? _normalizeArrayField(body.interests) : undefined;

  const updates = {};
  if (name !== undefined) updates.name = name;
  if (username !== undefined) updates.username = username;
  if (email !== undefined) updates.email = email;
  if (body.hasOwnProperty('phone')) updates.phone = phone;
  if (avatarUrl !== undefined) updates.avatarUrl = avatarUrl;
  if (coverUrl !== undefined) updates.coverUrl = coverUrl;
  if (bio !== undefined) updates.bio = bio;
  if (location !== undefined) updates.location = location;
  if (education !== undefined) updates.education = education;
  if (work !== undefined) updates.work = work;
  if (skills !== undefined) updates.skills = skills;
  if (interests !== undefined) updates.interests = interests;

  return { updates, username, email, phone, rawPhone };
}

async function getUserPosts(req, res, deps = {}) {
  try {
    const PostModel = deps.Post || require('../models/post');
    const userId = req.params.id;

    if (!mongoose.isValidObjectId(userId)) {
      return res.status(400).json({ message: 'Invalid user id.' });
    }

    const posts = await PostModel.find({ author: userId })
      .populate({ path: 'author', select: 'name avatarUrl' })
      .sort('-createdAt')
      .lean()
      .exec();

    return res.status(200).json(posts);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function updateCurrentUser(req, res, deps = {}) {
  try {
    const UserModel = deps.User || require('../models/user');
    const userId = req.user.sub;
    const body = req.body || {};

    const { updates, username, email, phone, rawPhone } = _buildUpdates(body);
    if (body.hasOwnProperty('phone') && rawPhone !== undefined && phone === null) {
      return res.status(400).json({ message: 'Invalid Philippine phone number format.' });
    }

    if (Object.keys(updates).length === 0) {
      const user = await UserModel.findById(userId).select('-password').lean().exec();
      if (!user) {
        return res.status(404).json({ message: 'User not found.' });
      }
      return res.status(200).json(user);
    }

    const conflictQueries = [
      ...(username !== undefined ? [{ username }] : []),
      ...(email !== undefined ? [{ email }] : []),
      ...(phone !== undefined ? [{ phone }] : [])
    ];

    if (conflictQueries.length > 0) {
      const existing = await UserModel.findOne({
        _id: { $ne: userId },
        $or: conflictQueries
      }).lean().exec();

      if (existing) {
        return res.status(409).json({ message: 'Username, email, or phone already in use.' });
      }
    }

    const updatedUser = await UserModel.findByIdAndUpdate(
      userId,
      { $set: updates },
      { new: true, runValidators: true }
    )
      .select('-password')
      .lean()
      .exec();

    if (!updatedUser) {
      return res.status(404).json({ message: 'User not found.' });
    }

    return res.status(200).json(updatedUser);
  } catch (error) {
    console.error(error);

    if (error && error.name === 'ValidationError') {
      return res.status(400).json({ message: 'Invalid profile data.' });
    }

    if (error && error.code === 11000) {
      return res.status(409).json({ message: 'Username, email, or phone already in use.' });
    }

    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function searchUsers(req, res, deps = {}) {
  try {
    const UserModel = deps.User || require('../models/user');
    const query = String(req.query.q || '').trim();
    const page = parseInt(String(req.query.page || '1'), 10);
    const limit = Math.min(Math.max(parseInt(String(req.query.limit || '20'), 10), 1), 50);
    const offset = Math.max((page - 1) * limit, 0);

    if (query === '') {
      return res.status(200).json([]);
    }

    const regex = new RegExp(query.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'i');

    const users = await UserModel.find({
      _id: { $ne: req.user.sub },
      $or: [
        { name: regex },
        { username: regex }
      ]
    })
      .select('name username avatarUrl skills')
      .sort({ name: 1 })
      .skip(offset)
      .limit(limit)
      .lean()
      .exec();

    return res.status(200).json(users);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'Unable to search users.' });
  }
}

module.exports = {
  getUserById,
  getCurrentUser,
  getUserPosts,
  updateCurrentUser,
  searchUsers
};
