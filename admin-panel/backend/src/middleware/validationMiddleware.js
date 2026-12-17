const { body, query, param, validationResult } = require('express-validator');

// ─── Generic handler ──────────────────────────────────────────────────────────
/**
 * Call this at the end of every route's validator array.
 * If there are validation errors, returns 400 with a readable error list.
 */
const handleValidationErrors = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({
      error: 'Validation failed',
      details: errors.array().map((e) => ({ field: e.path, message: e.msg })),
    });
  }
  next();
};

// ─── Sanitizers ───────────────────────────────────────────────────────────────
/**
 * Escapes special regex metacharacters from a search string.
 * Prevents MongoDB ReDoS attacks.
 */
const escapeRegex = (str) => str.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

// ─── News Validators ─────────────────────────────────────────────────────────
const validateNewsCreate = [
  body('title')
    .trim()
    .notEmpty().withMessage('Title is required')
    .isLength({ max: 200 }).withMessage('Title must not exceed 200 characters'),
  body('body')
    .trim()
    .notEmpty().withMessage('Body is required')
    .isLength({ max: 50000 }).withMessage('Body must not exceed 50,000 characters'),
  body('summary')
    .optional()
    .trim()
    .isLength({ max: 500 }).withMessage('Summary must not exceed 500 characters'),
  body('category')
    .optional()
    .trim()
    .isIn(['Race', 'Tech', 'Transfer', 'General', 'Qualifying', 'Practice', 'Driver', 'Team'])
    .withMessage('Invalid category'),
  body('author')
    .optional()
    .trim()
    .isLength({ max: 100 }).withMessage('Author name must not exceed 100 characters'),
  body('imageUrl')
    .optional({ nullable: true })
    .trim()
    .if(body('imageUrl').notEmpty())
    .isURL({ protocols: ['http', 'https'], require_protocol: true })
    .withMessage('imageUrl must be a valid URL'),
  body('navigationRoute')
    .optional()
    .trim()
    .isIn(['/news', '/home', '/schedule', '/race', '/standings', '/paddock'])
    .withMessage('Invalid navigationRoute'),
  body('tags')
    .optional()
    .isArray({ max: 10 }).withMessage('Tags must be an array with at most 10 items'),
  handleValidationErrors,
];

const validateNewsUpdate = [
  param('id').isMongoId().withMessage('Invalid article ID'),
  body('title')
    .optional()
    .trim()
    .isLength({ max: 200 }).withMessage('Title must not exceed 200 characters'),
  body('body')
    .optional()
    .trim()
    .isLength({ max: 50000 }).withMessage('Body must not exceed 50,000 characters'),
  body('summary')
    .optional()
    .trim()
    .isLength({ max: 500 }).withMessage('Summary must not exceed 500 characters'),
  body('imageUrl')
    .optional({ nullable: true })
    .trim()
    .if(body('imageUrl').notEmpty())
    .isURL({ protocols: ['http', 'https'], require_protocol: true })
    .withMessage('imageUrl must be a valid URL'),
  handleValidationErrors,
];

const validateNewsQuery = [
  query('page')
    .optional()
    .isInt({ min: 1, max: 1000 }).withMessage('page must be between 1 and 1000').toInt(),
  query('limit')
    .optional()
    .isInt({ min: 1, max: 1000 }).withMessage('limit must be between 1 and 1000').toInt(),
  query('search')
    .optional()
    .trim()
    .isLength({ max: 200 }).withMessage('Search term too long')
    .customSanitizer((val) => (val ? escapeRegex(val) : val)),
  handleValidationErrors,
];

// ─── Notification Validators ──────────────────────────────────────────────────
const validateNotificationSend = [
  body('title')
    .trim()
    .notEmpty().withMessage('Title is required')
    .isLength({ max: 100 }).withMessage('Title must not exceed 100 characters'),
  body('body')
    .trim()
    .notEmpty().withMessage('Body is required')
    .isLength({ max: 500 }).withMessage('Body must not exceed 500 characters'),
  body('imageUrl')
    .optional({ nullable: true })
    .trim()
    .if(body('imageUrl').notEmpty())
    .isURL({ protocols: ['http', 'https'], require_protocol: true })
    .withMessage('imageUrl must be a valid URL'),
  body('navigationRoute')
    .optional()
    .trim()
    .isIn(['/news', '/home', '/schedule', '/race', '/standings', '/paddock'])
    .withMessage('Invalid navigationRoute'),
  body('target')
    .optional()
    .trim()
    .custom((val) => {
      // 'all' or a valid-looking FCM token (alphanumeric + dashes/underscores, max 512 chars)
      if (val === 'all') return true;
      if (typeof val === 'string' && val.length <= 512 && /^[\w\-:]+$/.test(val)) return true;
      throw new Error('target must be "all" or a valid FCM token');
    }),
  handleValidationErrors,
];

// ─── User Registration Validators ─────────────────────────────────────────────
const validateUserRegister = [
  body('fcmToken')
    .trim()
    .notEmpty().withMessage('FCM token is required')
    .isLength({ max: 512 }).withMessage('FCM token too long'),
  body('email')
    .optional({ nullable: true })
    .trim()
    .if(body('email').notEmpty())
    .isEmail().withMessage('Invalid email address')
    .normalizeEmail(),
  body('platform')
    .optional()
    .trim()
    .isIn(['android', 'ios', 'web', 'unknown']).withMessage('Invalid platform'),
  body('deviceModel')
    .optional()
    .trim()
    .isLength({ max: 100 }).withMessage('Device model string too long'),
  body('appVersion')
    .optional()
    .trim()
    .isLength({ max: 20 }).withMessage('App version string too long'),
  handleValidationErrors,
];

// ─── Upload Validators ────────────────────────────────────────────────────────
const ALLOWED_FOLDERS = [
  'boxbox/news',
  'boxbox/drivers',
  'boxbox/teams',
  'boxbox/general',
  'boxbox/notifications',
  'f1hub/news',
  'f1hub/drivers',
  'f1hub/teams',
  'f1hub/general',
];

const validateFolder = (req, res, next) => {
  const folder = req.body.folder;
  if (folder && !ALLOWED_FOLDERS.includes(folder)) {
    return res.status(400).json({
      error: `Invalid folder. Allowed values: ${ALLOWED_FOLDERS.join(', ')}`,
    });
  }
  next();
};

const validateDeleteImage = [
  body('publicId')
    .trim()
    .notEmpty().withMessage('publicId is required')
    .isLength({ max: 300 }).withMessage('publicId too long')
    .matches(/^[\w/\-]+$/).withMessage('publicId contains invalid characters'),
  handleValidationErrors,
];

module.exports = {
  handleValidationErrors,
  validateNewsCreate,
  validateNewsUpdate,
  validateNewsQuery,
  validateNotificationSend,
  validateUserRegister,
  validateFolder,
  validateDeleteImage,
  escapeRegex,
};
