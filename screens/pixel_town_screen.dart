import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/crt_widgets.dart';
import '../theme/crt_theme.dart';

class PixelTownScreen extends StatefulWidget {
  const PixelTownScreen({super.key});

  @override
  State<PixelTownScreen> createState() => _PixelTownScreenState();
}

class _PixelTownScreenState extends State<PixelTownScreen> {
  static const int gridCols = 12;
  static const int gridRows = 7;
  static const int totalCells = gridCols * gridRows;

  final Random _rng = Random();
  final List<_TownCell> _cells = [];
  bool _locked = false;
  Timer? _growTimer;
  int _population = 247;
  int _buildings = 0;
  Duration _offScreenTime = const Duration(hours: 4, minutes: 22);
  Timer? _clockTimer;

  final List<String> _buildingIcons = ['⌂', '▲', '■', '▣', '◘', '□', '◙', '▤'];

  @override
  void initState() {
    super.initState();
    _initGrid();
    _startClock();
  }

  void _initGrid() {
    _cells.clear();
    _buildings = 0;
    for (int i = 0; i < totalCells; i++) {
      final r = _rng.nextDouble();
      _TownCellType type;
      String? icon;
      if (r < 0.40) {
        type = _TownCellType.built;
        icon = _buildingIcons[_rng.nextInt(_buildingIcons.length)];
        _buildings++;
      } else if (r < 0.55) {
        type = _TownCellType.road;
      } else {
        type = _TownCellType.empty;
      }
      _cells.add(_TownCell(type: type, icon: icon));
    }
  }

  void _startClock() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_locked && mounted) {
        setState(() {
          _offScreenTime += const Duration(seconds: 1);
        });
      }
    });
  }

  void _toggleLock() {
    setState(() => _locked = !_locked);

    if (_locked) {
      _growTimer = Timer.periodic(const Duration(milliseconds: 1200), (_) {
        _growTown();
      });
    } else {
      _growTimer?.cancel();
      _growTimer = null;
    }
  }

  void _growTown() {
    final empties =
        _cells.where((c) => c.type == _TownCellType.empty).toList();
    if (empties.isEmpty) return;
    final pick = empties[_rng.nextInt(empties.length)];
    if (mounted) {
      setState(() {
        pick.type = _TownCellType.built;
        pick.icon = _buildingIcons[_rng.nextInt(_buildingIcons.length)];
        _buildings++;
        _population += _rng.nextInt(5) + 3;
      });
    }
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  void dispose() {
    _growTimer?.cancel();
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section label
        Text('C:\\NOISE_D\\PIXELTOWN\\ — YOUR 16-BIT CITY',
            style: crtText(size: 11, color: CRTColors.greenFaint, letterSpacing: 1.5)),
        const SizedBox(height: 12),

        // Stats row
        Row(
          children: [
            _StatBox(label: 'POPULATION', value: _population.toString()),
            const SizedBox(width: 10),
            _StatBox(label: 'BUILDINGS', value: _buildings.toString()),
            const SizedBox(width: 10),
            _StatBox(
                label: 'OFF SCREEN',
                value: _formatDuration(_offScreenTime),
                valueColor: CRTColors.amber),
          ],
        ),
        const SizedBox(height: 14),

        // Grid
        Container(
          decoration: BoxDecoration(
            color: CRTColors.bgSurface,
            border: Border.all(color: CRTColors.border, width: 1),
          ),
          padding: const EdgeInsets.all(4),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: gridCols,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: totalCells,
            itemBuilder: (_, i) => _TownCellWidget(cell: _cells[i]),
          ),
        ),
        const SizedBox(height: 14),

        // Lock button
        GestureDetector(
          onTap: _toggleLock,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(
                color: _locked ? CRTColors.amber : CRTColors.green,
                width: 2,
              ),
              // transparent background via BoxDecoration
            ),
            child: Center(
              child: Text(
                _locked
                    ? '[ ■ PHONE LOCKED — TOWN GROWING... ]'
                    : '[ LOCK PHONE — GROW YOUR TOWN ]',
                style: crtText(
                  size: 16,
                  color: _locked ? CRTColors.amber : CRTColors.green,
                  letterSpacing: 3,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            _locked
                ? 'TOWN IS GROWING — STAY OFF SCREEN!'
                : 'PHONE UNLOCKED — TOWN PAUSED',
            style: crtText(
              size: 12,
              color: _locked ? CRTColors.amber : CRTColors.greenFaint,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Stat Box ─────────────────────────────────────────────────────────────────
class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatBox({
    required this.label,
    required this.value,
    this.valueColor = CRTColors.amber,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: CRTColors.border, width: 1),
          color: CRTColors.bgSurface,
        ),
        child: Column(
          children: [
            Text(value,
                style: crtText(size: 22, color: valueColor, letterSpacing: 2)),
            const SizedBox(height: 2),
            Text(label,
                style: crtText(
                    size: 10, color: CRTColors.greenFaint, letterSpacing: 1.5)),
          ],
        ),
      ),
    );
  }
}

// ─── Town Cell Types ──────────────────────────────────────────────────────────
enum _TownCellType { empty, built, road }

class _TownCell {
  _TownCellType type;
  String? icon;
  _TownCell({required this.type, this.icon});
}

class _TownCellWidget extends StatefulWidget {
  final _TownCell cell;
  const _TownCellWidget({super.key, required this.cell});

  @override
  State<_TownCellWidget> createState() => _TownCellWidgetState();
}

class _TownCellWidgetState extends State<_TownCellWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000 + Random().nextInt(2000)),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color bg;
    Widget? child;

    switch (widget.cell.type) {
      case _TownCellType.built:
        bg = const Color(0xFF0F2010);
        child = Center(
          child: Text(
            widget.cell.icon ?? '⌂',
            style: const TextStyle(fontSize: 9, color: CRTColors.green),
          ),
        );
        break;
      case _TownCellType.road:
        bg = const Color(0xFF1A1A0A);
        break;
      case _TownCellType.empty:
        bg = CRTColors.bgSurface;
        break;
    }

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, ch) => Container(
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: CRTColors.border, width: 0.5),
          boxShadow: widget.cell.type == _TownCellType.built
              ? [
                  BoxShadow(
                    color: CRTColors.green
                        .withOpacity(0.05 + _ctrl.value * 0.10),
                    blurRadius: 4,
                    spreadRadius: 0,
                  )
                ]
              : null,
        ),
        child: ch,
      ),
      child: child,
    );
  }
}