const MessageModel = require('../models/message');
const ConversationModel = require('../models/conversation');

function buildMessagePayload(message) {
  return {
    id: String(message._id),
    conversation: String(message.conversation),
    sender: message.sender,
    text: message.text,
    attachments: message.attachments || [],
    status: message.status,
    createdAt: message.createdAt,
    updatedAt: message.updatedAt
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
    return socket.emit('message:error', { message: 'Invalid conversation.' });
  }

  const message = await Message.create({
    conversation: conversationId,
    sender: senderId,
    text: payload.text || '',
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

  const response = buildMessagePayload(enriched);
  io.to(`conversation:${conversationId}`).emit('message:sent', response);

  const recipients = conversation.participants.filter((id) => String(id) !== String(senderId));
  recipients.forEach((userId) => {
    const roomKey = `user:${userId}`;
    if (io.sockets.adapter.rooms.has(roomKey)) {
      io.to(roomKey).emit('message:delivered', response);
    }
  });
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
    return socket.emit('message:error', { message: 'Invalid conversation.' });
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

  io.to(`conversation:${conversationId}`).emit('message:read', {
    conversation: conversationId,
    count: updated.modifiedCount
  });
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

  socket.on('message:send', async (payload) => {
    try {
      await handleSendMessage(socket, io, payload);
    } catch (error) {
      console.error(error);
      socket.emit('message:error', { message: 'Unable to send message.' });
    }
  });

  socket.on('message:read', async (payload) => {
    try {
      await handleMessageRead(socket, io, payload);
    } catch (error) {
      console.error(error);
      socket.emit('message:error', { message: 'Unable to update read status.' });
    }
  });
}

module.exports = { registerMessageEvents, handleSendMessage, handleMessageRead };
