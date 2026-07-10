import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/cache_model.dart';
import '../models/checkin_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class CacheBottomSheet extends StatefulWidget {
  final CacheModel cache;
  final String currentUser;
  final VoidCallback onCheckIn;

  const CacheBottomSheet({
    super.key,
    required this.cache,
    required this.currentUser,
    required this.onCheckIn,
  });

  @override
  State<CacheBottomSheet> createState() => _CacheBottomSheetState();
}

class _CacheBottomSheetState extends State<CacheBottomSheet> {
  List<CheckInModel> _checkIns = [];
  bool _loadingCheckIns = true;
  bool _checkingIn = false;
  bool _checkedIn = false;
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCheckIns();
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCheckIns() async {
    try {
      final list = await ApiService().getCheckIns(widget.cache.id);
      if (!mounted) return;
      setState(() {
        _checkIns = list;
        _loadingCheckIns = false;
        _checkedIn = list.any((c) => c.username == widget.currentUser);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingCheckIns = false);
    }
  }

  Future<void> _doCheckIn() async {
    if (_checkedIn) return;
    setState(() => _checkingIn = true);
    HapticFeedback.mediumImpact();
    try {
      await ApiService().checkIn(
        cacheId:  widget.cache.id,
        username: widget.currentUser,
        note:     _noteCtrl.text.trim(),
      );
      widget.onCheckIn();
      if (!mounted) return;
      setState(() { _checkedIn = true; _checkingIn = false; });
      _loadCheckIns();
    } catch (e) {
      if (!mounted) return;
      setState(() => _checkingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.cache;
    final isOwn = c.username == widget.currentUser;
    final df = DateFormat('d MMM y • h:mm a');

    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.85,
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
                    onTap: () => Navigator.of(context).pop(),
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

          Expanded(
            child: ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                // ── Header card ────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kBorder),
                  ),
                  child: Row(children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: kSurface2,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kBorder),
                      ),
                      child: Center(child: Text(c.emoji, style: const TextStyle(fontSize: 24))),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text(c.username,
                            style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700, color: kTextPrimary)),
                          if (isOwn) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: kAmber.withOpacity(0.12), borderRadius: BorderRadius.circular(4), border: Border.all(color: kAmber.withOpacity(0.3))),
                              child: Text('yours', style: GoogleFonts.spaceGrotesk(fontSize: 9, color: kAmber, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ]),
                        const SizedBox(height: 2),
                        Text(df.format(c.createdAt),
                          style: GoogleFonts.spaceGrotesk(fontSize: 11, color: kTextSecondary)),
                      ]),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: kTeal.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: kTeal.withOpacity(0.2)),
                      ),
                      child: Column(children: [
                        Text('${c.checkInCount}',
                          style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w800, color: kTeal)),
                        Text('finds', style: GoogleFonts.spaceGrotesk(fontSize: 9, color: kTextSecondary)),
                      ]),
                    ),
                  ]),
                ),

                const SizedBox(height: 20),

                // ── Clue ──────────────────────────────────────────────────
                Text('Clue', style: GoogleFonts.spaceGrotesk(fontSize: 10, color: kTextSecondary, letterSpacing: 1, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: kBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kBorder),
                  ),
                  child: Text(c.message,
                    style: GoogleFonts.spaceGrotesk(fontSize: 14, color: kTextPrimary, height: 1.5)),
                ),

                // ── Photo ─────────────────────────────────────────────────
                if (c.photo != null && c.photo!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      base64Decode(c.photo!), fit: BoxFit.cover,
                      width: double.infinity, height: 200,
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // ── Check-in section ──────────────────────────────────────
                if (!isOwn && !_checkedIn) ...[
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 2,
                    maxLength: 120,
                    style: GoogleFonts.spaceGrotesk(fontSize: 14, color: kTextPrimary),
                    decoration: const InputDecoration(
                      hintText: 'Leave a note...',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _checkingIn ? null : _doCheckIn,
                      icon: _checkingIn
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: kBg))
                          : const Icon(Icons.check_circle_rounded, size: 18),
                      label: Text(_checkingIn ? 'Logging...' : 'I Was Here!'),
                    ),
                  ),
                ],

                if (_checkedIn && !isOwn)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kTeal.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kTeal.withOpacity(0.25)),
                    ),
                    child: Row(children: [
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: kTeal.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.check_circle_rounded, color: kTeal, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Text('You found this cache!',
                        style: GoogleFonts.spaceGrotesk(fontSize: 14, color: kTeal, fontWeight: FontWeight.w600)),
                    ]),
                  ),

                const SizedBox(height: 24),

                // ── Recent finds ──────────────────────────────────────────
                Row(children: [
                  Icon(Icons.people_rounded, size: 14, color: kTextSecondary),
                  const SizedBox(width: 6),
                  Text('Recent finds', style: GoogleFonts.spaceGrotesk(
                    fontSize: 11, color: kTextSecondary, letterSpacing: 0.5, fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 10),

                if (_loadingCheckIns)
                  const Padding(padding: EdgeInsets.all(20), child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: kTeal))))
                else if (_checkIns.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: kBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kBorder),
                    ),
                    child: Center(
                      child: Text('No finds yet — be the first!',
                        style: GoogleFonts.spaceGrotesk(fontSize: 13, color: kTextSecondary)),
                    ),
                  )
                else
                  ..._checkIns.map((ci) => _CheckInTile(checkIn: ci)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _CheckInTile extends StatelessWidget {
  final CheckInModel checkIn;
  const _CheckInTile({required this.checkIn});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: kSurface2,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kBorder),
          ),
          child: Center(child: Text(
            checkIn.username.isNotEmpty ? checkIn.username[0].toUpperCase() : '?',
            style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w700, color: kTeal),
          )),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(checkIn.username,
                style: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.w600, color: kTextPrimary)),
              const Spacer(),
              Text(DateFormat('d MMM').format(checkIn.createdAt),
                style: GoogleFonts.spaceGrotesk(fontSize: 10, color: kTextSecondary)),
            ]),
            if (checkIn.note.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(checkIn.note,
                style: GoogleFonts.spaceGrotesk(fontSize: 12, color: kTextSecondary, height: 1.3)),
            ],
          ]),
        ),
      ]),
    );
  }
}
