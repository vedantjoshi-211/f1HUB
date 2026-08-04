const mongoose = require('mongoose');

const userSchema = new mongoose.Schema(
  {
    fcmToken: {
      type: String,
      required: true,
      unique: true,
      index: true,
    },
    email: {
      type: String,
      default: null,
      index: true,
    },
    platform: {
      type: String,
      enum: ['android', 'ios', 'web', 'unknown'],
      default: 'unknown',
    },
    deviceModel: {
      type: String,
      default: null,
    },
    appVersion: {
      type: String,
      default: null,
    },
    lastActive: {
      type: Date,
      default: Date.now,
    },
    isActive: {
      type: Boolean,
      default: true,
    },
  },
  {
    timestamps: true,
  }
);

// TTL index: mark as inactive if not seen in 90 days (optional cleanup)
userSchema.index({ lastActive: 1 });

module.exports = mongoose.model('User', userSchema);
