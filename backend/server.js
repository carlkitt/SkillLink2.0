const http = require('http');
const { Server } = require('socket.io');
const jwt = require('jsonwebtoken');
const app = require('./app');
const { registerMessageEvents } = require('./sockets/messageEvents');
const { registerPresenceHandlers } = require('./sockets/presence');

const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret';
const PORT = process.env.PORT || 4000;

const server = http.createServer(app);
const allowedSocketOrigins = (process.env.SOCKET_ORIGINS || 'http://localhost:3000')
  .split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);

const isLocalDevOrigin = (origin) => {
  if (!origin) return false;
  return /^(https?:\/\/(localhost|127\.0\.0\.1|\[::1\])(?::\d+)?)$/.test(origin);
};

const io = new Server(server, {
  path: '/socket.io',
  cors: {
    origin(origin, callback) {
      if (!origin || allowedSocketOrigins.includes(origin) || isLocalDevOrigin(origin)) {
        return callback(null, true);
      }
      return callback(new Error(`Origin ${origin} not allowed`));
    },
    methods: ['GET', 'POST']
  }
});

const messaging = io.of('/messaging');

messaging.use((socket, next) => {
  const auth = socket.handshake.auth || {};
  const tokenHeader = socket.handshake.headers?.authorization;
  const token = auth.token || (typeof tokenHeader === 'string' && tokenHeader.startsWith('Bearer ') ? tokenHeader.slice(7) : null);

  if (!token) {
    return next(new Error('Authentication required.'));
  }

  try {
    const payload = jwt.verify(token, JWT_SECRET);
    socket.user = payload;
    return next();
  } catch (error) {
    return next(new Error('Invalid or expired token.'));
  }
});

messaging.on('connection', (socket) => {
  registerPresenceHandlers(socket, messaging);
  registerMessageEvents(socket, messaging);
});

server.listen(PORT, () => {
  console.log(`SkillLink backend listening on port ${PORT}`);
});
