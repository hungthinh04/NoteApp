const express = require('express');
const router = express.Router();
const noteController = require('../controllers/note.controller');
const validate = require('../middleware/validate');
const noteValidation = require('../validations/note.validation');
const { protect } = require('../middleware/auth');

router.use(protect);

router
  .route('/')
  .get(noteController.getNotes)
  .post(validate(noteValidation.create), noteController.createNote);

router
  .route('/:id')
  .get(noteController.getNoteById)
  .put(validate(noteValidation.update), noteController.updateNote)
  .delete(noteController.deletePermanent);

router.patch('/:id/pin', noteController.togglePin);
router.patch('/:id/delete', noteController.deleteNote);
router.patch('/:id/restore', noteController.restoreNote);

// Export routes
const exportController = require('../controllers/export.controller');
router.get('/:id/export/md', exportController.exportMarkdown);
router.get('/:id/export/html', exportController.exportHTML);
router.get('/:id/export/pdf', exportController.exportPDF);

module.exports = router;

