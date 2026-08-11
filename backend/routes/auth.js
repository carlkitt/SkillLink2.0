const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');

const { normalizePhone, validatePhilippinePhone } = require('../utils/phone');
const router = express.Router();
const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret';

async function signup(req, res, deps = {}) {
  const UserModel = deps.User || require('../models/user');
  const { name, email, phone, password } = req.body || {};

  if (!name || !password || !(email || phone)) {
    return res.status(400).json({ message: 'Name, password, and email or phone are required.' });
  }

  let normalizedEmail = null;
  let normalizedPhone = null;

  if (email) {
    const emailRegex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
    if (!emailRegex.test(email)) {
      return res.status(400).json({ message: 'Please enter a valid email address.' });
    }
    normalizedEmail = email.trim().toLowerCase();
  }

  if (phone) {
    if (!validatePhilippinePhone(phone)) {
      return res.status(400).json({ message: 'Invalid Philippine phone number format.' });
    }
    normalizedPhone = normalizePhone(phone);
  }

  const query = { $or: [] };
  if (normalizedEmail) query.$or.push({ email: normalizedEmail });
  if (normalizedPhone) query.$or.push({ phone: normalizedPhone });

  if (query.$or.length > 0) {
    const existingUser = await UserModel.findOne(query);
    if (existingUser) {
      return res.status(409).json({ message: 'User already exists.' });
    }
  }

  const user = await UserModel.create({
    name: name.trim(),
    email: normalizedEmail,
    phone: normalizedPhone,
    password
  });

  const token = jwt.sign({ sub: user._id, role: 'user' }, JWT_SECRET, { expiresIn: '7d' });

  return res.status(201).json({
    token,
    user: user.toPublicJSON ? user.toPublicJSON() : user
  });
}

async function login(req, res, deps = {}) {
  const UserModel = deps.User || require('../models/user');
  const { email, phone, password } = req.body || {};

  if (!(email || phone) || !password) {
    return res.status(400).json({ message: 'Email or phone and password are required.' });
  }

  let query;
  if (email) {
    query = { email: email.trim().toLowerCase() };
  } else {
    const normalizedPhone = normalizePhone(phone);
    if (!normalizedPhone) {
      return res.status(400).json({ message: 'Invalid Philippine phone number format.' });
    }
    query = { phone: normalizedPhone };
  }

  const user = await UserModel.findOne(query);

  if (!user) {
    return res.status(401).json({ message: 'Invalid credentials.' });
  }

  const isValid = await user.comparePassword ? user.comparePassword(password) : bcrypt.compare(password, user.password);
  if (!isValid) {
    return res.status(401).json({ message: 'Invalid credentials.' });
  }

  const token = jwt.sign({ sub: user._id, role: 'user' }, JWT_SECRET, { expiresIn: '7d' });

  return res.status(200).json({
    token,
    user: user.toPublicJSON ? user.toPublicJSON() : user
  });
}

router.post('/signup', (req, res) => signup(req, res));
router.post('/login', (req, res) => login(req, res));

module.exports = router;
module.exports.signup = signup;
module.exports.login = login;
