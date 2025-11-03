const mongoose = require('mongoose');

const exampleSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Vui lòng nhập title'],
      trim: true,
      maxlength: [100, 'Title không được vượt quá 100 ký tự']
    },
    description: {
      type: String,
      trim: true,
      maxlength: [500, 'Description không được vượt quá 500 ký tự']
    },
    isActive: {
      type: Boolean,
      default: true
    }
  },
  {
    timestamps: true
  }
);

// Indexes
exampleSchema.index({ title: 1 });
exampleSchema.index({ createdAt: -1 });

module.exports = mongoose.model('Example', exampleSchema);

