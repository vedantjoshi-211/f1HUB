import 'package:flutter/foundation.dart';

// ─────────────────────────────────────────────────────────────────────────────
// API Configuration — Backend URL
// ─────────────────────────────────────────────────────────────────────────────
//
// The backend URL is injected at build time via --dart-define.
// This keeps the URL out of source code and supports multiple environments.
//
// Usage examples:
//
//   Local dev (LAN device):
//     flutter run --dart-define=BACKEND_URL=http://10.120.184.242:5000
//
//   Local dev (emulator):
//     flutter run --dart-define=BACKEND_URL=http://10.0.2.2:5000
//
//   Production (Render/Vercel):
//     flutter build apk --dart-define=BACKEND_URL=https://your-api.onrender.com
//     flutter build apk --dart-define=BACKEND_URL=https://your-api.vercel.app
//
// If BACKEND_URL is not set, it falls back to localhost for web and the
// default dev LAN IP for mobile (safe for local development only).
// ─────────────────────────────────────────────────────────────────────────────

class ApiConfig {
  /// The production backend URL. Set via --dart-define=BACKEND_URL at build time.
  static const String _injectedBackendUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: '',
  );

  /// Production Render URL — used as the default for all mobile devices.
  /// Override via --dart-define=BACKEND_URL for local development.
  static const String _productionUrl = 'https://f1hub-2vbq.onrender.com';

  static String get backendUrl {
    // 1. Use explicitly injected URL if provided (e.g. local dev via --dart-define)
    if (_injectedBackendUrl.isNotEmpty) return _injectedBackendUrl;

    // 2. Web in dev — use localhost
    if (kIsWeb) return 'http://localhost:5000';

    // 3. All mobile devices — use production Render URL
    return _productionUrl;
  }

  /// Whether the app is pointing at a production backend (HTTPS).
  static bool get isProduction => backendUrl.startsWith('https://');
}
