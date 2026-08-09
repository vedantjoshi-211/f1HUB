const mongoose = require('mongoose');

const notificationSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Title is required'],
      trim: true,
      maxlength: [100, 'Title cannot exceed 100 characters'],
    },
    body: {
      type: String,
      required: [true, 'Body is required'],
      maxlength: [500, 'Body cannot exceed 500 characters'],
    },
    imageUrl: {
      type: String,
      default: null,
    },
    // Deep link / navigation route for the app
    navigationRoute: {
      type: String,
      enum: ['/home', '/news', '/race', '/standings', '/paddock', '/schedule', '/news/detail'],
      default: '/home',
    },
    // Optional: ID of linked news article
    linkedNewsId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'News',
      default: null,
    },
    type: {
      type: String,
      enum: ['news', 'manual', 'system'],
      default: 'manual',
    },
    // FCM topic or 'all'
    target: {
      type: String,
      default: 'all', // 'all' = send to all users, or specific FCM topic
    },
    status: {
      type: String,
      enum: ['sent', 'failed', 'pending'],
      default: 'pending',
    },
    recipientCount: {
      type: Number,
      default: 0,
    },
    sentBy: {
      type: String,
      default: 'admin',
    },
    fcmMessageId: {
      type: String,
      default: null,
    },
    errorMessage: {
      type: String,
      default: null,
    },
  },
  {
    timestamps: true,
  }
);

notificationSchema.index({ createdAt: -1 });
notificationSchema.index({ type: 1, status: 1 });

module.exports = mongoose.model('Notification', notificationSchema);
