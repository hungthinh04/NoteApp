const mongoose = require('mongoose');

const noteSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    title: {
      type: String,
      trim: true,
      default: 'Untitled',
    },
    content: {
      type: String,
      default: '',
    },
    contentPreview: {
      type: String,
      default: '',
    },
    tags: [
      {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Tag',
      },
    ],
    isPinned: {
      type: Boolean,
      default: false,
    },
    isDeleted: {
      type: Boolean,
      default: false,
    },
    deletedAt: {
      type: Date,
      default: null,
    },
    wordCount: {
      type: Number,
      default: 0,
    },
    lastEdited: {
      type: Date,
      default: Date.now,
    },
  },
  {
    timestamps: true,
  }
);

// Tự động cập nhật contentPreview và wordCount
noteSchema.pre('save', function (next) {
  if (this.isModified('content')) {
    // Tạo preview từ 150 ký tự đầu
    this.contentPreview = this.content.substring(0, 150).trim();
    // Đếm từ
    const text = this.content.replace(/[#*`_~\[\]()]/g, '').trim();
    this.wordCount = text ? text.split(/\s+/).length : 0;
    this.lastEdited = new Date();
  }
  next();
});

// Indexes cho search
noteSchema.index({ user: 1, isDeleted: 1, isPinned: -1, createdAt: -1 });
noteSchema.index({ user: 1, tags: 1 });
noteSchema.index({ title: 'text', content: 'text' }); // Text search index

module.exports = mongoose.model('Note', noteSchema);

