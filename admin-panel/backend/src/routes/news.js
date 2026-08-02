const express = require('express');
const router = express.Router();
const { authMiddleware } = require('../middleware/authMiddleware');
const News = require('../models/News');
const Notification = require('../models/Notification');
const { sendNotification } = require('../services/fcmService');
const { deleteFromCloudinary } = require('../services/cloudinaryService');

/**
 * GET /api/news/public
 * Public endpoint to fetch news for the Flutter app
 */
router.get('/public', async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 10;
    const category = req.query.category;
    const search = req.query.search;
    const skip = (page - 1) * limit;

    const filter = { isPublished: true };
    if (category && category !== 'all') filter.category = category;
    if (search) {
      filter.$or = [
        { title: { $regex: search, $options: 'i' } },
        { summary: { $regex: search, $options: 'i' } }
      ];
    }

    const articles = await News.find(filter)
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit)
      .lean();

    res.json({ articles });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// All routes below require authentication
router.use(authMiddleware);

/**
 * GET /api/news
 * List all news articles (paginated)
 */
router.get('/', async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 20;
    const category = req.query.category;
    const skip = (page - 1) * limit;

    const filter = {};
    if (category && category !== 'all') filter.category = category;

    const [articles, total] = await Promise.all([
      News.find(filter).sort({ createdAt: -1 }).skip(skip).limit(limit).lean(),
      News.countDocuments(filter),
    ]);

    res.json({
      articles,
      pagination: {
        page,
        limit,
        total,
        pages: Math.ceil(total / limit),
      },
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

/**
 * GET /api/news/:id
 * Get single news article
 */
router.get('/:id', async (req, res) => {
  try {
    const article = await News.findById(req.params.id);
    if (!article) return res.status(404).json({ error: 'Article not found' });
    res.json(article);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

/**
 * POST /api/news
 * Create news article (optionally sends FCM notification)
 */
router.post('/', async (req, res) => {
  try {
    const {
      title,
      body,
      summary,
      imageUrl,
      imagePublicId,
      category,
      tags,
      author,
      navigationRoute,
      sendNotification: shouldNotify,
      isPublished,
    } = req.body;

    // Create the article
    const article = await News.create({
      title,
      body,
      summary,
      imageUrl,
      imagePublicId,
      category,
      tags: tags || [],
      author,
      navigationRoute: navigationRoute || '/news',
      isPublished: isPublished !== false,
    });

    // Send FCM notification if requested
    if (shouldNotify) {
      try {
        const fcmResult = await sendNotification({
          title,
          body: summary || body.substring(0, 100),
          imageUrl,
          navigationRoute: navigationRoute || '/news',
          newsId: article._id,
          target: 'all',
        });

        // Log notification
        const notification = await Notification.create({
          title,
          body: summary || body.substring(0, 100),
          imageUrl,
          navigationRoute: navigationRoute || '/news',
          linkedNewsId: article._id,
          type: 'news',
          status: 'sent',
          recipientCount: fcmResult.recipientCount,
          fcmMessageId: fcmResult.messageId,
          sentBy: req.user?.email || 'admin',
        });

        // Update article with notification reference
        await News.findByIdAndUpdate(article._id, {
          notificationSent: true,
          notificationId: notification._id,
        });

        return res.status(201).json({
          article: { ...article.toObject(), notificationSent: true },
          notification,
        });
      } catch (fcmError) {
        console.error('FCM send error:', fcmError.message);
        // Article still created, just notification failed
        await Notification.create({
          title,
          body: summary || body.substring(0, 100),
          navigationRoute: navigationRoute || '/news',
          linkedNewsId: article._id,
          type: 'news',
          status: 'failed',
          errorMessage: fcmError.message,
        });
      }
    }

    res.status(201).json({ article });
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

/**
 * PUT /api/news/:id
 * Update news article
 */
router.put('/:id', async (req, res) => {
  try {
    const existingArticle = await News.findById(req.params.id);
    if (!existingArticle) return res.status(404).json({ error: 'Article not found' });

    // If image changed, delete old Cloudinary image
    if (req.body.imagePublicId && existingArticle.imagePublicId &&
        req.body.imagePublicId !== existingArticle.imagePublicId) {
      await deleteFromCloudinary(existingArticle.imagePublicId);
    }

    const updated = await News.findByIdAndUpdate(
      req.params.id,
      { ...req.body, updatedAt: Date.now() },
      { new: true, runValidators: true }
    );

    res.json(updated);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

/**
 * DELETE /api/news/:id
 * Delete news article (also removes Cloudinary image)
 */
router.delete('/:id', async (req, res) => {
  try {
    const article = await News.findById(req.params.id);
    if (!article) return res.status(404).json({ error: 'Article not found' });

    // Delete image from Cloudinary
    if (article.imagePublicId) {
      await deleteFromCloudinary(article.imagePublicId);
    }

    await News.findByIdAndDelete(req.params.id);
    res.json({ message: 'Article deleted successfully' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

/**
 * GET /api/news/stats/summary
 * Get news statistics
 */
router.get('/stats/summary', async (req, res) => {
  try {
    const [total, withNotification, byCategory] = await Promise.all([
      News.countDocuments(),
      News.countDocuments({ notificationSent: true }),
      News.aggregate([
        { $group: { _id: '$category', count: { $sum: 1 } } },
      ]),
    ]);

    res.json({ total, withNotification, byCategory });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
