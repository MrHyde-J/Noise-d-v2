import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/crt_widgets.dart';
import '../theme/crt_theme.dart';

class ShredderScreen extends StatefulWidget {
  const ShredderScreen({super.key});

  @override
  State<ShredderScreen> createState() => _ShredderScreenState();
}

class _ShredderScreenState extends State<ShredderScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _ctrl = TextEditingController();
  int _charCount = 0;
  double _anxiety = 0.0;
  String _anxietyLabel = 'LOW';
  Color _anxietyColor = CRTColors.green;
  String _aiTip = 'TIP: TYPING SPEED NORMAL — CONTINUE';

  bool _shredding = false;
  late AnimationController _shredCtrl;
  late Animation<double> _shredAnim;

  DateTime? _lastType;
  Timer? _speedTimer;
  double _typingSpeed = 0.0;

  @override
  void initState() {
    super.initState();
    _shredCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _shredAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shredCtrl, curve: Curves.easeIn),
    );
    _ctrl.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final now = DateTime.now();
    if (_lastType != null) {
      final diff = now.difference(_lastType!).inMilliseconds;
      _typingSpeed = diff > 0 ? (1000 / diff) : 0;
    }
    _lastType = now;

    setState(() {
      _charCount = _ctrl.text.length;
      // Anxiety driven by char count & typing speed
      _anxiety = (_charCount * 0.8 + _typingSpeed * 30).clamp(0.0, 100.0);

      if (_anxiety < 30) {
        _anxietyLabel = 'LOW';
        _anxietyColor = CRTColors.green;
        _aiTip = 'TIP: TYPING SPEED NORMAL — CONTINUE';
      } else if (_anxiety < 65) {
        _anxietyLabel = 'MODERATE';
        _anxietyColor = CRTColors.amber;
        _aiTip = 'TIP: ELEVATED ANXIETY DETECTED — BREATHE SLOWLY';
      } else {
        _anxietyLabel = 'HIGH';
        _anxietyColor = CRTColors.red;
        _aiTip = 'WARNING: CRT FUZZING — SHRED RECOMMENDED NOW';
      }
    });
  }

  Future<void> _shred() async {
    if (_ctrl.text.trim().isEmpty) return;
    setState(() => _shredding = true);
    await _shredCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _ctrl.clear();
    _shredCtrl.reset();
    if (mounted) {
      setState(() {
        _shredding = false;
        _anxiety = 5.0;
        _anxietyLabel = 'LOW';
        _anxietyColor = CRTColors.green;
        _aiTip = 'TIP: ANXIETIES DESTROYED — WELL DONE';
      });
    }
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onTextChanged);
    _ctrl.dispose();
    _shredCtrl.dispose();
    _speedTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('C:\\NOISE_D\\SHREDDER\\ — NOTEPAD.EXE (CATHARTIC EDITION)',
            style: crtText(size: 11, color: CRTColors.greenFaint, letterSpacing: 1.5)),
        const SizedBox(height: 6),
        Text('TYPE YOUR ANXIETIES. HIT [SHRED] TO DESTROY THEM.',
            style: crtText(size: 13, color: CRTColors.greenFaint, letterSpacing: 1)),
        const SizedBox(height: 12),

        // Text area
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: CRTColors.border, width: 1),
            color: CRTColors.bgSurface,
          ),
          padding: const EdgeInsets.all(10),
          child: AnimatedBuilder(
            animation: _shredAnim,
            builder: (_, child) {
              return ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: _shredding ? (1.0 - _shredAnim.value) : 1.0,
                  child: child,
                ),
              );
            },
            child: TextField(
              controller: _ctrl,
              maxLines: 7,
              style: crtText(size: 17, color: CRTColors.green, letterSpacing: 1),
              cursorColor: CRTColors.amber,
              cursorWidth: 10,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText:
                    'I am worried about my presentation...\nI feel overwhelmed by notifications...\nI cannot focus for more than 10 minutes...',
                hintStyle: crtText(
                    size: 15, color: CRTColors.greenDim, letterSpacing: 1),
              ),
            ),
          ),
        ),

        // Shred strips animation
        if (_shredding)
          AnimatedBuilder(
            animation: _shredAnim,
            builder: (_, __) => Row(
              children: List.generate(
                10,
                (i) => Expanded(
                  child: Container(
                    height: 18 * _shredAnim.value,
                    decoration: BoxDecoration(
                      color: CRTColors.green
                          .withOpacity(0.8 * (1.0 - _shredAnim.value)),
                    ),
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                  ),
                ),
              ),
            ),
          ),

        const SizedBox(height: 10),

        // Actions row
        Row(
          children: [
            PixelButton(
              label: '[ SHRED ]',
              onPressed: _shred,
              borderColor: CRTColors.amber,
              textColor: CRTColors.amber,
            ),
            const SizedBox(width: 8),
            PixelButton(
              label: '[ CLEAR ]',
              onPressed: () {
                _ctrl.clear();
              },
            ),
            const Spacer(),
            Text(
              '$_charCount CHARS',
              style: crtText(
                  size: 12, color: CRTColors.greenFaint, letterSpacing: 1),
            ),
          ],
        ),

        const SizedBox(height: 16),
        Container(height: 1, color: CRTColors.border),
        const SizedBox(height: 12),

        // AI Anxiety Monitor
        Text('AI ANXIETY MONITOR:',
            style: crtText(size: 12, color: CRTColors.greenFaint, letterSpacing: 1.5)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 10,
                decoration: BoxDecoration(
                  border: Border.all(color: CRTColors.border, width: 1),
                  color: CRTColors.bgSurface,
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (_anxiety / 100).clamp(0.0, 1.0),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    color: _anxietyColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: crtText(
                  size: 14,
                  color: _anxietyColor,
                  letterSpacing: 1,
                  weight: FontWeight.bold),
              child: Text(_anxietyLabel),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(_aiTip,
            style: crtText(
                size: 12, color: CRTColors.greenFaint, letterSpacing: 1)),
      ],
    );
  }
}