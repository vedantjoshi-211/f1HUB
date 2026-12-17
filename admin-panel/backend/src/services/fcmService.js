const { admin } = require('../middleware/authMiddleware');

/**
 * Send FCM notification to all users (via topic) or individual token.
 *
 * @param {Object} payload - Notification payload
 * @param {string} payload.title - Notification title
 * @param {string} payload.body - Notification body
 * @param {string} [payload.imageUrl] - Optional image URL
 * @param {string} [payload.navigationRoute] - Deep link route for Flutter app
 * @param {string} [payload.newsId] - Linked news article ID
 * @param {string} [payload.target] - 'all' or specific FCM token
 * @returns {Promise<{messageId: string, recipientCount: number}>}
 */
const sendNotification = async (payload) => {
  const { title, body, imageUrl, navigationRoute = '/home', newsId, target = 'all', silent = false } = payload;

  if (!admin.apps.length) {
    console.warn('⚠️  Firebase Admin not initialized. Skipping FCM send.');
    return { messageId: 'dev-mock-id', recipientCount: 0 };
  }

  const messaging = admin.messaging();

  // Data payload for Flutter deep linking
  const data = {
    route: navigationRoute,
    click_action: 'FLUTTER_NOTIFICATION_CLICK',
    ...(newsId && { newsId: String(newsId) }),
    ...(silent && { silent: 'true' }),
    timestamp: String(Date.now()),
  };

  let result;

  if (target === 'all') {
    // Send to topic 'all_users' (devices subscribe to this topic)
    const message = {
      topic: 'all_users',
      data,
    };

    if (!silent) {
      message.notification = {
        title,
        body,
        ...(imageUrl && { imageUrl }),
      };
      message.android = {
        notification: {
          channelId: 'boxbox_notifications',
          priority: 'high',
          defaultSound: true,
          ...(imageUrl && { imageUrl }),
        },
        priority: 'high',
      };
      message.apns = {
        payload: {
          aps: {
            sound: 'default',
            badge: 1,
          },
        },
        ...(imageUrl && {
          fcmOptions: {
            imageUrl,
          },
        }),
      };
    }

    const response = await messaging.send(message);
    result = { messageId: response, recipientCount: -1 }; // -1 = topic (unknown exact count)
  } else {
    // Send to specific token
    const message = {
      token: target,
      notification: { title, body, ...(imageUrl && { imageUrl }) },
      data,
      android: {
        notification: { channelId: 'boxbox_notifications', priority: 'high' },
        priority: 'high',
      },
      apns: {
        payload: { aps: { sound: 'default', badge: 1 } },
      },
    };

    const response = await messaging.send(message);
    result = { messageId: response, recipientCount: 1 };
  }

  return result;
};

/**
 * Send notification to multiple tokens (batch)
 */
const sendMulticastNotification = async (payload, tokens) => {
  const { title, body, imageUrl, navigationRoute = '/home', newsId } = payload;

  if (!admin.apps.length || !tokens.length) {
    return { successCount: 0, failureCount: 0 };
  }

  const messaging = admin.messaging();

  const data = {
    route: navigationRoute,
    click_action: 'FLUTTER_NOTIFICATION_CLICK',
    ...(newsId && { newsId: String(newsId) }),
    timestamp: String(Date.now()),
  };

  const message = {
    tokens,
    notification: { title, body, ...(imageUrl && { imageUrl }) },
    data,
    android: {
      notification: { channelId: 'boxbox_notifications', priority: 'high' },
      priority: 'high',
    },
    apns: {
      payload: { aps: { sound: 'default', badge: 1 } },
    },
  };

  const response = await messaging.sendEachForMulticast(message);
  return {
    successCount: response.successCount,
    failureCount: response.failureCount,
    responses: response.responses,
  };
};

module.exports = { sendNotification, sendMulticastNotification };
