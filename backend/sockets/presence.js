const userSockets = new Map();

function addUserSocket(userId, socketId) {
  const sockets = userSockets.get(userId) || new Set();
  sockets.add(socketId);
  userSockets.set(userId, sockets);
}

function removeUserSocket(userId, socketId) {
  const sockets = userSockets.get(userId);
  if (!sockets) {
    return false;
  }

  sockets.delete(socketId);
  if (sockets.size === 0) {
    userSockets.delete(userId);
    return true;
  }

  userSockets.set(userId, sockets);
  return false;
}

function isUserOnline(userId) {
  return userSockets.has(userId);
}

function registerPresenceHandlers(socket, io) {
  addUserSocket(socket.user.sub, socket.id);
  socket.join(`user:${socket.user.sub}`);

  io.emit('presence:update', {
    userId: socket.user.sub,
    online: true
  });

  socket.on('disconnect', () => {
    const wentOffline = removeUserSocket(socket.user.sub, socket.id);
    if (wentOffline) {
      io.emit('presence:update', {
        userId: socket.user.sub,
        online: false
      });
    }
  });
}

module.exports = {
  registerPresenceHandlers,
  isUserOnline
};
