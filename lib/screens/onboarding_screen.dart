import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'map_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final _userCtrl = TextEditingController();
  final _pwCtrl  = TextEditingController();
  final _pwFocus = FocusNode();
  bool _loading   = false;
  bool _isLogin   = false;
  bool _obscure   = true;
  bool _pwError   = false;
  bool _termsAccepted = false;
  String? _error;
  final _picker = ImagePicker();
  String? _avatarBase64;
  late AnimationController _anim;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade  = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    Future.delayed(const Duration(milliseconds: 200), () => _anim.forward());
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _pwCtrl.dispose();
    _pwFocus.dispose();
    _anim.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      final xfile = await _picker.pickImage(
        source: source, maxWidth: 400, maxHeight: 400, imageQuality: 80,
      );
      if (xfile == null) return;
      final bytes = await File(xfile.path).readAsBytes();
      if (!mounted) return;
      setState(() => _avatarBase64 = base64Encode(bytes));
    } catch (_) {}
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusLg),
          side: const BorderSide(color: kBorder),
        ),
        title: Row(children: [
          Icon(Icons.description_rounded, color: kTeal, size: 20),
          const SizedBox(width: 8),
          Text('Terms of Service',
            style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w700, color: kTextPrimary)),
        ]),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close', style: GoogleFonts.spaceGrotesk(color: kTextSecondary, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Future<void> _showPostLoginTermsDialog() async {
    final agreed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: kSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusLg),
          side: const BorderSide(color: kBorder),
        ),
        title: Row(children: [
          Icon(Icons.description_rounded, color: kAmber, size: 20),
          const SizedBox(width: 8),
          Text('Updated Terms',
            style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w700, color: kTextPrimary)),
        ]),
        content: SizedBox(
          width: double.maxFinite,
          height: 350,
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
                  ),
                );
              }
              return const Center(child: CircularProgressIndicator(strokeWidth: 2, color: kTeal));
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Decline', style: GoogleFonts.spaceGrotesk(color: kError, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: elevatedStyle(bg: kAmber),
            child: Text('Accept', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (agreed == true && mounted) {
      await ApiService().acceptTerms(_userCtrl.text.trim(), kCurrentTermsVersion);
    }
    return;
  }

  Future<void> _submit() async {
    final name = _userCtrl.text.trim();
    final pw   = _pwCtrl.text;

    if (name.isEmpty) { setState(() => _error = 'Enter a trail name'); return; }
    if (name.length < 2) { setState(() => _error = 'At least 2 characters'); return; }
    if (pw.isEmpty) { setState(() { _error = 'Enter a password'; _pwError = true; }); return; }
    if (!_isLogin && pw.length < 4) { setState(() { _error = 'Password at least 4 characters'; _pwError = true; }); return; }
    if (!_isLogin && !_termsAccepted) { setState(() => _error = 'You must accept the Terms of Service'); return; }

    setState(() { _loading = true; _error = null; _pwError = false; });
    HapticFeedback.mediumImpact();

    try {
      if (_isLogin) {
        await ApiService().login(name, pw);
      } else {
        await ApiService().register(name, pw);
        await ApiService().acceptTerms(name, kCurrentTermsVersion);
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', name);
      if (_avatarBase64 != null) await prefs.setString('avatar', _avatarBase64!);
      final token = ApiService().token;
      if (token != null) await prefs.setString('authToken', token);

      if (_isLogin && mounted) {
        final hasAccepted = await ApiService().hasAcceptedTerms(name, kCurrentTermsVersion);
        if (!hasAccepted) {
          await _showPostLoginTermsDialog();
        }
      }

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
      setState(() {
        _loading = false;
        _error = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(flex: 2),

                  // ── Logo ──
                  Row(children: [
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        color: kTeal.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kTeal.withOpacity(0.3)),
                      ),
                      child: const Center(child: Text('📍', style: TextStyle(fontSize: 26))),
                    ),
                    const SizedBox(width: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('501 Cache', style: GoogleFonts.syne(
                        fontSize: 26, fontWeight: FontWeight.w800,
                        color: kTextPrimary, letterSpacing: -1,
                      )),
                      Text('Belize Scavenger Hunt', style: GoogleFonts.spaceGrotesk(
                        fontSize: 12, color: kTeal, letterSpacing: 1.2, fontWeight: FontWeight.w500,
                      )),
                    ]),
                  ]),

                  const SizedBox(height: 48),

                  Text(_isLogin ? 'Welcome\nback.' : 'Create your\naccount.',
                    style: GoogleFonts.syne(
                      fontSize: 38, fontWeight: FontWeight.w800,
                      color: kTextPrimary, height: 1.1, letterSpacing: -1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(_isLogin
                    ? 'Sign in to find caches near you.'
                    : 'Set a trail name and password.\nYou\'ll use these to sign in.',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 15, color: kTextSecondary, height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Avatar (register only) ──
                  if (!_isLogin) Center(
                    child: GestureDetector(
                      onTap: () {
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
                                  onTap: () { Navigator.pop(context); _pickAvatar(ImageSource.camera); },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.photo_library_rounded, color: kTeal),
                                  title: const Text('Choose from Gallery'),
                                  onTap: () { Navigator.pop(context); _pickAvatar(ImageSource.gallery); },
                                ),
                              ]),
                            ),
                          ),
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 88, height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _avatarBase64 != null ? Colors.transparent : kSurface2,
                          border: Border.all(
                            color: _avatarBase64 != null ? kTeal : kBorder,
                            width: _avatarBase64 != null ? 2.5 : 1.5,
                          ),
                          boxShadow: _avatarBase64 != null
                              ? [BoxShadow(color: kTeal.withOpacity(0.3), blurRadius: 16)]
                              : null,
                        ),
                        child: _avatarBase64 != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(44),
                                child: Image.memory(base64Decode(_avatarBase64!), fit: BoxFit.cover),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera_alt_rounded, color: kTextSecondary, size: 22),
                                  const SizedBox(height: 4),
                                  Text('Photo', style: GoogleFonts.spaceGrotesk(
                                    fontSize: 10, color: kTextSecondary, fontWeight: FontWeight.w600)),
                                ],
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Username ──
                  TextField(
                    controller: _userCtrl,
                    autofocus: true,
                    maxLength: 20,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _pwFocus.requestFocus(),
                    onChanged: (_) => setState(() => _error = null),
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 18, color: kTextPrimary, fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Trail name',
                      counterText: '',
                      errorText: _error,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 14, right: 10),
                        child: Text('🏕️', style: TextStyle(fontSize: 20)),
                      ),
                      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ── Password ──
                  TextField(
                    controller: _pwCtrl,
                    focusNode: _pwFocus,
                    obscureText: _obscure,
                    maxLength: 64,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    onChanged: (_) => setState(() => _pwError = false),
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 16, color: kTextPrimary, fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Password',
                      counterText: '',
                      errorText: _pwError ? (_isLogin ? 'Enter your password' : 'At least 4 characters') : null,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 14, right: 10),
                        child: Icon(Icons.lock_rounded, size: 20, color: kTextSecondary),
                      ),
                      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                          size: 18, color: kTextSecondary),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),

                  // ── Terms checkbox (register only) ──
                  if (!_isLogin) Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24, height: 24,
                          child: Checkbox(
                            value: _termsAccepted,
                            onChanged: (v) => setState(() => _termsAccepted = v ?? false),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: _showTermsDialog,
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.spaceGrotesk(fontSize: 12, color: kTextSecondary, height: 1.4),
                                children: [
                                  const TextSpan(text: 'I agree to the '),
                                  TextSpan(
                                    text: 'Terms of Service',
                                    style: GoogleFonts.spaceGrotesk(fontSize: 12, color: kTeal, fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── CTA ──
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: kBg))
                          : Text(_isLogin ? 'Sign In' : 'Start Hunting'),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ── Toggle login/register ──
                  Center(
                    child: GestureDetector(
                      onTap: () => setState(() { _isLogin = !_isLogin; _error = null; _pwError = false; _termsAccepted = false; }),
                      child: Text(
                        _isLogin ? "Don't have an account? Create one" : 'Already have an account? Sign in',
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 13, color: kTeal, fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const Spacer(flex: 3),

                  Center(
                    child: Text('Made for Belize 🇧🇿',
                      style: GoogleFonts.spaceGrotesk(fontSize: 12, color: kTextSecondary)),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
