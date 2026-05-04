import 'package:flutter/material.dart';
import '../widgets/crt_widgets.dart';
import '../theme/crt_theme.dart';
import 'pixel_town_screen.dart';
import 'defrag_screen.dart';
import 'shredder_screen.dart';
import 'lan_party_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  final List<_NavItem> _navItems = [
    _NavItem(icon: '⊞', label: 'PIXEL TOWN'),
    _NavItem(icon: '▣', label: 'DEFRAG'),
    _NavItem(icon: '≡', label: 'SHREDDER'),
    _NavItem(icon: '◉', label: 'LAN PARTY'),
  ];

  final List<_NavItem> _systemItems = [
    _NavItem(icon: '♫', label: 'AMBIENT'),
    _NavItem(icon: '▼', label: 'CALENDAR'),
    _NavItem(icon: '▶', label: 'SPOTIFY'),
  ];

  final List<Widget> _screens = const [
    PixelTownScreen(),
    DefragScreen(),
    ShredderScreen(),
    LanPartyScreen(),
  ];

  final List<String> _tabLabels = [
    'PIXEL TOWN.EXE',
    'DEFRAG.EXE',
    'SHREDDER.EXE',
    'LAN.EXE',
  ];

  final List<String> _menuItems = [
    'FILE', 'EDIT', 'VIEW', 'TOOLS', 'DEFRAG', 'HELP'
  ];

  @override
  Widget build(BuildContext context) {
    return CRTOverlay(
      child: Column(
        children: [
          _buildTitleBar(),
          _buildMenuBar(),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSidebar(),
                Expanded(child: _buildMainPanel()),
              ],
            ),
          ),
          _buildStatusBar(),
        ],
      ),
    );
  }

  // ── Title Bar ──────────────────────────────────────────────────────────────
  Widget _buildTitleBar() {
    return Container(
      height: 32,
      color: const Color(0xFF1A1A1A),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Text('■ ', style: crtText(size: 12, color: CRTColors.amber)),
          Text(
            'NOISE(D).EXE — PRODUCTIVITY SANDBOX v1.0',
            style: crtText(size: 11, color: CRTColors.amber, letterSpacing: 2),
          ),
          const SizedBox(width: 4),
          const BlinkingCursor(color: CRTColors.amber),
          const Spacer(),
          _WinBtn(label: '_'),
          const SizedBox(width: 4),
          _WinBtn(label: '□'),
          const SizedBox(width: 4),
          _WinBtn(label: '×'),
        ],
      ),
    );
  }

  // ── Menu Bar ───────────────────────────────────────────────────────────────
  Widget _buildMenuBar() {
    return Container(
      height: 28,
      decoration: const BoxDecoration(
        color: Color(0xFF111111),
        border: Border(
          bottom: BorderSide(color: CRTColors.border, width: 1),
        ),
      ),
      child: Row(
        children: _menuItems
            .map((item) => _MenuBtn(label: item))
            .toList(),
      ),
    );
  }

  // ── Sidebar ────────────────────────────────────────────────────────────────
  Widget _buildSidebar() {
    return Container(
      width: 170,
      decoration: const BoxDecoration(
        color: CRTColors.bgSidebar,
        border: Border(right: BorderSide(color: CRTColors.border, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SidebarSection(label: 'MODULES'),
          ...List.generate(
            _navItems.length,
            (i) => _SidebarItem(
              item: _navItems[i],
              selected: _selectedIndex == i,
              onTap: () => setState(() => _selectedIndex = i),
            ),
          ),
          _SidebarSection(label: 'SYSTEM'),
          ..._systemItems.map((item) => _SidebarItem(item: item)),
          const Spacer(),
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: CRTColors.border, width: 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("TODAY'S FOCUS",
                    style: crtText(
                        size: 10, color: CRTColors.greenFaint, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text('OFF-SCREEN: 4h 22m',
                    style: crtText(size: 12, color: CRTColors.amber, letterSpacing: 1)),
                const SizedBox(height: 2),
                Text('GROWTH: +14 BLDGS',
                    style: crtText(size: 12, color: CRTColors.green, letterSpacing: 1)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Main Panel ─────────────────────────────────────────────────────────────
  Widget _buildMainPanel() {
    return Column(
      children: [
        // Tab bar
        Container(
          height: 32,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: CRTColors.border, width: 2),
            ),
          ),
          child: Row(
            children: List.generate(
              _tabLabels.length,
              (i) => _Tab(
                label: _tabLabels[i],
                active: _selectedIndex == i,
                onTap: () => setState(() => _selectedIndex = i),
              ),
            ),
          ),
        ),
        // Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 120),
              child: KeyedSubtree(
                key: ValueKey(_selectedIndex),
                child: _screens[_selectedIndex],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Status Bar ─────────────────────────────────────────────────────────────
  Widget _buildStatusBar() {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        color: CRTColors.bgSidebar,
        border: Border(top: BorderSide(color: CRTColors.border, width: 2)),
      ),
      child: Row(
        children: [
          const GlowingLED(),
          const SizedBox(width: 6),
          Text('CONNECTED: FIREBASE ✓ | GOOGLE CAL ✓ | SPOTIFY ✓',
              style: crtText(
                  size: 10, color: CRTColors.greenFaint, letterSpacing: 1)),
          const Spacer(),
          _ClockWidget(),
          const SizedBox(width: 16),
          Text('AI: TENSORFLOW LITE v2.3 ACTIVE',
              style: crtText(
                  size: 10, color: CRTColors.greenFaint, letterSpacing: 1)),
        ],
      ),
    );
  }
}

// ─── Sub-Widgets ──────────────────────────────────────────────────────────────

class _WinBtn extends StatefulWidget {
  final String label;
  const _WinBtn({required this.label});

  @override
  State<_WinBtn> createState() => _WinBtnState();
}

class _WinBtnState extends State<_WinBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          border: Border.all(color: CRTColors.green, width: 1.5),
          color: _hovered ? CRTColors.green : Colors.transparent,
        ),
        child: Center(
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 9,
              color: _hovered ? CRTColors.bgDeep : CRTColors.green,
              fontFamily: 'Courier',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuBtn extends StatefulWidget {
  final String label;
  const _MenuBtn({required this.label});

  @override
  State<_MenuBtn> createState() => _MenuBtnState();
}

class _MenuBtnState extends State<_MenuBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          color: _hovered ? CRTColors.green : Colors.transparent,
          child: Text(
            widget.label,
            style: crtText(
              size: 14,
              color: _hovered ? CRTColors.bgDeep : CRTColors.green,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarSection extends StatelessWidget {
  final String label;
  const _SidebarSection({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 4),
      child: Text(label,
          style: crtText(
              size: 10, color: CRTColors.greenFaint, letterSpacing: 1.5)),
    );
  }
}

class _NavItem {
  final String icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

class _SidebarItem extends StatefulWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback? onTap;

  const _SidebarItem({required this.item, this.selected = false, this.onTap});

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.selected || _hovered;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: highlighted ? CRTColors.bgSurface : Colors.transparent,
            border: Border(
              left: BorderSide(
                color: widget.selected ? CRTColors.green : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            children: [
              Text(widget.item.icon,
                  style: crtText(size: 13, color: CRTColors.green)),
              const SizedBox(width: 8),
              Text(widget.item.label,
                  style: crtText(
                      size: 15,
                      color: highlighted ? CRTColors.green : CRTColors.greenFaint,
                      letterSpacing: 1)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatefulWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _Tab({required this.label, required this.active, required this.onTap});

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: widget.active
                ? const Color(0xFF0D1A07)
                : Colors.transparent,
            border: Border(
              right: const BorderSide(color: CRTColors.border, width: 1),
              bottom: BorderSide(
                color: widget.active ? CRTColors.green : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Center(
            child: Text(
              widget.label,
              style: crtText(
                size: 13,
                color: widget.active
                    ? CRTColors.green
                    : _hovered
                        ? CRTColors.amber
                        : CRTColors.greenFaint,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClockWidget extends StatefulWidget {
  @override
  State<_ClockWidget> createState() => _ClockWidgetState();
}

class _ClockWidgetState extends State<_ClockWidget> {
  late String _time;

  @override
  void initState() {
    super.initState();
    _updateTime();
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(_updateTime);
      return true;
    });
  }

  void _updateTime() {
    final now = DateTime.now();
    _time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Text(_time,
        style: crtText(size: 11, color: CRTColors.greenFaint, letterSpacing: 1));
  }
}