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
const postsRouter = require('./routes/posts');
const commentsRouter = require('./routes/comments');

app.use('/auth', authRouter);
app.use('/posts', postsRouter);
app.use('/comments', commentsRouter);
app.get('/skills/trending', (req, res) => require('./controllers/postController').trendingSkills(req, res));

app.get('/health', (req, res) => {
  res.json({ ok: true });
});

module.exports = app;
