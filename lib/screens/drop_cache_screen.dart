import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../constants.dart';
import '../models/cache_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class DropCacheSheet extends StatefulWidget {
  final String username;
  final String? serverName;
  final String? serverId;
  final ValueChanged<CacheModel> onCacheDropped;

  const DropCacheSheet({
    super.key,
    required this.username,
    this.serverName,
    this.serverId,
    required this.onCacheDropped,
  });

  @override
  State<DropCacheSheet> createState() => _DropCacheSheetState();
}

class _DropCacheSheetState extends State<DropCacheSheet> {
  final _msgCtrl = TextEditingController();
  String _selectedEmoji = '🌴';
  Position? _position;
  bool _locating = true;
  bool _dropping = false;
  String? _locError;
  final _picker = ImagePicker();
  File? _photoFile;
  String? _photoBase64;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _getLocation() async {
    setState(() { _locating = true; _locError = null; });
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('Location services are off');
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) throw Exception('Permission denied');
      }
      if (perm == LocationPermission.deniedForever) {
        throw Exception('Permission permanently denied');
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (!mounted) return;
      setState(() { _position = pos; _locating = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _locError = e.toString(); _locating = false; });
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final xfile = await _picker.pickImage(
        source: source, maxWidth: 1024, maxHeight: 1024, imageQuality: 75,
      );
      if (xfile == null) return;
      final file = File(xfile.path);
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoFile = file;
        _photoBase64 = base64Encode(bytes);
      });
    } catch (_) {}
  }

  void _showPhotoSheet() {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      backgroundColor: kSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: kBorder),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4,
              decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: kTeal),
              title: const Text('Take Photo'),
              onTap: () { Navigator.pop(context); _pickPhoto(ImageSource.camera); },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: kTeal),
              title: const Text('Choose from Gallery'),
              onTap: () { Navigator.pop(context); _pickPhoto(ImageSource.gallery); },
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _drop() async {
    if (_position == null) return;
    final msg = _msgCtrl.text.trim();
    if (msg.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Add a clue or message first!',
            style: GoogleFonts.spaceGrotesk()),
          backgroundColor: kError,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }
    setState(() => _dropping = true);
    HapticFeedback.heavyImpact();
    try {
      final cache = await ApiService().dropCache(
        username: widget.username,
        lat:      _position!.latitude,
        lng:      _position!.longitude,
        message:  msg,
        emoji:    _selectedEmoji,
        photo:    _photoBase64,
        serverId: widget.serverId,
      );
      if (!mounted) return;
      Navigator.pop(context);
      widget.onCacheDropped(cache);
    } catch (e) {
      if (!mounted) return;
      setState(() => _dropping = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Drop failed: $e', style: GoogleFonts.spaceGrotesk()),
          backgroundColor: kError,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _position;
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: kBorder)),
        ),
        child: Column(children: [
          // ── Handle + close ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(width: 36, height: 4,
                  decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(2)),
                ),
                Positioned(
                  right: 12,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(color: kSurface2, borderRadius: BorderRadius.circular(8), border: Border.all(color: kBorder)),
                      child: const Icon(Icons.close_rounded, size: 14, color: kTextSecondary),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // ── Title ───────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(children: [
              Text('Drop a Cache', style: GoogleFonts.syne(
                fontSize: 20, fontWeight: FontWeight.w700, color: kTextPrimary)),
              const Spacer(),
              if (widget.serverName != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: kAmber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: kAmber.withOpacity(0.25)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.groups_rounded, size: 11, color: kAmber),
                    const SizedBox(width: 4),
                    Text(widget.serverName!, style: GoogleFonts.spaceGrotesk(
                      fontSize: 10, color: kAmber, fontWeight: FontWeight.w600)),
                  ]),
                ),
            ]),
          ),
          const Divider(color: kBorder, height: 1),
          Expanded(
            child: ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                // ── Location ──────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: kBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kBorder),
                  ),
                  child: _locating
                      ? Row(children: [
                          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: kTeal)),
                          const SizedBox(width: 10),
                          Text('Getting your location...', style: GoogleFonts.spaceGrotesk(fontSize: 13, color: kTextSecondary)),
                        ])
                      : _locError != null
                          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('Location error', style: GoogleFonts.spaceGrotesk(color: kError, fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 4),
                              Text(_locError!, style: GoogleFonts.spaceGrotesk(fontSize: 11, color: kTextTertiary)),
                              const SizedBox(height: 8),
                              TextButton(onPressed: _getLocation, child: const Text('Retry')),
                            ])
                          : Row(children: [
                              Container(width: 32, height: 32,
                                decoration: BoxDecoration(color: kTeal.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                                child: const Icon(Icons.my_location_rounded, color: kTeal, size: 16),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('Location pinned', style: GoogleFonts.spaceGrotesk(color: kTeal, fontWeight: FontWeight.w600, fontSize: 12)),
                                Text('${c!.latitude.toStringAsFixed(5)}, ${c.longitude.toStringAsFixed(5)}',
                                  style: GoogleFonts.spaceGrotesk(fontSize: 10, color: kTextTertiary)),
                              ])),
                            ]),
                ),
                const SizedBox(height: 20),

                // ── Section label ─────────────────────────────────────────
                Text('Cache type', style: GoogleFonts.spaceGrotesk(fontSize: 10, color: kTextTertiary, letterSpacing: 1, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: kCacheTypes.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (_, i) {
                      final t = kCacheTypes[i];
                      final sel = _selectedEmoji == t['emoji'];
                      return GestureDetector(
                        onTap: () { HapticFeedback.selectionClick(); setState(() => _selectedEmoji = t['emoji']!); },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 60,
                          decoration: BoxDecoration(
                            color: sel ? kTeal.withOpacity(0.1) : kBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: sel ? kTeal.withOpacity(0.5) : kBorder),
                          ),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Text(t['emoji']!, style: const TextStyle(fontSize: 20)),
                            Text(t['label']!, style: GoogleFonts.spaceGrotesk(fontSize: 8, color: sel ? kTeal : kTextTertiary, fontWeight: FontWeight.w600)),
                          ]),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // ── Photo ──────────────────────────────────────────────────
                Text('Photo', style: GoogleFonts.spaceGrotesk(fontSize: 10, color: kTextTertiary, letterSpacing: 1, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _showPhotoSheet,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: _photoBase64 != null ? 160 : 52,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: _photoBase64 != null ? kBg : kBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _photoBase64 != null ? kTeal.withOpacity(0.4) : kBorder),
                    ),
                    child: _photoBase64 != null
                        ? Stack(fit: StackFit.expand, children: [
                            ClipRRect(borderRadius: BorderRadius.circular(11),
                              child: Image.memory(base64Decode(_photoBase64!), fit: BoxFit.cover),
                            ),
                            Positioned(top: 6, right: 6,
                              child: GestureDetector(
                                onTap: () => setState(() { _photoFile = null; _photoBase64 = null; }),
                                child: Container(padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)),
                                  child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                                ),
                              ),
                            ),
                          ])
                        : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(Icons.camera_alt_rounded, color: kTextTertiary, size: 18),
                            const SizedBox(width: 6),
                            Text('Add a photo', style: GoogleFonts.spaceGrotesk(fontSize: 13, color: kTextTertiary)),
                          ]),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Clue / message ────────────────────────────────────────
                Text('Clue', style: GoogleFonts.spaceGrotesk(fontSize: 10, color: kTextTertiary, letterSpacing: 1, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _msgCtrl,
                  maxLines: 3,
                  maxLength: 280,
                  style: GoogleFonts.spaceGrotesk(fontSize: 14, color: kTextPrimary),
                  decoration: const InputDecoration(
                    hintText: "What's here? Leave a clue...",
                    contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Drop button ───────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: (_dropping || _position == null) ? null : _drop,
                    style: ElevatedButton.styleFrom(backgroundColor: _position != null ? kTeal : kBorder),
                    child: _dropping
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: kBg))
                        : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Text(_selectedEmoji, style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Text('Drop Cache Here', style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700)),
                          ]),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
