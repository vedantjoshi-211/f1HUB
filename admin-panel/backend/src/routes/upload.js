const express = require('express');
const router = express.Router();
const multer = require('multer');
const { authMiddleware } = require('../middleware/authMiddleware');
const { uploadToCloudinary, deleteFromCloudinary } = require('../services/cloudinaryService');
const { validateFolder, validateDeleteImage } = require('../middleware/validationMiddleware');

// ─── Allowed MIME types ───────────────────────────────────────────────────────
const ALLOWED_MIME_TYPES = new Set([
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/webp',
  'image/gif',
]);

// Multer: store in memory before uploading to Cloudinary
const storage = multer.memoryStorage();
const upload = multer({
  storage,
  limits: {
    fileSize: 5 * 1024 * 1024, // 5 MB max (reduced from 10MB)
    files: 1,                   // Only one file per request
  },
  fileFilter: (req, file, cb) => {
    if (ALLOWED_MIME_TYPES.has(file.mimetype)) {
      cb(null, true);
    } else {
      cb(
        new Error(
          `Invalid file type: ${file.mimetype}. Allowed types: jpeg, png, webp, gif`
        ),
        false
      );
    }
  },
});

/**
 * POST /api/upload/image
 * Upload an image to Cloudinary (returns URL + public_id)
 */
router.post(
  '/image',
  authMiddleware,
  upload.single('image'),
  validateFolder,
  async (req, res) => {
    try {
      if (!req.file) {
        return res.status(400).json({ error: 'No image file provided' });
      }

      const folder = req.body.folder || 'boxbox/news';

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
      res.status(500).json({ error: 'Image upload failed' });
    }
  }
);

/**
 * DELETE /api/upload/image
 * Delete an image from Cloudinary by public_id
 */
router.delete('/image', authMiddleware, validateDeleteImage, async (req, res) => {
  try {
    const { publicId } = req.body;
    await deleteFromCloudinary(publicId);
    res.json({ success: true, message: 'Image deleted from Cloudinary' });
  } catch (error) {
    res.status(500).json({ error: 'Image deletion failed' });
  }
});

module.exports = router;
