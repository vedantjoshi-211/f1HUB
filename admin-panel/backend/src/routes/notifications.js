const express = require('express');
const router = express.Router();
const { authMiddleware } = require('../middleware/authMiddleware');
const Notification = require('../models/Notification');
const { sendNotification } = require('../services/fcmService');
const { validateNotificationSend } = require('../middleware/validationMiddleware');

/**
 * GET /api/notifications/public
 * Public endpoint to fetch broadcast notifications for the Flutter app history
 */
router.get('/public', async (req, res) => {
  try {
    const page = Math.max(1, parseInt(req.query.page) || 1);
    const limit = Math.min(parseInt(req.query.limit) || 20, 100);
    const skip = (page - 1) * limit;

    // Only fetch global broadcasts that were successfully sent
    const filter = { target: 'all', status: 'sent' };

    const notifications = await Notification.find(filter)
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .lean();

    res.json({ notifications });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch notifications' });
  }
});

// All routes below require authentication
router.use(authMiddleware);

/**
 * GET /api/notifications
 * Get notification history (paginated)
 */
router.get('/', async (req, res) => {
  try {
    const page = Math.max(1, parseInt(req.query.page) || 1);
    const limit = Math.min(parseInt(req.query.limit) || 10, 100);
    const skip = (page - 1) * limit;

    const [notifications, total] = await Promise.all([
      Notification.find()
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .populate('linkedNewsId', 'title category')
        .lean(),
      Notification.countDocuments(),
    ]);

    res.json({
      notifications,
      pagination: { page, limit, total, pages: Math.ceil(total / limit) },
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch notifications' });
  }
});

/**
 * GET /api/notifications/stats
 * Notification statistics
 */
router.get('/stats', async (req, res) => {
  try {
    const [total, sent, failed, last7Days] = await Promise.all([
      Notification.countDocuments(),
      Notification.countDocuments({ status: 'sent' }),
      Notification.countDocuments({ status: 'failed' }),
      Notification.countDocuments({
        createdAt: { $gte: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000) },
      }),
    ]);

    res.json({ total, sent, failed, last7Days });
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch stats' });
  }
});

/**
 * POST /api/notifications/send
 * Send a manual push notification
 */
router.post('/send', validateNotificationSend, async (req, res) => {
  try {
    const {
      title,
      body,
      imageUrl,
      navigationRoute,
      target,
    } = req.body;

    // Save to DB first (as pending)
    const notification = await Notification.create({
      title,
      body,
      imageUrl,
      navigationRoute: navigationRoute || '/home',
      type: 'manual',
      target: target || 'all',
      status: 'pending',
      sentBy: req.user?.email || 'admin',
    });

    // Send FCM
    try {
      const fcmResult = await sendNotification({
        title,
        body,
        imageUrl,
        navigationRoute: navigationRoute || '/home',
        target: target || 'all',
      });

      await Notification.findByIdAndUpdate(notification._id, {
        status: 'sent',
        recipientCount: fcmResult.recipientCount,
        fcmMessageId: fcmResult.messageId,
      });

      res.json({
        success: true,
        message: 'Notification sent successfully',
        notificationId: notification._id,
        fcmMessageId: fcmResult.messageId,
      });
    } catch (fcmError) {
      await Notification.findByIdAndUpdate(notification._id, {
        status: 'failed',
        errorMessage: fcmError.message,
      });
      throw fcmError;
    }
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

/**
 * DELETE /api/notifications/:id
 * Delete notification from history
 */
router.delete('/:id', async (req, res) => {
  try {
    if (!/^[a-f\d]{24}$/i.test(req.params.id)) {
      return res.status(400).json({ error: 'Invalid notification ID format' });
    }
    await Notification.findByIdAndDelete(req.params.id);
    res.json({ message: 'Notification deleted' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to delete notification' });
  }
});

module.exports = router;
