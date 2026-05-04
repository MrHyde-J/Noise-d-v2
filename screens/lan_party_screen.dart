import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/crt_widgets.dart';
import '../theme/crt_theme.dart';

class LanPartyScreen extends StatefulWidget {
  const LanPartyScreen({super.key});

  @override
  State<LanPartyScreen> createState() => _LanPartyScreenState();
}

class _LanPartyScreenState extends State<LanPartyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _radarCtrl;
  String? _connected;

  final List<_NearbyUser> _users = [
    _NearbyUser(name: 'MARK_PC', angle: 0.7, radius: 0.55),
    _NearbyUser(name: 'JESS_486', angle: 2.1, radius: 0.38),
    _NearbyUser(name: 'CMPTR_KID', angle: 4.5, radius: 0.60),
  ];

  final List<_UnlockItem> _unlockables = [
    _UnlockItem(name: 'DUNE II EMULATOR', unlocked: false),
    _UnlockItem(name: 'SHARED PIXEL TOWN', unlocked: false),
    _UnlockItem(name: 'STREET FIGHTER II', unlocked: true),
  ];

  @override
  void initState() {
    super.initState();
    _radarCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
  }

  @override
  void dispose() {
    _radarCtrl.dispose();
    super.dispose();
  }

  void _connectUser(String name) {
    setState(() {
      _connected = name;
      // Unlock random item
      final locked = _unlockables.where((u) => !u.unlocked).toList();
      if (locked.isNotEmpty) {
        locked.first.unlocked = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('C:\\NOISE_D\\LAN\\ — BLUETOOTH P2P SOCIAL (30FT RADIUS)',
            style: crtText(size: 11, color: CRTColors.greenFaint, letterSpacing: 1.5)),
        const SizedBox(height: 6),
        Center(
          child: Text('SCANNING FOR NEARBY USERS...',
              style: crtText(
                  size: 13, color: CRTColors.greenFaint, letterSpacing: 1)),
        ),
        const SizedBox(height: 14),

        // Radar
        Center(
          child: SizedBox(
            width: 200,
            height: 200,
            child: AnimatedBuilder(
              animation: _radarCtrl,
              builder: (_, __) => CustomPaint(
                painter: _RadarPainter(
                    sweep: _radarCtrl.value * 2 * pi, users: _users),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // User chips
        Center(
          child: Text('NEARBY USERS FOUND:',
              style: crtText(size: 15, color: CRTColors.green, letterSpacing: 1)),
        ),
        const SizedBox(height: 8),
        Center(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _users
                .map((u) => _UserChip(
                      user: u,
                      isConnected: _connected == u.name,
                      onTap: () => _connectUser(u.name),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 10),

        Center(
          child: Text(
            _connected != null
                ? '✓ CONNECTED TO $_connected — CO-OP UNLOCKED'
                : '◉ ${_users.length} USERS IN RANGE — TAP TO CONNECT',
            style: crtText(
              size: 12,
              color: _connected != null ? CRTColors.amber : CRTColors.greenFaint,
              letterSpacing: 1,
            ),
          ),
        ),

        const SizedBox(height: 16),
        Container(height: 1, color: CRTColors.border),
        const SizedBox(height: 12),

        Text('UNLOCKABLE WITH LAN:',
            style: crtText(size: 12, color: CRTColors.greenFaint, letterSpacing: 1.5)),
        const SizedBox(height: 8),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _unlockables
              .map((item) => _UnlockChip(item: item))
              .toList(),
        ),
      ],
    );
  }
}

// ─── Radar Painter ────────────────────────────────────────────────────────────
class _RadarPainter extends CustomPainter {
  final double sweep;
  final List<_NearbyUser> users;

  _RadarPainter({required this.sweep, required this.users});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = min(cx, cy);

    final bgPaint = Paint()..color = const Color(0xFF060C03);
    canvas.drawCircle(Offset(cx, cy), r, bgPaint);

    // Rings
    final ringPaint = Paint()
      ..color = CRTColors.green.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final fr in [0.33, 0.66, 1.0]) {
      canvas.drawCircle(Offset(cx, cy), r * fr, ringPaint);
    }

    // Crosshairs
    final crossPaint = Paint()
      ..color = CRTColors.green.withOpacity(0.15)
      ..strokeWidth = 0.8;
    canvas.drawLine(Offset(cx - r, cy), Offset(cx + r, cy), crossPaint);
    canvas.drawLine(Offset(cx, cy - r), Offset(cx, cy + r), crossPaint);

    // Sweep
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        startAngle: sweep - 0.4,
        endAngle: sweep,
        colors: [Colors.transparent, CRTColors.green.withOpacity(0.45)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    canvas.drawCircle(Offset(cx, cy), r, sweepPaint);

    // Border
    final borderPaint = Paint()
      ..color = CRTColors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(cx, cy), r, borderPaint);

    // Center dot
    canvas.drawCircle(
        Offset(cx, cy), 5, Paint()..color = CRTColors.green);

    // User dots
    for (final user in users) {
      final ux = cx + cos(user.angle) * r * user.radius;
      final uy = cy + sin(user.angle) * r * user.radius;
      final opacity =
          ((sweep - user.angle) % (2 * pi) < 0.8) ? 1.0 : 0.5;
      canvas.drawCircle(
        Offset(ux, uy),
        5,
        Paint()..color = CRTColors.amber.withOpacity(opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) => old.sweep != sweep;
}

// ─── Data classes ─────────────────────────────────────────────────────────────
class _NearbyUser {
  final String name;
  final double angle;
  final double radius;
  _NearbyUser({required this.name, required this.angle, required this.radius});
}

class _UnlockItem {
  final String name;
  bool unlocked;
  _UnlockItem({required this.name, required this.unlocked});
}

// ─── User Chip ────────────────────────────────────────────────────────────────
class _UserChip extends StatelessWidget {
  final _NearbyUser user;
  final bool isConnected;
  final VoidCallback onTap;

  const _UserChip(
      {required this.user, required this.isConnected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(
            color: isConnected ? CRTColors.amber : CRTColors.greenMid,
            width: 1.5,
          ),
          color: isConnected
              ? CRTColors.amber.withOpacity(0.1)
              : Colors.transparent,
        ),
        child: Text(
          isConnected ? '✓ ${user.name}' : user.name,
          style: crtText(
            size: 16,
            color: isConnected ? CRTColors.amber : CRTColors.green,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

// ─── Unlock Chip ──────────────────────────────────────────────────────────────
class _UnlockChip extends StatelessWidget {
  final _UnlockItem item;
  const _UnlockChip({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(
          color: item.unlocked ? CRTColors.amber : CRTColors.border,
          width: 1,
        ),
      ),
      child: Text(
        item.unlocked ? '▶ ${item.name}' : '🔒 ${item.name}',
        style: crtText(
          size: 13,
          color: item.unlocked ? CRTColors.amber : CRTColors.greenDim,
          letterSpacing: 1,
        ),
      ),
    );
  }
}