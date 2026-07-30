const http = require('http');
const { Server } = require('socket.io');
const jwt = require('jsonwebtoken');
const app = require('./app');
const { registerMessageEvents } = require('./sockets/messageEvents');
const { registerPresenceHandlers } = require('./sockets/presence');

const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret';
const PORT = process.env.PORT || 4000;

const server = http.createServer(app);
const io = new Server(server, {
  path: '/socket.io',
  cors: {
    origin: '*',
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
