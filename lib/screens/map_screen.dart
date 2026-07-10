import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../constants/belize_border.dart';
import '../models/cache_model.dart';
import '../models/server_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cache_bottom_sheet.dart';
import 'drop_cache_screen.dart' show DropCacheSheet;
import 'server_sheet.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final _mapCtrl = MapController();
  String _username = '';
  List<CacheModel> _caches = [];
  bool _loading = true;
  LatLng? _myLocation;
  Timer? _refreshTimer;

  // Stats & avatar
  int _droppedCount = 0;
  int _foundCount   = 0;
  String? _avatarBase64;

  // Server
  String? _activeServerId;
  String _serverName = 'Main Server';

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _mapCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _username = prefs.getString('username') ?? 'Hunter';
    _avatarBase64 = prefs.getString('avatar');
    await Future.wait([_loadCaches(), _locateMe(), _loadStats()]);
    // Auto-refresh every 30s
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => _loadCaches());
  }

  Future<void> _loadCaches() async {
    try {
      final caches = _activeServerId != null
          ? await ApiService().getCachesForServer(_activeServerId!)
          : await ApiService().getCaches();
      if (!mounted) return;
      setState(() { _caches = caches; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _loadStats() async {
    try {
      final stats = await ApiService().getUserStats(_username);
      if (!mounted) return;
      setState(() {
        _droppedCount = stats['dropped'] ?? 0;
        _foundCount   = stats['found']   ?? 0;
      });
    } catch (_) {}
  }

  Future<void> _locateMe() async {
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) return;

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (!mounted) return;
      setState(() => _myLocation = LatLng(pos.latitude, pos.longitude));

      // If in Belize, pan to user; otherwise stay at country center
      final inBelize = pos.latitude  >= kBelizeSW.latitude  &&
                       pos.latitude  <= kBelizeNE.latitude  &&
                       pos.longitude >= kBelizeSW.longitude &&
                       pos.longitude <= kBelizeNE.longitude;
      if (inBelize) {
        _mapCtrl.move(_myLocation!, 13);
      }
    } catch (_) {}
  }

  void _openServerSheet() {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ServerSheet(
        currentUser: _username,
        activeServerId: _activeServerId,
        onServerSelected: (serverId) {
          setState(() {
            _activeServerId = serverId;
            _serverName = serverId == null ? 'Main Server' : 'Server';
            _loading = true;
          });
          _loadCaches();
        },
      ),
    );
  }

  void _onCacheTap(CacheModel cache) {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CacheBottomSheet(
        cache:       cache,
        currentUser: _username,
        onCheckIn:   () {
          _loadCaches();
          _loadStats();
        },
      ),
    );
  }

  void _openDropSheet() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DropCacheSheet(
        username: _username,
        serverName: _serverName,
        serverId: _activeServerId,
        onCacheDropped: (cache) {
          setState(() => _caches = [..._caches, cache]);
          _loadStats();
          _mapCtrl.move(cache.location, 15);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Cache dropped! 📍',
                style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600)),
              backgroundColor: kTeal,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        },
      ),
    );
  }

  void _centerBelize() {
    _mapCtrl.move(kBelizeCenter, kDefaultZoom);
  }

  void _centerMe() {
    if (_myLocation != null) {
      _mapCtrl.move(_myLocation!, 15);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      drawer: _MapDrawer(
        username: _username,
        avatarBase64: _avatarBase64,
        droppedCount: _droppedCount,
        foundCount: _foundCount,
        cacheCount: _caches.length,
        activeServerId: _activeServerId,
        serverName: _serverName,
        onDropCache: _openDropSheet,
        onCenterBelize: _centerBelize,
        onCenterMe: _centerMe,
        onRefresh: () { _loadCaches(); HapticFeedback.selectionClick(); },
        onOpenServers: _openServerSheet,
        onServerSelected: (id) {
          setState(() { _activeServerId = id; _serverName = id == null ? 'Main Server' : 'Server'; _loading = true; });
          _loadCaches();
        },
        currentUser: _username,
      ),
      body: Stack(
        children: [
          // ── The Map ──────────────────────────────────────────────────────
          FlutterMap(
            mapController: _mapCtrl,
            options: MapOptions(
              initialCenter: kBelizeCenter,
              initialZoom: kDefaultZoom,
              minZoom: kMinZoom,
              maxZoom: kMaxZoom,
              cameraConstraint: CameraConstraint.containCenter(
                bounds: LatLngBounds(kBelizeSW, kBelizeNE),
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: kTileUrl,
                subdomains: kTileSubdomains,
                userAgentPackageName: 'com.belize.cache501',
                retinaMode: RetinaMode.isHighDensity(context),
              ),
              PolygonLayer(polygons: [
                Polygon(
                  points: [
                    LatLng(kBelizeSW.latitude  - 3, kBelizeSW.longitude - 3),
                    LatLng(kBelizeSW.latitude  - 3, kBelizeNE.longitude + 3),
                    LatLng(kBelizeNE.latitude  + 3, kBelizeNE.longitude + 3),
                    LatLng(kBelizeNE.latitude  + 3, kBelizeSW.longitude - 3),
                  ],
                  holePointsList: [kBelizeBorder],
                  color: Colors.black.withOpacity(0.88),
                  borderColor: Colors.black,
                  borderStrokeWidth: 0,
                  isFilled: true,
                ),
              ]),
              if (_myLocation != null)
                MarkerLayer(markers: [
                  Marker(
                    point: _myLocation!,
                    width: _avatarBase64 != null ? 48 : 20,
                    height: _avatarBase64 != null ? 48 : 20,
                    child: _avatarBase64 != null
                        ? Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle, border: Border.all(color: kTeal, width: 2.5),
                              boxShadow: [BoxShadow(color: kTeal.withOpacity(0.5), blurRadius: 14)],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.memory(base64Decode(_avatarBase64!), fit: BoxFit.cover),
                            ),
                          )
                        : Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle, color: kTeal,
                              border: Border.all(color: Colors.white, width: 2.5),
                              boxShadow: [BoxShadow(color: kTeal.withOpacity(0.5), blurRadius: 10)],
                            ),
                          ),
                  ),
                ]),
              MarkerLayer(
                markers: _caches.map((c) {
                  final isOwn = c.username == _username;
                  return Marker(
                    point: c.location, width: 44, height: 48,
                    alignment: Alignment.bottomCenter,
                    child: GestureDetector(
                      onTap: () => _onCacheTap(c),
                      child: _CachePin(emoji: c.emoji, isOwn: isOwn),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // ── Glass top bar ─────────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    decoration: BoxDecoration(
                      color: kSurface.withOpacity(0.75),
                      border: Border.all(color: kBorder.withOpacity(0.5)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(children: [
                      Builder(builder: (ctx) => GestureDetector(
                        onTap: () { Scaffold.of(ctx).openDrawer(); HapticFeedback.selectionClick(); },
                        child: Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: kSurface2.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.menu_rounded, color: kTextSecondary, size: 18),
                        ),
                      )),
                      const SizedBox(width: 6),
                      Expanded(
                        child: GestureDetector(
                          onTap: _openServerSheet,
                          child: Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: (_activeServerId != null ? kAmber : kTeal).withOpacity(0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(children: [
                              Icon(Icons.groups_rounded, size: 14,
                                color: _activeServerId != null ? kAmber : kTeal),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(_serverName,
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 12, fontWeight: FontWeight.w600,
                                    color: _activeServerId != null ? kAmber : kTextPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded, size: 14, color: kTextSecondary),
                            ]),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),

          // ── Right-side controls ──────────────────────────────────────────
          Positioned(right: 12, bottom: 100,
            child: Column(children: [
              _MapButton(icon: Icons.flag_rounded, onTap: _centerBelize, label: 'BZ'),
              const SizedBox(height: 8),
              _MapButton(icon: Icons.my_location_rounded, color: _myLocation != null ? kTeal : null, onTap: _centerMe),
            ]),
          ),

          if (_loading)
            const Center(child: CircularProgressIndicator(color: kTeal, strokeWidth: 2)),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openDropSheet,
        backgroundColor: kTeal,
        foregroundColor: kBg,
        icon: const Icon(Icons.add_location_alt_rounded, size: 18),
        label: Text(_activeServerId == null ? 'Drop Cache' : 'Drop in $_serverName',
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, fontSize: 13)),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// ── Custom cache pin ────────────────────────────────────────────────────────────
class _CachePin extends StatelessWidget {
  final String emoji;
  final bool isOwn;
  const _CachePin({required this.emoji, required this.isOwn});

  @override
  Widget build(BuildContext context) {
    final accent = isOwn ? kAmber : kTeal;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent, width: 2),
            boxShadow: [
              BoxShadow(color: accent.withOpacity(0.35), blurRadius: 12, spreadRadius: 1),
            ],
          ),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20))),
        ),
        // Pin tail
        CustomPaint(painter: _PinTailPainter(accent), size: const Size(10, 8)),
      ],
    );
  }
}

class _PinTailPainter extends CustomPainter {
  final Color color;
  const _PinTailPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Side drawer ─────────────────────────────────────────────────────────────────
class _MapDrawer extends StatefulWidget {
  final String username;
  final String? avatarBase64;
  final int droppedCount;
  final int foundCount;
  final int cacheCount;
  final String? activeServerId;
  final String serverName;
  final VoidCallback onDropCache;
  final VoidCallback onCenterBelize;
  final VoidCallback onCenterMe;
  final VoidCallback onRefresh;
  final VoidCallback onOpenServers;
  final ValueChanged<String?> onServerSelected;
  final String currentUser;

  const _MapDrawer({
    required this.username,
    this.avatarBase64,
    required this.droppedCount,
    required this.foundCount,
    required this.cacheCount,
    this.activeServerId,
    required this.serverName,
    required this.onDropCache,
    required this.onCenterBelize,
    required this.onCenterMe,
    required this.onRefresh,
    required this.onOpenServers,
    required this.onServerSelected,
    required this.currentUser,
  });

  @override
  State<_MapDrawer> createState() => _MapDrawerState();
}

class _MapDrawerState extends State<_MapDrawer> {
  bool _serversExpanded = true;
  bool _toolsExpanded = true;
  List<ServerModel> _servers = [];
  bool _loadingServers = true;

  @override
  void initState() {
    super.initState();
    _loadServers();
  }

  Future<void> _loadServers() async {
    try {
      final list = await ApiService().getUserServers(widget.currentUser);
      if (!mounted) return;
      setState(() { _servers = list; _loadingServers = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingServers = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: kSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topRight: Radius.circular(20), bottomRight: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(children: [
          // ── Profile header ───────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: kBorder.withOpacity(0.5))),
            ),
            child: Row(children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: kTeal, width: 2),
                  color: widget.avatarBase64 != null ? Colors.transparent : kSurface2,
                ),
                child: widget.avatarBase64 != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Image.memory(base64Decode(widget.avatarBase64!), fit: BoxFit.cover),
                      )
                    : Center(child: Text(widget.username[0].toUpperCase(),
                        style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w800, color: kTeal))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.username, style: GoogleFonts.spaceGrotesk(
                    fontSize: 15, fontWeight: FontWeight.w700, color: kTextPrimary)),
                  const SizedBox(height: 2),
                  Text('${widget.droppedCount} dropped · ${widget.foundCount} found',
                    style: GoogleFonts.spaceGrotesk(fontSize: 11, color: kTextSecondary)),
                ]),
              ),
            ]),
          ),

          // ── Scrollable sections ──────────────────────────────────────────
          Expanded(
            child: ListView(padding: EdgeInsets.zero, children: [
              // ── Drop Cache ───────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () { Navigator.pop(context); widget.onDropCache(); },
                    icon: const Icon(Icons.add_location_alt_rounded, size: 18),
                    label: Text(widget.activeServerId == null ? 'Drop Cache' : 'Drop in ${widget.serverName}'),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),

              // ── Servers section ──────────────────────────────────────────
              _SectionHeader(
                icon: Icons.groups_rounded,
                title: 'Servers',
                expanded: _serversExpanded,
                onToggle: () => setState(() => _serversExpanded = !_serversExpanded),
              ),
              if (_serversExpanded) ...[
                _ServerItem(
                  name: 'Main Server', subtitle: 'Public caches',
                  isActive: widget.activeServerId == null, isMain: true,
                  onTap: () { Navigator.pop(context); widget.onServerSelected(null); },
                ),
                if (_loadingServers)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                    child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: kTeal)),
                  )
                else
                  ..._servers.map((s) => _ServerItem(
                    name: s.name, subtitle: '${s.memberCount} members',
                    isActive: widget.activeServerId == s.id,
                    onTap: () { Navigator.pop(context); widget.onServerSelected(s.id); },
                  )),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () { Navigator.pop(context); widget.onOpenServers(); },
                      icon: const Icon(Icons.add_rounded, size: 14),
                      label: Text('Create or Join'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kTextSecondary,
                        side: BorderSide(color: kBorder),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
              ],
              const Divider(color: kBorder, height: 1),

              // ── Map tools section ───────────────────────────────────────
              _SectionHeader(
                icon: Icons.explore_rounded,
                title: 'Map Tools',
                expanded: _toolsExpanded,
                onToggle: () => setState(() => _toolsExpanded = !_toolsExpanded),
              ),
              if (_toolsExpanded) ...[
                _ToolItem(
                  icon: Icons.flag_rounded, label: 'Center on Belize',
                  onTap: () { Navigator.pop(context); widget.onCenterBelize(); },
                ),
                _ToolItem(
                  icon: Icons.my_location_rounded, label: 'My Location',
                  onTap: () { Navigator.pop(context); widget.onCenterMe(); },
                ),
                _ToolItem(
                  icon: Icons.refresh_rounded, label: 'Refresh Caches',
                  onTap: () { Navigator.pop(context); widget.onRefresh(); },
                ),
              ],
              const SizedBox(height: 32),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ── Collapsible section header ──────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool expanded;
  final VoidCallback onToggle;

  const _SectionHeader({
    required this.icon, required this.title,
    required this.expanded, required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
        child: Row(children: [
          Icon(icon, size: 14, color: kTextTertiary),
          const SizedBox(width: 8),
          Text(title, style: GoogleFonts.spaceGrotesk(
            fontSize: 11, fontWeight: FontWeight.w600, color: kTextTertiary, letterSpacing: 0.5)),
          const Spacer(),
          Icon(expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            size: 16, color: kTextTertiary),
        ]),
      ),
    );
  }
}

// ── Server item ─────────────────────────────────────────────────────────────────
class _ServerItem extends StatelessWidget {
  final String name;
  final String subtitle;
  final bool isActive;
  final bool isMain;
  final VoidCallback onTap;

  const _ServerItem({
    required this.name, required this.subtitle,
    required this.isActive, this.isMain = false, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? kTeal.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(children: [
          Icon(isMain ? Icons.public_rounded : Icons.groups_rounded,
            size: 16, color: isActive ? kTeal : kTextTertiary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: GoogleFonts.spaceGrotesk(
                fontSize: 13, fontWeight: FontWeight.w600, color: isActive ? kTeal : kTextPrimary)),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: GoogleFonts.spaceGrotesk(fontSize: 10, color: kTextTertiary)),
            ]),
          ),
          if (isActive)
            Container(width: 5, height: 5,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: kTeal)),
        ]),
      ),
    );
  }
}

// ── Tool item ────────────────────────────────────────────────────────────────────
class _ToolItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ToolItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(children: [
          Icon(icon, size: 16, color: kTextTertiary),
          const SizedBox(width: 8),
          Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 13, color: kTextPrimary)),
        ]),
      ),
    );
  }
}

// ── Small map button ────────────────────────────────────────────────────────────
class _MapButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  final String? label;

  const _MapButton({required this.icon, required this.onTap, this.color, this.label});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: kSurface.withOpacity(0.75),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: kBorder.withOpacity(0.5)),
        ),
        child: label != null
            ? Center(child: Text(label!, style: GoogleFonts.syne(
                fontSize: 10, fontWeight: FontWeight.w800,
                color: color ?? kTextSecondary)))
            : Icon(icon, color: color ?? kTextSecondary, size: 16),
      ),
    );
  }
}
