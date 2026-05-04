import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/crt_widgets.dart';
import '../theme/crt_theme.dart';

class DefragScreen extends StatefulWidget {
  const DefragScreen({super.key});

  @override
  State<DefragScreen> createState() => _DefragScreenState();
}

class _DefragScreenState extends State<DefragScreen> {
  static const int totalCells = 120;
  final Random _rng = Random();

  List<_DefragCellState> _cells = [];
  bool _running = false;
  int _progress = 0;
  Timer? _timer;
  int _workingIdx = -1;
  String _statusText = 'STATUS: IDLE — CLICK [DEFRAG] TO BEGIN';

  @override
  void initState() {
    super.initState();
    _initCells();
  }

  void _initCells() {
    _cells = List.generate(totalCells, (i) {
      return _rng.nextDouble() < 0.12
          ? _DefragCellState.bad
          : _DefragCellState.empty;
    });
    _workingIdx = -1;
    _progress = 0;
  }

  void _start() {
    if (_running) return;
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(milliseconds: 60), (_) {
      _step();
    });
  }

  void _step() {
    if (!mounted) return;
    setState(() {
      if (_workingIdx >= 0 && _workingIdx < totalCells) {
        _cells[_workingIdx] = _DefragCellState.done;
      }
      _workingIdx++;
      if (_workingIdx >= totalCells) {
        _stop();
        _statusText = 'DEFRAGMENTATION COMPLETE — SYSTEM OPTIMIZED';
        return;
      }
      _cells[_workingIdx] = _DefragCellState.working;
      _progress = ((_workingIdx / totalCells) * 100).round();
      _statusText =
          'DEFRAGMENTING: $_progress% COMPLETE — BLOCK ${_workingIdx + 1} OF $totalCells';
    });
  }

  void _stop() {
    _running = false;
    _timer?.cancel();
    _timer = null;
    if (mounted) {
      setState(() {
        _statusText = 'STATUS: PAUSED — CLICK [DEFRAG] TO CONTINUE';
      });
    }
  }

  void _reset() {
    _stop();
    setState(() {
      _initCells();
      _statusText = 'STATUS: IDLE — CLICK [DEFRAG] TO BEGIN';
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('C:\\NOISE_D\\DEFRAG\\ — AUDIO DEFRAGMENTATION',
            style: crtText(size: 11, color: CRTColors.greenFaint, letterSpacing: 1.5)),
        const SizedBox(height: 10),

        // Status
        Text(_statusText,
            style: crtText(size: 14, color: CRTColors.greenFaint, letterSpacing: 1)),
        const SizedBox(height: 8),

        // Progress bar
        Container(
          height: 20,
          decoration: BoxDecoration(
            border: Border.all(color: CRTColors.border, width: 1),
            color: CRTColors.bgSurface,
          ),
          child: Stack(
            children: [
              FractionallySizedBox(
                widthFactor: _progress / 100,
                child: Container(color: CRTColors.green),
              ),
              if (_running)
                Positioned(
                  left: (_progress / 100) * (MediaQuery.of(context).size.width - 64) - 3,
                  top: 0,
                  bottom: 0,
                  child: _FlashingBar(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Defrag Grid
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: CRTColors.border, width: 1),
            color: CRTColors.bgSurface,
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 20,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: totalCells,
            itemBuilder: (_, i) => _DefragCell(state: _cells[i]),
          ),
        ),
        const SizedBox(height: 12),

        // Actions
        Row(
          children: [
            PixelButton(
              label: '[ DEFRAG ]',
              onPressed: _running ? null : _start,
              borderColor: _running ? CRTColors.greenDim : CRTColors.green,
              textColor: _running ? CRTColors.greenDim : CRTColors.green,
            ),
            const SizedBox(width: 8),
            PixelButton(
              label: '[ STOP ]',
              onPressed: _running ? _stop : null,
              borderColor: _running ? CRTColors.green : CRTColors.greenDim,
              textColor: _running ? CRTColors.green : CRTColors.greenDim,
            ),
            const SizedBox(width: 8),
            PixelButton(label: '[ RESET ]', onPressed: _reset),
            const Spacer(),
            Text('TASKS: 3 PENDING',
                style: crtText(
                    size: 12, color: CRTColors.greenFaint, letterSpacing: 1)),
          ],
        ),

        const SizedBox(height: 16),
        Container(
          height: 1,
          color: CRTColors.border,
        ),
        const SizedBox(height: 12),

        // Ambient layers
        Text('AMBIENT LAYERS ACTIVE:',
            style: crtText(size: 12, color: CRTColors.greenFaint, letterSpacing: 1.5)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            _AmbientChip(label: '♫  CRT HUM', active: true),
            _AmbientChip(label: '⌨  IBM CLACK', active: true),
            _AmbientChip(label: '☎  MODEM', active: false),
            _AmbientChip(label: '▤  DOT MATRIX', active: true),
          ],
        ),
      ],
    );
  }
}

// ─── Cell Types ───────────────────────────────────────────────────────────────
enum _DefragCellState { empty, working, done, bad }

class _DefragCell extends StatelessWidget {
  final _DefragCellState state;
  const _DefragCell({required this.state});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (state) {
      case _DefragCellState.done:
        color = CRTColors.green;
        break;
      case _DefragCellState.working:
        color = CRTColors.amber;
        break;
      case _DefragCellState.bad:
        color = const Color(0xFF660000);
        break;
      case _DefragCellState.empty:
        color = CRTColors.bgSurface;
        break;
    }
    return Container(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: CRTColors.border, width: 0.3),
      ),
    );
  }
}

// ─── Flashing Cursor Bar ──────────────────────────────────────────────────────
class _FlashingBar extends StatefulWidget {
  @override
  State<_FlashingBar> createState() => _FlashingBarState();
}

class _FlashingBarState extends State<_FlashingBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: 3,
        color: Colors.white.withOpacity(_ctrl.value),
      ),
    );
  }
}

// ─── Ambient Chip ─────────────────────────────────────────────────────────────
class _AmbientChip extends StatelessWidget {
  final String label;
  final bool active;
  const _AmbientChip({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(
          color: active ? CRTColors.greenMid : CRTColors.border,
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: crtText(
          size: 13,
          color: active ? CRTColors.green : CRTColors.amberDim,
          letterSpacing: 1,
        ),
      ),
    );
  }
}