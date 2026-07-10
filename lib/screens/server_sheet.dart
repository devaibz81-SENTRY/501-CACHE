import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/server_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class ServerSheet extends StatefulWidget {
  final String currentUser;
  final String? activeServerId;
  final ValueChanged<String?> onServerSelected;

  const ServerSheet({
    super.key,
    required this.currentUser,
    this.activeServerId,
    required this.onServerSelected,
  });

  @override
  State<ServerSheet> createState() => _ServerSheetState();
}

class _ServerSheetState extends State<ServerSheet> {
  List<ServerModel> _servers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await ApiService().getUserServers(widget.currentUser);
      if (!mounted) return;
      setState(() { _servers = list; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _createServer() {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (_) => _ServerDialog(
        title: 'Create Server',
        onSubmit: (name, password) async {
          try {
            await ApiService().createServer(
              name: name,
              password: password,
              creatorUsername: widget.currentUser,
            );
            widget.onServerSelected(null);
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed: $e')),
              );
            }
          }
        },
      ),
    );
  }

  void _joinServer() {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (_) => _ServerDialog(
        title: 'Join Server',
        isJoin: true,
        onSubmit: (serverId, password) async {
          try {
            await ApiService().joinServer(
              serverId: serverId,
              password: password,
              username: widget.currentUser,
            );
            widget.onServerSelected(null);
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed: $e')),
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.8,
      expand: false,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: kBorder)),
        ),
        child: Column(children: [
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(children: [
              Text('Servers', style: GoogleFonts.syne(
                fontSize: 18, fontWeight: FontWeight.w700, color: kTextPrimary)),
              const Spacer(),
              GestureDetector(
                onTap: _createServer,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: kTeal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: kTeal.withOpacity(0.25)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.add_rounded, size: 12, color: kTeal),
                    const SizedBox(width: 4),
                    Text('Create', style: GoogleFonts.spaceGrotesk(fontSize: 10, color: kTeal, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _joinServer,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: kAmber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: kAmber.withOpacity(0.25)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.login_rounded, size: 11, color: kAmber),
                    const SizedBox(width: 4),
                    Text('Join', style: GoogleFonts.spaceGrotesk(fontSize: 10, color: kAmber, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ]),
          ),
          const Divider(color: kBorder, height: 1),
          Expanded(
            child: ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                _ServerTile(
                  name: 'Main Server', subtitle: 'Public caches — visible to everyone',
                  isActive: widget.activeServerId == null, isMain: true,
                  onTap: () { Navigator.pop(context); widget.onServerSelected(null); },
                ),
                const SizedBox(height: 12),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: kTeal)),
                  )
                else if (_servers.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: kBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: kBorder),
                    ),
                    child: Center(
                      child: Text('No servers yet',
                        style: GoogleFonts.spaceGrotesk(fontSize: 13, color: kTextTertiary)),
                    ),
                  )
                else
                  ..._servers.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ServerTile(
                      name: s.name,
                      subtitle: '${s.memberCount} member · ${s.cacheCount} cache · code: ${s.code}',
                      isActive: widget.activeServerId == s.id,
                      onTap: () { Navigator.pop(context); widget.onServerSelected(s.id); },
                    ),
                  )),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _ServerTile extends StatelessWidget {
  final String name;
  final String subtitle;
  final bool isActive;
  final bool isMain;
  final VoidCallback onTap;

  const _ServerTile({
    required this.name,
    required this.subtitle,
    required this.isActive,
    this.isMain = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? kTeal.withOpacity(0.08) : kBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? kTeal.withOpacity(0.5) : kBorder,
          ),
        ),
        child: Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: isMain ? kTeal.withOpacity(0.12) : kAmber.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Icon(
                isMain ? Icons.public_rounded : Icons.groups_rounded,
                color: isMain ? kTeal : kAmber, size: 18,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: isActive ? kTeal : kTextPrimary,
                ),
              ),
              Text(subtitle,
                style: GoogleFonts.spaceGrotesk(fontSize: 10, color: kTextTertiary)),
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

class _ServerDialog extends StatefulWidget {
  final String title;
  final bool isJoin;
  final Function(String nameOrId, String password) onSubmit;

  const _ServerDialog({
    required this.title,
    this.isJoin = false,
    required this.onSubmit,
  });

  @override
  State<_ServerDialog> createState() => _ServerDialogState();
}

class _ServerDialogState extends State<_ServerDialog> {
  final _nameCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.isJoin ? 'Server ID or Code' : 'Server Name';
    final hint = widget.isJoin ? 'Paste server ID or join code' : 'e.g. Belize Night Hunt';

    return AlertDialog(
      backgroundColor: kSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: kBorder),
      ),
      title: Text(widget.title, style: GoogleFonts.syne(
        fontSize: 18, fontWeight: FontWeight.w700, color: kTextPrimary)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(
          controller: _nameCtrl,
          style: GoogleFonts.spaceGrotesk(fontSize: 14, color: kTextPrimary),
          decoration: InputDecoration(hintText: hint, labelText: label,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _pwCtrl,
          obscureText: _obscure,
          style: GoogleFonts.spaceGrotesk(fontSize: 14, color: kTextPrimary),
          decoration: InputDecoration(
            hintText: 'Server password', labelText: 'Password',
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            suffixIcon: IconButton(
              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, size: 16),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
        ),
      ]),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _loading ? null : () async {
            final val = _nameCtrl.text.trim();
            final pw = _pwCtrl.text.trim();
            if (val.isEmpty || pw.isEmpty) return;
            setState(() => _loading = true);
            try {
              await widget.onSubmit(val, pw);
              if (context.mounted) Navigator.pop(context);
            } catch (_) {
              if (context.mounted) setState(() => _loading = false);
            }
          },
          child: _loading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(widget.isJoin ? 'Join' : 'Create'),
        ),
      ],
    );
  }
}
