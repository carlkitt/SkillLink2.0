const mongoose = require('mongoose');

const postSchema = new mongoose.Schema(
  {
    author: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    type: {
      type: String,
      enum: ['skill_showcase', 'wanted_post', 'announcement', 'availability', 'shop'],
      default: 'announcement'
    },
    title: { type: String, trim: true },
    body: { type: String, required: true, trim: true },
    images: [{ type: String }],
    skills: [{ type: String, trim: true }],
    category: { type: String, trim: true, default: '' },
    location: {
      type: {
        type: String,
        enum: ['Point'],
        default: 'Point'
      },
      coordinates: { type: [Number], default: [0, 0] }
    },
    likes: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
    comments: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Comment' }],
    shares: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
    parentPost: { type: mongoose.Schema.Types.ObjectId, ref: 'Post' },
    isPinned: { type: Boolean, default: false }
  },
  { timestamps: true }
);

postSchema.index({ location: '2dsphere' });

module.exports = mongoose.model('Post', postSchema);
