const admin = require('firebase-admin');
const path = require('path');
const fs = require('fs');

// Initialize Firebase Admin lazily (only once)
const initializeFirebase = () => {
  if (!admin.apps.length) {
    const serviceAccountPath = path.resolve(
      process.env.FIREBASE_SERVICE_ACCOUNT_PATH || './serviceAccountKey.json'
    );

    if (!fs.existsSync(serviceAccountPath)) {
      console.warn('⚠️  Firebase serviceAccountKey.json not found. Auth middleware will be bypassed in dev mode.');
      return false;
    }

    const serviceAccount = require(serviceAccountPath);
    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount),
    });
    console.log('🔥 Firebase Admin initialized');
  }
  return true;
};

initializeFirebase();

/**
 * Middleware to verify Firebase ID token in Authorization header.
 * Expected header: Authorization: Bearer <id_token>
 */
const authMiddleware = async (req, res, next) => {
  // DEV bypass: if no service account found, allow all in development
  if (process.env.NODE_ENV === 'development' && !admin.apps.length) {
    req.user = { uid: 'dev-user', email: 'dev@f1hub.com' };
    return next();
  }

  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Unauthorized: No token provided' });
  }

  const token = authHeader.split('Bearer ')[1];

  try {
    const decodedToken = await admin.auth().verifyIdToken(token);

    // Check if this user is the admin
    const adminUid = process.env.ADMIN_UID;
    if (adminUid && decodedToken.uid !== adminUid) {
      return res.status(403).json({ error: 'Forbidden: Admin access only' });
    }

    req.user = decodedToken;
    next();
  } catch (error) {
    console.error('Auth error:', error.message);
    return res.status(401).json({ error: 'Unauthorized: Invalid token' });
  }
};

module.exports = { authMiddleware, admin };
