const asyncHandler = require('../middleware/asyncHandler');
const Example = require('../models/Example');

// @desc    Lấy tất cả examples
// @route   GET /api/examples
// @access  Public
exports.getAll = asyncHandler(async (req, res) => {
  const examples = await Example.find().sort('-createdAt');

  res.status(200).json({
    status: 'success',
    results: examples.length,
    data: examples
  });
});

// @desc    Lấy một example theo ID
// @route   GET /api/examples/:id
// @access  Public
exports.getById = asyncHandler(async (req, res) => {
  const example = await Example.findById(req.params.id);

  if (!example) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy example'
    });
  }

  res.status(200).json({
    status: 'success',
    data: example
  });
});

// @desc    Tạo mới example
// @route   POST /api/examples
// @access  Public
exports.create = asyncHandler(async (req, res) => {
  const example = await Example.create(req.body);

  res.status(201).json({
    status: 'success',
    data: example
  });
});

// @desc    Cập nhật example
// @route   PUT /api/examples/:id
// @access  Public
exports.update = asyncHandler(async (req, res) => {
  const example = await Example.findByIdAndUpdate(
    req.params.id,
    req.body,
    {
      new: true,
      runValidators: true
    }
  );

  if (!example) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy example'
    });
  }

  res.status(200).json({
    status: 'success',
    data: example
  });
});

// @desc    Xóa example
// @route   DELETE /api/examples/:id
// @access  Public
exports.delete = asyncHandler(async (req, res) => {
  const example = await Example.findByIdAndDelete(req.params.id);

  if (!example) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy example'
    });
  }

  res.status(200).json({
    status: 'success',
    message: 'Đã xóa thành công',
    data: null
  });
});

