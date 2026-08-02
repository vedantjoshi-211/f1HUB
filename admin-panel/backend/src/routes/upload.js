const express = require('express');
const router = express.Router();
const multer = require('multer');
const { authMiddleware } = require('../middleware/authMiddleware');
const { uploadToCloudinary, deleteFromCloudinary } = require('../services/cloudinaryService');

// Multer: store in memory before uploading to Cloudinary
const storage = multer.memoryStorage();
const upload = multer({
  storage,
  limits: {
    fileSize: 10 * 1024 * 1024, // 10 MB max
  },
  fileFilter: (req, file, cb) => {
    if (file.mimetype.startsWith('image/')) {
      cb(null, true);
    } else {
      cb(new Error('Only image files are allowed'), false);
    }
  },
});

/**
 * POST /api/upload/image
 * Upload an image to Cloudinary (returns URL + public_id)
 */
router.post('/image', authMiddleware, upload.single('image'), async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ error: 'No image file provided' });
    }

    const folder = req.body.folder || 'f1hub/news';

    const result = await uploadToCloudinary(req.file.buffer, folder);

    res.json({
      success: true,
      url: result.url,
      publicId: result.publicId,
      width: result.width,
      height: result.height,
    });
  } catch (error) {
    console.error('Upload error:', error.message);
    res.status(500).json({ error: error.message || 'Upload failed' });
  }
});

/**
 * DELETE /api/upload/image
 * Delete an image from Cloudinary by public_id
 */
router.delete('/image', authMiddleware, async (req, res) => {
  try {
    const { publicId } = req.body;
    if (!publicId) return res.status(400).json({ error: 'publicId required' });

    await deleteFromCloudinary(publicId);
    res.json({ success: true, message: 'Image deleted from Cloudinary' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
