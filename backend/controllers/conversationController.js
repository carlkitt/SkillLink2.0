async function listConversations(req, res, deps = {}) {
  try {
    const ConversationModel = deps.Conversation || require('../models/conversation');
    const conversations = await ConversationModel.find({ participants: req.user.sub })
      .populate({
        path: 'lastMessage',
        populate: { path: 'sender', select: 'name avatarUrl' }
      })
      .sort('-updatedAt')
      .lean()
      .exec();

    return res.status(200).json(conversations);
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
      (participant) => String(participant) === String(req.user.sub)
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

module.exports = {
  listConversations,
  getConversationMessages
};
