import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/crt_widgets.dart';
import '../theme/crt_theme.dart';

class BootScreen extends StatefulWidget {
  final VoidCallback onBootComplete;
  const BootScreen({super.key, required this.onBootComplete});

  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen> {
  final List<_BootLine> _lines = [
    _BootLine('NOISE(D) OS v1.0 — INITIALIZING...', CRTColors.green, 0),
    _BootLine('LOADING RETRO KERNEL.............  OK', CRTColors.green, 500),
    _BootLine('MOUNTING CRT FILESYSTEM..........  OK', CRTColors.green, 1000),
    _BootLine('INITIALIZING AUDIO ENGINE........  [♩ ♫ ♩]', CRTColors.green, 1500),
    _BootLine('TENSORFLOW LITE MODEL............  LOADED', CRTColors.green, 2000),
    _BootLine('CONNECTING FIREBASE..............  OK', CRTColors.green, 2500),
    _BootLine('GOOGLE CALENDAR SYNC.............  AUTHENTICATED', CRTColors.green, 3000),
    _BootLine('SPOTIFY API......................  CONNECTED', CRTColors.green, 3500),
    _BootLine('', CRTColors.green, 4000),
    _BootLine('WARNING: HIGH ANXIETY DETECTED', CRTColors.amber, 4200),
    _BootLine('DEFRAGMENTATION RECOMMENDED.', CRTColors.amber, 4600),
    _BootLine('', CRTColors.green, 5000),
    _BootLine('WELCOME. THE INTERNET IS LOUD.', CRTColors.green, 5200),
    _BootLine('THIS IS YOUR DIAL-UP SANCTUARY.', CRTColors.green, 5600),
  ];

  final List<bool> _visible = [];
  final List<Timer> _timers = [];

  @override
  void initState() {
    super.initState();
    _visible.addAll(List.filled(_lines.length, false));

    for (int i = 0; i < _lines.length; i++) {
      final timer = Timer(Duration(milliseconds: _lines[i].delayMs), () {
        if (mounted) setState(() => _visible[i] = true);
      });
      _timers.add(timer);
    }

    final doneTimer = Timer(const Duration(milliseconds: 6800), () {
      if (mounted) widget.onBootComplete();
    });
    _timers.add(doneTimer);
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CRTColors.bgDeep,
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ..._lines.asMap().entries.map((entry) {
            final i = entry.key;
            final line = entry.value;
            return AnimatedOpacity(
              opacity: _visible[i] ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 150),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: line.text.isEmpty
                    ? const SizedBox(height: 8)
                    : Text(
                        line.text,
                        style: crtText(
                          size: 13,
                          color: line.color,
                          letterSpacing: 1.5,
                        ),
                      ),
              ),
            );
          }),
          const SizedBox(height: 16),
          if (_visible.last)
            Row(
              children: [
                Text('> ', style: crtText(size: 13, color: CRTColors.green)),
                const BlinkingCursor(),
              ],
            ),
        ],
      ),
    );
  }
}

class _BootLine {
  final String text;
  final Color color;
  final int delayMs;
  const _BootLine(this.text, this.color, this.delayMs);
}