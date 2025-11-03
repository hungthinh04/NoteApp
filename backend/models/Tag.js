const mongoose = require('mongoose');

const tagSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    name: {
      type: String,
      required: [true, 'Vui lòng nhập tên tag'],
      trim: true,
      lowercase: true,
    },
    color: {
      type: String,
      default: '#3b82f6', // Blue default
      match: [/^#[0-9A-F]{6}$/i, 'Màu không hợp lệ'],
    },
    noteCount: {
      type: Number,
      default: 0,
    },
  },
  {
    timestamps: true,
  }
);

// Unique tag name per user
tagSchema.index({ user: 1, name: 1 }, { unique: true });

module.exports = mongoose.model('Tag', tagSchema);

