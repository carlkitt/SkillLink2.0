const mongoose = require('mongoose');

const requestSchema = new mongoose.Schema(
  {
    type: {
      type: String,
      enum: ['application', 'hire'],
      required: true
    },
    requester: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    recipient: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    post: { type: mongoose.Schema.Types.ObjectId, ref: 'Post' },
    message: { type: String, default: '' },
    status: {
      type: String,
      enum: ['pending', 'viewed', 'accepted', 'declined'],
      default: 'pending'
    },
    skill: { type: String, default: '' }
  },
  { timestamps: true }
);

requestSchema.index(
  { type: 1, requester: 1, post: 1 },
  { unique: true, partialFilterExpression: { post: { $exists: true, $ne: null } } }
);

module.exports = mongoose.model('Request', requestSchema);
