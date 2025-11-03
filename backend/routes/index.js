const express = require('express');
const router = express.Router();

// Import routes
const authRoutes = require('./auth.routes');
const noteRoutes = require('./note.routes');
const tagRoutes = require('./tag.routes');
const userRoutes = require('./user.routes');

// Routes
router.use('/auth', authRoutes);
router.use('/notes', noteRoutes);
router.use('/tags', tagRoutes);
router.use('/users', userRoutes);

// API Info
router.get('/', (req, res) => {
  res.json({
    status: 'success',
    message: 'Notebook API đang hoạt động',
    version: '1.0.0',
    endpoints: {
      auth: '/api/auth',
      notes: '/api/notes',
      tags: '/api/tags',
    },
  });
});

module.exports = router;

