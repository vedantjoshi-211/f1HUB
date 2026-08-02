const express = require('express');
const router = express.Router();
const { authMiddleware } = require('../middleware/authMiddleware');

/**
 * POST /api/auth/verify
 * Verify a Firebase ID token (used by the frontend to confirm login)
 */
router.post('/verify', authMiddleware, (req, res) => {
  res.json({
    success: true,
    user: {
      uid: req.user.uid,
      email: req.user.email,
    },
  });
});

module.exports = router;
