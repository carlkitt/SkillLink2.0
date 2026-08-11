const MessageModel = require('../models/message');
const ConversationModel = require('../models/conversation');

function buildMessagePayload(message, tempId = null) {
  return {
    id: String(message._id),
    conversation: String(message.conversation),
    sender: message.sender,
    text: message.text,
    imageUrl: message.imageUrl || '',
    attachments: message.attachments || [],
    status: message.status,
    isRead: message.isRead,
    createdAt: message.createdAt,
    updatedAt: message.updatedAt,
    tempId: tempId || null,
  };
}

async function handleSendMessage(socket, io, payload, deps = {}) {
  const Message = deps.Message || payload.deps?.Message || MessageModel;
  const Conversation = deps.Conversation || payload.deps?.Conversation || ConversationModel;
  const senderId = socket.user.sub;
  const conversationId = payload.conversation;

  const conversation = await Conversation.findById(conversationId).lean().exec();
  if (
    !conversation ||
    !(conversation.participants || []).some((participant) => String(participant) === String(senderId))
  ) {
    throw new Error('Invalid conversation.');
  }

  const recipient = (conversation.participants || []).find(
    (participant) => String(participant) !== String(senderId),
  );

  const message = await Message.create({
    conversation: conversationId,
    sender: senderId,
    recipient,
    text: payload.text || '',
    imageUrl: payload.imageUrl || '',
    attachments: payload.attachments || [],
    status: 'sent'
  });

  await Conversation.findByIdAndUpdate(conversationId, {
    lastMessage: message._id,
    $inc: { unreadCount: 1 }
  }).exec();

  const enriched = await Message.findById(message._id)
    .populate({ path: 'sender', select: 'name avatarUrl' })
    .lean()
    .exec();

  const response = buildMessagePayload(enriched, payload.tempId);
  io.to(`conversation:${conversationId}`).emit('message:sent', response);
  io.to(`conversation:${conversationId}`).emit('receiveMessage', response);

  const recipients = (conversation.participants || []).filter(
    (id) => String(id) !== String(senderId),
  );
  recipients.forEach((userId) => {
    const roomKey = `user:${userId}`;
    const deliveredPayload = response;
    io.to(roomKey).emit('message:delivered', deliveredPayload);
    io.to(roomKey).emit('messageDelivered', deliveredPayload);
  });

  return response;
}

async function handleMessageRead(socket, io, payload, deps = {}) {
  const Message = deps.Message || payload.deps?.Message || MessageModel;
  const Conversation = deps.Conversation || payload.deps?.Conversation || ConversationModel;
  const conversationId = payload.conversation;

  const conversation = await Conversation.findById(conversationId).lean().exec();
  if (
    !conversation ||
    !(conversation.participants || []).some((participant) => String(participant) === String(socket.user.sub))
  ) {
    throw new Error('Invalid conversation.');
  }

  const updated = await Message.updateMany(
    {
      conversation: conversationId,
      sender: { $ne: socket.user.sub },
      status: { $in: ['sent', 'delivered'] }
    },
    {
      status: 'read',
      isRead: true
    }
  ).exec();

  const decrement = Math.max(0, updated.modifiedCount || 0);
  if (decrement > 0) {
    await Conversation.findByIdAndUpdate(conversationId, {
      $inc: { unreadCount: -decrement }
    }).exec();
  }

  const payloadOut = {
    conversation: conversationId,
    count: updated.modifiedCount,
  };

  io.to(`conversation:${conversationId}`).emit('message:read', payloadOut);
  io.to(`conversation:${conversationId}`).emit('messageRead', payloadOut);
  return payloadOut;
}

function registerMessageEvents(socket, io) {
  socket.on('conversation:join', async (payload) => {
    try {
      const conversationId = payload?.conversation;
      const conversation = await ConversationModel.findById(conversationId).lean().exec();
      if (
        conversation &&
        (conversation.participants || []).some((participant) => String(participant) === String(socket.user.sub))
      ) {
        socket.join(`conversation:${conversationId}`);
        socket.emit('conversation:joined', { conversation: conversationId });
      } else {
        socket.emit('message:error', { message: 'Unable to join conversation.' });
      }
    } catch (error) {
      console.error(error);
      socket.emit('message:error', { message: 'Unable to join conversation.' });
    }
  });

  socket.on('conversation:leave', (payload) => {
    const conversationId = payload?.conversation;
    if (conversationId) {
      socket.leave(`conversation:${conversationId}`);
    }
  });

  const handleSend = async (payload, callback) => {
    try {
      const response = await handleSendMessage(socket, io, payload);
      if (typeof callback === 'function') {
        callback({ status: 'ok', message: 'Message sent.', tempId: payload.tempId, id: response.id });
      }
    } catch (error) {
      console.error(error);
      if (typeof callback === 'function') {
        callback({ status: 'error', message: error.message || 'Unable to send message.' });
      }
      socket.emit('message:error', { message: 'Unable to send message.' });
    }
  };

  socket.on('message:send', handleSend);
  socket.on('sendMessage', handleSend);

  const handleRead = async (payload, callback) => {
    try {
      const response = await handleMessageRead(socket, io, payload);
      if (typeof callback === 'function') {
        callback({ status: 'ok', message: 'Messages marked read.', count: response.count });
      }
    } catch (error) {
      console.error(error);
      if (typeof callback === 'function') {
        callback({ status: 'error', message: error.message || 'Unable to update read status.' });
      }
      socket.emit('message:error', { message: 'Unable to update read status.' });
    }
  };

  socket.on('message:read', handleRead);
  socket.on('readMessage', handleRead);

  socket.on('typing', (payload) => {
    const conversationId = payload?.conversation;
    if (!conversationId) return;
    socket.to(`conversation:${conversationId}`).emit('typing', {
      conversation: conversationId,
      userId: socket.user.sub,
    });
  });

  socket.on('stopTyping', (payload) => {
    const conversationId = payload?.conversation;
    if (!conversationId) return;
    socket.to(`conversation:${conversationId}`).emit('stopTyping', {
      conversation: conversationId,
      userId: socket.user.sub,
    });
  });
}

module.exports = { registerMessageEvents, handleSendMessage, handleMessageRead };
