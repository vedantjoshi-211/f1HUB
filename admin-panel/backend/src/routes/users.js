const express = require('express');
const router = express.Router();
const { authMiddleware } = require('../middleware/authMiddleware');
const User = require('../models/User');
const { validateUserRegister } = require('../middleware/validationMiddleware');

/**
 * POST /api/users/register
 * Called from Flutter app on launch to register/update FCM token.
 * This endpoint is PUBLIC (no auth required — called from app).
 * Rate-limited separately (see index.js publicLimiter).
 */
router.post('/register', (req, res, next) => {
  // Apply the stricter public rate limiter (set on app in index.js)
  const limiter = req.app.get('publicLimiter');
  if (limiter) return limiter(req, res, next);
  next();
}, validateUserRegister, async (req, res) => {
  try {
    const { fcmToken, email, platform, deviceModel, appVersion } = req.body;

    // Upsert: create or update existing token
    const updateData = {
      fcmToken,
      platform: platform || 'unknown',
      deviceModel,
      appVersion,
      lastActive: new Date(),
      isActive: true,
    };
    if (email !== undefined) {
      updateData.email = email;
    }

    const user = await User.findOneAndUpdate(
      { fcmToken },
      updateData,
      { upsert: true, new: true, setDefaultsOnInsert: true }
    );

    res.json({ success: true, userId: user._id });
  } catch (error) {
    res.status(500).json({ error: 'Registration failed' });
  }
});

/**
 * POST /api/users/deregister
 * Called from Flutter app on sign-out to remove FCM token.
 * Prevents notifications being delivered after sign-out.
 * This endpoint is PUBLIC (called from app on sign-out, no auth token at that point).
 */
router.post('/deregister', (req, res, next) => {
  const limiter = req.app.get('publicLimiter');
  if (limiter) return limiter(req, res, next);
  next();
}, async (req, res) => {
  try {
    const { fcmToken } = req.body;
    if (!fcmToken || typeof fcmToken !== 'string' || fcmToken.length > 512) {
      return res.status(400).json({ error: 'Valid FCM token is required' });
    }

    await User.findOneAndUpdate(
      { fcmToken },
      { isActive: false, lastActive: new Date() }
    );

    // Always return success — even if token not found (idempotent)
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ error: 'Deregistration failed' });
  }
});

/**
 * GET /api/users
 * List registered users (admin only)
 */
router.get('/', authMiddleware, async (req, res) => {
  try {
    const page = Math.max(1, parseInt(req.query.page) || 1);
    const limit = Math.min(parseInt(req.query.limit) || 50, 200);
    const skip = (page - 1) * limit;

    const [users, total] = await Promise.all([
      User.find().sort({ lastActive: -1 }).skip(skip).limit(limit).lean(),
      User.countDocuments(),
    ]);

    // Platform breakdown
    const platformStats = await User.aggregate([
      { $group: { _id: '$platform', count: { $sum: 1 } } },
    ]);

    res.json({
      users,
      platformStats,
      pagination: { page, limit, total, pages: Math.ceil(total / limit) },
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch users' });
  }
});

/**
 * GET /api/users/stats
 * User statistics
 */
router.get('/stats', authMiddleware, async (req, res) => {
  try {
    const sevenDaysAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
    const [activeThisWeek, platformStats] = await Promise.all([
      User.countDocuments({ lastActive: { $gte: sevenDaysAgo } }),
      User.aggregate([{ $group: { _id: '$platform', count: { $sum: 1 } } }]),
    ]);

    let total = 0;
    try {
      const admin = require('firebase-admin');
      if (admin.apps.length > 0) {
        const listUsersResult = await admin.auth().listUsers();
        total = listUsersResult.users.length;
      } else {
        const emails = await User.distinct('email', { email: { $ne: null } });
        total = emails.length;
      }
    } catch (e) {
      console.warn('Could not fetch firebase users count', e.message);
      const emails = await User.distinct('email', { email: { $ne: null } });
      total = emails.length;
    }

    res.json({ total, activeThisWeek, platformStats });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch stats' });
  }
});

/**
 * DELETE /api/users/:id
 * Remove a user token
 */
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    if (!/^[a-f\d]{24}$/i.test(req.params.id)) {
      return res.status(400).json({ error: 'Invalid user ID format' });
    }
    await User.findByIdAndDelete(req.params.id);
    res.json({ message: 'User token removed' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to remove user' });
  }
});

module.exports = router;
