const express = require('express');
const router = express.Router();
const tagController = require('../controllers/tag.controller');
const { protect } = require('../middleware/auth');

router.use(protect);

router.route('/').get(tagController.getTags).post(tagController.createTag);
router.route('/:id').patch(tagController.updateTag).delete(tagController.deleteTag);

module.exports = router;

