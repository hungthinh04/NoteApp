const express = require('express');
const router = express.Router();
const exampleController = require('../controllers/example.controller');
const validate = require('../middleware/validate');
const exampleValidation = require('../validations/example.validation');

// Routes
router
  .route('/')
  .get(exampleController.getAll)
  .post(validate(exampleValidation.create), exampleController.create);

router
  .route('/:id')
  .get(exampleController.getById)
  .put(validate(exampleValidation.update), exampleController.update)
  .delete(exampleController.delete);

module.exports = router;

