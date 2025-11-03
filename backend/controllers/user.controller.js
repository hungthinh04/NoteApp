const asyncHandler = require('../middleware/asyncHandler');
const User = require('../models/User');

// @desc    Cập nhật profile
// @route   PATCH /api/users/me
// @access  Private
exports.updateProfile = asyncHandler(async (req, res) => {
  const { name, theme, avatar } = req.body;

  const user = await User.findById(req.user._id);

  if (name) user.name = name;
  if (theme) user.theme = theme;
  if (avatar !== undefined) user.avatar = avatar;

  await user.save();

  res.status(200).json({
    status: 'success',
    data: {
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        theme: user.theme,
        avatar: user.avatar,
      },
    },
  });
});

