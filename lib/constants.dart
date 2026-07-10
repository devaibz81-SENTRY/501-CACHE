import 'package:latlong2/latlong.dart';

// ── Backend ───────────────────────────────────────────────────────────────────
// Set to true for local mock server (web dev), false for Convex (APK/prod)
const bool kUseMockBackend = false;

// Convex deployment
const String kConvexUrl    = 'https://handsome-wildcat-956.convex.cloud';
const String kConvexSite   = 'https://handsome-wildcat-956.convex.site';

// Mock server (local development)
const String kMockUrl      = 'http://localhost:3000';

String get kApiBaseUrl => kUseMockBackend ? kMockUrl : kConvexSite;

// Admin
const String kAdminUsername = 'admin';
const String kAdminPassword = 'admin123';

// ── Belize map bounds ─────────────────────────────────────────────────────────
const LatLng kBelizeCenter = LatLng(17.25, -88.77);
const double kDefaultZoom  = 8.5;
const double kMinZoom      = 6.0;
const double kMaxZoom      = 18.0;
const LatLng kBelizeSW = LatLng(15.70, -89.30);
const LatLng kBelizeNE = LatLng(18.60, -87.20);

// ── Tiles ─────────────────────────────────────────────────────────────────────
const String kTileUrl =
    'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';
const List<String> kTileSubdomains = ['a', 'b', 'c', 'd'];
const String kTileAttribution =
    '© OpenStreetMap contributors © CARTO';

// ── Cache types ───────────────────────────────────────────────────────────────
const List<Map<String, String>> kCacheTypes = [
  {'emoji': '🌴', 'label': 'Jungle'},
  {'emoji': '🏖️', 'label': 'Beach'},
  {'emoji': '🏛️', 'label': 'Historic'},
  {'emoji': '🐊', 'label': 'Wildlife'},
  {'emoji': '🍦', 'label': 'Food'},
  {'emoji': '🌊', 'label': 'Water'},
  {'emoji': '🦋', 'label': 'Nature'},
  {'emoji': '🏙️', 'label': 'Town'},
];
