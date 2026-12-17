const mongoose = require('mongoose');

const newsSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Title is required'],
      trim: true,
      maxlength: [200, 'Title cannot exceed 200 characters'],
    },
    body: {
      type: String,
      required: [true, 'Body is required'],
    },
    summary: {
      type: String,
      trim: true,
      maxlength: [500, 'Summary cannot exceed 500 characters'],
    },
    imageUrl: {
      type: String,
      default: null,
    },
    imagePublicId: {
      type: String,
      default: null, // Cloudinary public_id for deletion
    },
    category: {
      type: String,
      enum: ['Race', 'Tech', 'Transfer', 'General', 'Qualifying', 'Practice', 'Driver', 'Team'],
      default: 'General',
    },
    tags: {
      type: [String],
      default: [],
    },
    author: {
      type: String,
      default: 'BOX BOX Admin',
    },
    navigationRoute: {
      type: String,
      default: '/news',
      // This is the route the notification will navigate to on tap
    },
    notificationSent: {
      type: Boolean,
      default: false,
    },
    notificationId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Notification',
      default: null,
    },
    isPublished: {
      type: Boolean,
      default: true,
    },
    views: {
      type: Number,
      default: 0,
    },
  },
  {
    timestamps: true,
  }
);

// Index for fast queries
newsSchema.index({ createdAt: -1 });
newsSchema.index({ category: 1 });
newsSchema.index({ isPublished: 1 });

module.exports = mongoose.model('News', newsSchema);
