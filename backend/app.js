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
const conversationsRouter = require('./routes/conversations');
const requestsRouter = require('./routes/requests');
const usersRouter = require('./routes/users');

app.use('/auth', authRouter);
app.use('/posts', postsRouter);
app.use('/comments', commentsRouter);
app.use('/conversations', conversationsRouter);
app.use('/requests', requestsRouter);
app.use('/users', usersRouter);

app.get('/health', (req, res) => {
  res.json({ ok: true });
});

module.exports = app;
