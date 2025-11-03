const asyncHandler = require('../middleware/asyncHandler');
const Note = require('../models/Note');
const Tag = require('../models/Tag');
const { getIO } = require('../utils/socket');

// @desc    Lấy tất cả notes của user
// @route   GET /api/notes
// @access  Private
exports.getNotes = asyncHandler(async (req, res) => {
  const { search, tag, trash, pinned } = req.query;
  const query = { user: req.user._id, isDeleted: trash === 'true' };

  // Search
  if (search) {
    query.$text = { $search: search };
  }

  // Filter by tag
  if (tag) {
    const tagDoc = await Tag.findOne({ user: req.user._id, name: tag });
    if (tagDoc) {
      query.tags = tagDoc._id;
    }
  }

  // Filter pinned
  if (pinned === 'true') {
    query.isPinned = true;
  }

  let notes = await Note.find(query)
    .populate('tags', 'name color')
    .sort({ isPinned: -1, lastEdited: -1 });

  // Nếu có search, sort theo relevance
  if (search) {
    notes = notes.sort({ score: { $meta: 'textScore' } });
  }

  res.status(200).json({
    status: 'success',
    results: notes.length,
    data: notes,
  });
});

// @desc    Lấy một note theo ID
// @route   GET /api/notes/:id
// @access  Private
exports.getNoteById = asyncHandler(async (req, res) => {
  const note = await Note.findOne({
    _id: req.params.id,
    user: req.user._id,
  }).populate('tags', 'name color');

  if (!note) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy ghi chú',
    });
  }

  res.status(200).json({
    status: 'success',
    data: note,
  });
});

// @desc    Tạo note mới
// @route   POST /api/notes
// @access  Private
exports.createNote = asyncHandler(async (req, res) => {
  const { title, content, tags } = req.body;

  // Xử lý tags
  let tagIds = [];
  if (tags && tags.length > 0) {
    for (const tagName of tags) {
      let tag = await Tag.findOne({ user: req.user._id, name: tagName.toLowerCase() });
      if (!tag) {
        tag = await Tag.create({
          user: req.user._id,
          name: tagName.toLowerCase(),
        });
      }
      tagIds.push(tag._id);
    }
  }

  const note = await Note.create({
    user: req.user._id,
    title: title || 'Untitled',
    content: content || '',
    tags: tagIds,
  });

  await note.populate('tags', 'name color');

  // Emit socket event
  try {
    const io = getIO();
    io.to(`user_${req.user._id}`).emit('note:created', note);
  } catch (e) {
    // Socket not initialized
  }

  res.status(201).json({
    status: 'success',
    data: note,
  });
});

// @desc    Cập nhật note
// @route   PUT /api/notes/:id
// @access  Private
exports.updateNote = asyncHandler(async (req, res) => {
  const { title, content, tags } = req.body;

  let note = await Note.findOne({
    _id: req.params.id,
    user: req.user._id,
  });

  if (!note) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy ghi chú',
    });
  }

  // Xử lý tags
  if (tags !== undefined) {
    let tagIds = [];
    if (tags.length > 0) {
      for (const tagName of tags) {
        let tag = await Tag.findOne({ user: req.user._id, name: tagName.toLowerCase() });
        if (!tag) {
          tag = await Tag.create({
            user: req.user._id,
            name: tagName.toLowerCase(),
          });
        }
        tagIds.push(tag._id);
      }
    }
    note.tags = tagIds;
  }

  if (title !== undefined) note.title = title || 'Untitled';
  if (content !== undefined) note.content = content || '';

  await note.save();
  await note.populate('tags', 'name color');

  // Emit socket event
  try {
    const io = getIO();
    io.to(`user_${req.user._id}`).emit('note:updated', note);
  } catch (e) {
    // Socket not initialized
  }

  res.status(200).json({
    status: 'success',
    data: note,
  });
});

// @desc    Pin/Unpin note
// @route   PATCH /api/notes/:id/pin
// @access  Private
exports.togglePin = asyncHandler(async (req, res) => {
  const note = await Note.findOne({
    _id: req.params.id,
    user: req.user._id,
  });

  if (!note) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy ghi chú',
    });
  }

  note.isPinned = !note.isPinned;
  await note.save();

  res.status(200).json({
    status: 'success',
    data: note,
  });
});

// @desc    Xóa note (soft delete)
// @route   PATCH /api/notes/:id/delete
// @access  Private
exports.deleteNote = asyncHandler(async (req, res) => {
  const note = await Note.findOne({
    _id: req.params.id,
    user: req.user._id,
  });

  if (!note) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy ghi chú',
    });
  }

  note.isDeleted = true;
  note.deletedAt = new Date();
  await note.save();

  res.status(200).json({
    status: 'success',
    message: 'Đã chuyển vào thùng rác',
    data: note,
  });
});

// @desc    Khôi phục note
// @route   PATCH /api/notes/:id/restore
// @access  Private
exports.restoreNote = asyncHandler(async (req, res) => {
  const note = await Note.findOne({
    _id: req.params.id,
    user: req.user._id,
    isDeleted: true,
  });

  if (!note) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy ghi chú trong thùng rác',
    });
  }

  note.isDeleted = false;
  note.deletedAt = null;
  await note.save();

  res.status(200).json({
    status: 'success',
    message: 'Đã khôi phục ghi chú',
    data: note,
  });
});

// @desc    Xóa vĩnh viễn
// @route   DELETE /api/notes/:id
// @access  Private
exports.deletePermanent = asyncHandler(async (req, res) => {
  const note = await Note.findOne({
    _id: req.params.id,
    user: req.user._id,
  });

  if (!note) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy ghi chú',
    });
  }

  await Note.findByIdAndDelete(req.params.id);

  res.status(200).json({
    status: 'success',
    message: 'Đã xóa vĩnh viễn',
  });
});

