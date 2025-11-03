const express = require('express');
const router = express.Router();
const userController = require('../controllers/user.controller');
const { protect } = require('../middleware/auth');

router.use(protect);

router.patch('/me', userController.updateProfile);

module.exports = router;

