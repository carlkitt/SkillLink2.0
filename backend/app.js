const express = require('express');
const mongoose = require('mongoose');
const dotenv = require('dotenv');

dotenv.config();

const app = express();
app.use(express.json());

mongoose.connect(process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/skilllink', {
  autoIndex: true
});

const authRouter = require('./routes/auth');
app.use('/auth', authRouter);

app.get('/health', (req, res) => {
  res.json({ ok: true });
});

module.exports = app;
