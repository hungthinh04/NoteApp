const asyncHandler = require('../middleware/asyncHandler');
const Tag = require('../models/Tag');
const Note = require('../models/Note');

// @desc    Lấy tất cả tags
// @route   GET /api/tags
// @access  Private
exports.getTags = asyncHandler(async (req, res) => {
  const tags = await Tag.find({ user: req.user._id }).sort({ name: 1 });

  res.status(200).json({
    status: 'success',
    results: tags.length,
    data: tags,
  });
});

// @desc    Tạo tag mới
// @route   POST /api/tags
// @access  Private
exports.createTag = asyncHandler(async (req, res) => {
  const { name, color } = req.body;

  // Kiểm tra tag đã tồn tại
  const existingTag = await Tag.findOne({
    user: req.user._id,
    name: name.toLowerCase(),
  });

  if (existingTag) {
    return res.status(400).json({
      status: 'error',
      message: 'Tag đã tồn tại',
    });
  }

  const tag = await Tag.create({
    user: req.user._id,
    name: name.toLowerCase(),
    color: color || '#3b82f6',
  });

  res.status(201).json({
    status: 'success',
    data: tag,
  });
});

// @desc    Cập nhật tag
// @route   PATCH /api/tags/:id
// @access  Private
exports.updateTag = asyncHandler(async (req, res) => {
  const { name, color } = req.body;

  const tag = await Tag.findOne({
    _id: req.params.id,
    user: req.user._id,
  });

  if (!tag) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy tag',
    });
  }

  if (name) tag.name = name.toLowerCase();
  if (color) tag.color = color;

  await tag.save();

  res.status(200).json({
    status: 'success',
    data: tag,
  });
});

// @desc    Xóa tag
// @route   DELETE /api/tags/:id
// @access  Private
exports.deleteTag = asyncHandler(async (req, res) => {
  const tag = await Tag.findOne({
    _id: req.params.id,
    user: req.user._id,
  });

  if (!tag) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy tag',
    });
  }

  // Xóa tag khỏi tất cả notes
  await Note.updateMany(
    { user: req.user._id, tags: tag._id },
    { $pull: { tags: tag._id } }
  );

  await Tag.findByIdAndDelete(req.params.id);

  res.status(200).json({
    status: 'success',
    message: 'Đã xóa tag',
  });
});

