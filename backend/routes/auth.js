const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');

const router = express.Router();
const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret';

function normalizePhone(phone) {
  const trimmed = (phone || '').trim();
  if (!trimmed) {
    return null;
  }

  if (/^09\d{9}$/.test(trimmed)) {
    return `+63${trimmed.slice(1)}`;
  }

  if (/^\+639\d{9}$/.test(trimmed)) {
    return trimmed;
  }

  return null;
}

function validatePhilippinePhone(phone) {
  return normalizePhone(phone) !== null;
}

async function signup(req, res, deps = {}) {
  const UserModel = deps.User || require('../models/user');
  const { name, phone, password, email } = req.body || {};

  if (!name || !phone || !password) {
    return res.status(400).json({ message: 'Name, phone, and password are required.' });
  }

  if (!validatePhilippinePhone(phone)) {
    return res.status(400).json({ message: 'Invalid Philippine phone number format.' });
  }

  const normalizedPhone = normalizePhone(phone);
  const existingUser = await UserModel.findOne({ $or: [{ phone: normalizedPhone }, ...(email ? [{ email }] : [])] });
  if (existingUser) {
    return res.status(409).json({ message: 'User already exists.' });
  }

  const user = await UserModel.create({
    name,
    phone: normalizedPhone,
    password,
    email: email || undefined
  });

  const token = jwt.sign({ sub: user._id, role: 'user' }, JWT_SECRET, { expiresIn: '7d' });

  return res.status(201).json({
    token,
    user: user.toPublicJSON ? user.toPublicJSON() : user
  });
}

async function login(req, res, deps = {}) {
  const UserModel = deps.User || require('../models/user');
  const { phone, password, email } = req.body || {};

  if ((!phone && !email) || !password) {
    return res.status(400).json({ message: 'Phone or email and password are required.' });
  }

  const normalizedPhone = phone ? normalizePhone(phone) : null;
  const user = await UserModel.findOne({
    $or: [{ phone: normalizedPhone }, ...(email ? [{ email }] : [])]
  });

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
