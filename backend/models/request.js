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

module.exports = mongoose.model('Request', requestSchema);
