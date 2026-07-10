import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'map_screen.dart';

class TosAcceptanceScreen extends StatefulWidget {
  final String username;
  const TosAcceptanceScreen({super.key, required this.username});

  @override
  State<TosAcceptanceScreen> createState() => _TosAcceptanceScreenState();
}

class _TosAcceptanceScreenState extends State<TosAcceptanceScreen> {
  bool _accepted = false;
  bool _submitting = false;

  Future<void> _accept() async {
    setState(() => _submitting = true);
    HapticFeedback.mediumImpact();
    try {
      await ApiService().acceptTerms(widget.username, kCurrentTermsVersion);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, a, __) => const MapScreen(),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed: $e'),
          backgroundColor: kError,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(flex: 1),

              // ── Header ──
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: kAmber.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kAmber.withOpacity(0.3)),
                ),
                child: const Center(child: Text('📋', style: TextStyle(fontSize: 26))),
              ),
              const SizedBox(height: 20),
              Text('Terms of Service\nUpdated',
                style: GoogleFonts.syne(
                  fontSize: 32, fontWeight: FontWeight.w800,
                  color: kTextPrimary, height: 1.1, letterSpacing: -1.5,
                ),
              ),
              const SizedBox(height: 10),
              Text('Please review and accept the updated terms to continue.',
                style: GoogleFonts.spaceGrotesk(fontSize: 15, color: kTextSecondary, height: 1.5),
              ),

              const SizedBox(height: 24),

              // ── Terms content ──
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kSurface,
                    borderRadius: BorderRadius.circular(kRadiusLg),
                    border: Border.all(color: kBorder),
                  ),
                  child: FutureBuilder<String>(
                    future: rootBundle.loadString('assets/terms_of_service.md'),
                    builder: (_, snap) {
                      if (snap.hasData) {
                        return Markdown(
                          data: snap.data!,
                          styleSheet: MarkdownStyleSheet(
                            h1: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w800, color: kTextPrimary),
                            h2: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.w700, color: kTextPrimary),
                            p: GoogleFonts.spaceGrotesk(fontSize: 13, color: kTextSecondary, height: 1.5),
                            strong: GoogleFonts.spaceGrotesk(fontSize: 13, color: kTextPrimary, fontWeight: FontWeight.w700),
                            listBullet: GoogleFonts.spaceGrotesk(fontSize: 13, color: kTextSecondary),
                          ),
                        );
                      }
                      return const Center(child: CircularProgressIndicator(strokeWidth: 2, color: kTeal));
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Checkbox ──
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24, height: 24,
                    child: Checkbox(
                      value: _accepted,
                      onChanged: (v) => setState(() => _accepted = v ?? false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'I have read and agree to the Terms of Service',
                      style: GoogleFonts.spaceGrotesk(fontSize: 13, color: kTextSecondary, height: 1.4),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ── Accept button ──
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: (!_accepted || _submitting) ? null : _accept,
                  style: elevatedStyle(bg: kAmber),
                  child: _submitting
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: kBg))
                      : Text('Accept & Continue', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700)),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
