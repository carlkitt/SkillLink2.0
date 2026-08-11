const express = require('express');
const mongoose = require('mongoose');
const dotenv = require('dotenv');
const cors = require('cors');

dotenv.config();

const app = express();

// CORS configuration
const isLocalDevOrigin = (origin) => {
  if (!origin) return false;
  return /^(https?:\/\/(localhost|127\.0\.0\.1|\[::1\])(?::\d+)?)$/.test(origin);
};
app.use(cors({
  origin: (origin, callback) => {
    // Allow localhost and local network origins for development
    const allowedOrigins = [
      'http://localhost:3000',
      'http://localhost:3001',
      'http://127.0.0.1:3000',
      'http://127.0.0.1:3001',
      'http://10.0.2.2:3000',  // Android emulator
    ];
    if (!origin || allowedOrigins.includes(origin) || isLocalDevOrigin(origin)) {
      callback(null, true);
    } else {
      callback(new Error('CORS not allowed'));
    }
  },
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

app.use(express.json());

mongoose.connect(process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/skilllink', {
  autoIndex: true
});

// Register models before using populate across controllers.
require('./models/user');
require('./models/post');
require('./models/comment');

const authRouter = require('./routes/auth');
const postsRouter = require('./routes/posts');
const commentsRouter = require('./routes/comments');
const conversationsRouter = require('./routes/conversations');
const requestsRouter = require('./routes/requests');
const usersRouter = require('./routes/users');
const uploadsRouter = require('./routes/uploads');

app.use('/auth', authRouter);
app.use('/posts', postsRouter);
app.use('/comments', commentsRouter);
app.use('/conversations', conversationsRouter);
app.use('/requests', requestsRouter);
app.use('/users', usersRouter);
app.use('/uploads', uploadsRouter);

app.get('/health', (req, res) => {
  res.json({ ok: true });
});

module.exports = app;
