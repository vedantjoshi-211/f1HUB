const admin = require('firebase-admin');

// ─── Firebase Admin Initialization ───────────────────────────────────────────
// Supports two modes:
//   1. FIREBASE_SERVICE_ACCOUNT_JSON env var (JSON string) — recommended for production/CI
//   2. FIREBASE_SERVICE_ACCOUNT_PATH env var (file path) — legacy, local dev only
//
// To use mode 1, set the env var to the full JSON content of your service account key:
//   FIREBASE_SERVICE_ACCOUNT_JSON={"type":"service_account","project_id":"...","private_key":"..."}
//
// This eliminates the need to ever store serviceAccountKey.json on disk.
// ─────────────────────────────────────────────────────────────────────────────

const initializeFirebase = () => {
  if (admin.apps.length) return true; // Already initialized

  // Mode 1: JSON string from environment variable (preferred — no file on disk)
  if (process.env.FIREBASE_SERVICE_ACCOUNT_JSON) {
    try {
      const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON);
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
      });
      console.log('🔥 Firebase Admin initialized (from env JSON)');
      return true;
    } catch (err) {
      console.error('❌ Failed to parse FIREBASE_SERVICE_ACCOUNT_JSON:', err.message);
      process.exit(1);
    }
  }

  // Mode 2: File path (local dev fallback — never use in production)
  if (process.env.FIREBASE_SERVICE_ACCOUNT_PATH) {
    const path = require('path');
    const fs = require('fs');
    const serviceAccountPath = path.resolve(process.env.FIREBASE_SERVICE_ACCOUNT_PATH);

    if (!fs.existsSync(serviceAccountPath)) {
      console.error(
        '❌ Firebase service account file not found at:',
        serviceAccountPath,
        '\n   Set FIREBASE_SERVICE_ACCOUNT_JSON env var to use inline credentials instead.'
      );
      process.exit(1);
    }

    const serviceAccount = require(serviceAccountPath);
    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount),
    });
    console.log('🔥 Firebase Admin initialized (from file path — use JSON env var for production)');
    return true;
  }

  // Neither mode configured — hard fail (no silent bypass)
  console.error(
    '❌ Firebase Admin SDK not configured.\n' +
    '   Set FIREBASE_SERVICE_ACCOUNT_JSON (recommended) or FIREBASE_SERVICE_ACCOUNT_PATH.\n' +
    '   See .env.example for instructions.'
  );
  process.exit(1);
};

initializeFirebase();

/**
 * Middleware to verify Firebase ID token in Authorization header.
 * Expected header: Authorization: Bearer <id_token>
 * Only the admin UID (ADMIN_UID env var) is allowed through.
 */
const authMiddleware = async (req, res, next) => {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Unauthorized: No token provided' });
  }

  const token = authHeader.split('Bearer ')[1];

  try {
    const decodedToken = await admin.auth().verifyIdToken(token);

    // Enforce admin-only access
    const adminUid = process.env.ADMIN_UID;
    if (!adminUid) {
      console.error('❌ ADMIN_UID env var is not set. Cannot authorize any user.');
      return res.status(500).json({ error: 'Server configuration error' });
    }
    if (decodedToken.uid !== adminUid) {
      return res.status(403).json({ error: 'Forbidden: Admin access only' });
    }

    req.user = decodedToken;
    next();
  } catch (error) {
    // Log only non-sensitive info (not the token itself)
    console.error('Auth error:', error.code || error.message);
    return res.status(401).json({ error: 'Unauthorized: Invalid or expired token' });
  }
};

module.exports = { authMiddleware, admin };
