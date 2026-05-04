import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/crt_theme.dart';
import 'screens/boot_screen.dart';
import 'screens/main_shell.dart';
import 'widgets/crt_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const NoisedApp());
}

class NoisedApp extends StatelessWidget {
  const NoisedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Noise(d)',
      debugShowCheckedModeBanner: false,
      theme: CRTTheme.theme,
      home: const _RootPage(),
    );
  }
}

class _RootPage extends StatefulWidget {
  const _RootPage();

  @override
  State<_RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<_RootPage> {
  bool _booted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CRTColors.bgDeep,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: child,
        ),
        child: _booted
            ? const MainShell(key: ValueKey('shell'))
            : BootScreen(
                key: const ValueKey('boot'),
                onBootComplete: () => setState(() => _booted = true),
              ),
      ),
    );
  }
}