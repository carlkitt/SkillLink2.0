const mongoose = require('mongoose');

async function listConversations(req, res, deps = {}) {
  try {
    const ConversationModel = deps.Conversation || require('../models/conversation');
    const RequestModel = deps.Request || require('../models/request');

    const conversations = await ConversationModel.find({ participants: req.user.sub })
      .populate({ path: 'participants', select: 'name avatarUrl' })
      .populate({
        path: 'lastMessage',
        populate: { path: 'sender', select: 'name avatarUrl' }
      })
      .sort('-updatedAt')
      .lean()
      .exec();

    const items = await Promise.all(
      conversations.map(async (conversation) => {
        const participants = conversation.participants || [];
        const otherParticipant = participants.find(
          (participant) => String(participant._id) !== String(req.user.sub),
        );

        const name = conversation.isGroup
          ? conversation.title || 'Group Conversation'
          : otherParticipant?.name || 'Unknown';

        const avatarUrl = conversation.isGroup
          ? ''
          : otherParticipant?.avatarUrl ||
              'https://ui-avatars.com/api/?name=' + encodeURIComponent(name) + '&background=534AB7&color=ffffff';

        const latestMessage = conversation.lastMessage;
        const latestMessagePreview = latestMessage?.text || '';
        const latestMessageTime = latestMessage?.createdAt
          ? new Date(latestMessage.createdAt).toISOString()
          : new Date(conversation.updatedAt || Date.now()).toISOString();

        const applicationRequest = await RequestModel.findOne({
          type: 'application',
          requester: req.user.sub,
          recipient: otherParticipant?._id || null,
        })
          .sort('-createdAt')
          .lean()
          .exec();

        const hireRequest = await RequestModel.findOne({
          type: 'hire',
          recipient: req.user.sub,
          requester: otherParticipant?._id || null,
        })
          .sort('-createdAt')
          .lean()
          .exec();

        return {
          id: String(conversation._id),
          name,
          avatarUrl,
          isGroup: conversation.isGroup,
          isArchived: Boolean(conversation.isArchived),
          hasUnread: Boolean(conversation.unreadCount && conversation.unreadCount > 0),
          latestMessagePreview,
          latestMessageTime,
          presenceText: 'Active now',
          hireRequests: hireRequest
            ? [
                {
                  id: String(hireRequest._id),
                  recipientName: '',
                  status: hireRequest.status,
                  skillTag: hireRequest.skill || '',
                  description: hireRequest.message || '',
                  postId: hireRequest.post ? String(hireRequest.post) : ''
                }
              ]
            : [],
          applicationRequest: applicationRequest
            ? {
                id: String(applicationRequest._id),
                recipientName: otherParticipant?.name ?? '',
                status: applicationRequest.status,
                skillTag: applicationRequest.skill || '',
                description: applicationRequest.message || '',
                postId: applicationRequest.post ? String(applicationRequest.post) : ''
              }
            : null,
        };
      }),
    );

    return res.status(200).json(items);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function getConversationMessages(req, res, deps = {}) {
  try {
    const ConversationModel = deps.Conversation || require('../models/conversation');
    const MessageModel = deps.Message || require('../models/message');

    const conversation = await ConversationModel.findById(req.params.id).lean().exec();
    if (!conversation) {
      return res.status(404).json({ message: 'Conversation not found.' });
    }

    const isParticipant = (conversation.participants || []).some(
      (participant) => String(participant) === String(req.user.sub),
    );

    if (!isParticipant) {
      return res.status(403).json({ message: 'Forbidden.' });
    }

    const messages = await MessageModel.find({ conversation: req.params.id })
      .populate({ path: 'sender', select: 'name avatarUrl' })
      .sort('createdAt')
      .lean()
      .exec();

    return res.status(200).json(messages);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'An unexpected server error occurred.' });
  }
}

async function sendMessage(req, res, deps = {}) {
  try {
    const ConversationModel = deps.Conversation || require('../models/conversation');
    const MessageModel = deps.Message || require('../models/message');
    const conversationId = req.params.id;
    const text = req.body.text || '';
    const attachments = Array.isArray(req.body.attachments) ? req.body.attachments : [];
    const imageUrl = req.body.imageUrl || '';

    const conversation = await ConversationModel.findById(conversationId).lean().exec();
    if (!conversation) {
      return res.status(404).json({ message: 'Conversation not found.' });
    }

    if (!conversation.participants.some((participant) => String(participant) === String(req.user.sub))) {
      return res.status(403).json({ message: 'Forbidden.' });
    }

    const recipient = conversation.participants.find(
      (participant) => String(participant) !== String(req.user.sub),
    );

    const message = await MessageModel.create({
      conversation: conversationId,
      sender: req.user.sub,
      recipient,
      text,
      attachments,
      imageUrl,
      status: 'sent',
    });

    await ConversationModel.findByIdAndUpdate(conversationId, {
      lastMessage: message._id,
      $inc: { unreadCount: 1 }
    }).exec();

    const enriched = await MessageModel.findById(message._id)
      .populate({ path: 'sender', select: 'name avatarUrl' })
      .lean()
      .exec();

    return res.status(201).json(enriched);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'Unable to send message.' });
  }
}

async function markMessagesRead(req, res, deps = {}) {
  try {
    const ConversationModel = deps.Conversation || require('../models/conversation');
    const MessageModel = deps.Message || require('../models/message');
    const conversationId = req.params.id;

    const conversation = await ConversationModel.findById(conversationId).lean().exec();
    if (!conversation) {
      return res.status(404).json({ message: 'Conversation not found.' });
    }

    if (!conversation.participants.some((participant) => String(participant) === String(req.user.sub))) {
      return res.status(403).json({ message: 'Forbidden.' });
    }

    const result = await MessageModel.updateMany(
      {
        conversation: conversationId,
        sender: { $ne: req.user.sub },
        status: { $in: ['sent', 'delivered'] }
      },
      {
        status: 'read',
        isRead: true
      }
    ).exec();

    const decrement = Math.max(0, result.modifiedCount || 0);
    if (decrement > 0) {
      await ConversationModel.findByIdAndUpdate(conversationId, {
        $inc: { unreadCount: -decrement }
      }).exec();
    }

    return res.status(200).json({ updated: decrement });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'Unable to update read status.' });
  }
}

async function archiveConversation(req, res, deps = {}) {
  try {
    const ConversationModel = deps.Conversation || require('../models/conversation');
    const conversationId = req.params.id;

    const conversation = await ConversationModel.findById(conversationId).lean().exec();
    if (!conversation) {
      return res.status(404).json({ message: 'Conversation not found.' });
    }

    if (!conversation.participants.some((participant) => String(participant) === String(req.user.sub))) {
      return res.status(403).json({ message: 'Forbidden.' });
    }

    const archived = await ConversationModel.findByIdAndUpdate(
      conversationId,
      { isArchived: true },
      { new: true }
    )
      .lean()
      .exec();

    return res.status(200).json(archived);
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'Unable to archive conversation.' });
  }
}

async function findOrCreateConversation(req, res, deps = {}) {
  try {
    const ConversationModel = deps.Conversation || require('../models/conversation');
    const UserModel = deps.User || require('../models/user');
    const otherUserId = String(req.body.userId || req.body.otherUserId || '');

    if (!otherUserId) {
      return res.status(400).json({ message: 'Missing other user id.' });
    }

    if (String(otherUserId) === String(req.user.sub)) {
      return res.status(400).json({ message: 'Cannot start a conversation with yourself.' });
    }

    const existingConversation = await ConversationModel.findOne({
      isGroup: false,
      participants: { $all: [req.user.sub, otherUserId], $size: 2 }
    })
      .populate({ path: 'participants', select: 'name avatarUrl username' })
      .populate({ path: 'lastMessage', populate: { path: 'sender', select: 'name avatarUrl' } })
      .lean()
      .exec();

    if (existingConversation) {
      return res.status(200).json({
        id: String(existingConversation._id),
        participants: existingConversation.participants,
        isGroup: existingConversation.isGroup,
        isArchived: Boolean(existingConversation.isArchived),
        unreadCount: existingConversation.unreadCount || 0,
        lastMessage: existingConversation.lastMessage,
        updatedAt: existingConversation.updatedAt,
      });
    }

    const otherUser = await UserModel.findById(otherUserId).lean().exec();
    if (!otherUser) {
      return res.status(404).json({ message: 'User not found.' });
    }

    const conversation = await ConversationModel.create({
      participants: [req.user.sub, otherUserId],
      isGroup: false,
      unreadCount: 0,
    });

    await UserModel.updateMany(
      { _id: { $in: [req.user.sub, otherUserId] } },
      { $addToSet: { conversations: conversation._id } }
    ).exec();

    return res.status(201).json({
      id: String(conversation._id),
      participants: [
        { _id: String(req.user.sub) },
        { _id: String(otherUserId) }
      ],
      isGroup: false,
      isArchived: false,
      unreadCount: 0,
      lastMessage: null,
      updatedAt: conversation.updatedAt,
    });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'Unable to start conversation.' });
  }
}

module.exports = {
  listConversations,
  getConversationMessages,
  sendMessage,
  markMessagesRead,
  archiveConversation,
  findOrCreateConversation
};
