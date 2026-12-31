import 'package:material_ui/material_ui.dart';
import 'models/models.dart';
import 'screens/creators_screen.dart';
import 'screens/events_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/home_screen.dart';
import 'screens/launch_login_screen.dart';
import 'screens/profile_screen.dart';
import 'services/update_service.dart';
import 'state/app_state.dart';
import 'theme/pixhub_theme.dart';
import 'widgets/glass_nav_bar.dart';
import 'widgets/update_dialog.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PiXHubApp());
}

class PiXHubApp extends StatefulWidget {
  const PiXHubApp({super.key});

  @override
  State<PiXHubApp> createState() => _PiXHubAppState();
}

class _PiXHubAppState extends State<PiXHubApp> {
  final PiXAppState _state = PiXAppState();

  @override
  void initState() {
    super.initState();
    _state.init();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (_, _) => MaterialApp(
        title: 'PiXHub',
        debugShowCheckedModeBanner: false,
        theme: buildPiXTheme(Brightness.light),
        darkTheme: buildPiXTheme(Brightness.dark),
        themeMode: _state.themeMode,
        home: !_state.ready
            ? const _SplashView()
            : (_state.session == SessionMode.unauthenticated
                ? LaunchLoginScreen(appState: _state)
                : _MainShell(appState: _state)),
      ),
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                'assets/images/pixhub_logo.png',
                width: 140,
                height: 140,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 16),
            Text('PiXHub', style: PiXType.displayLgMobile(Colors.white)),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  final PiXAppState appState;
  const _MainShell({required this.appState});

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkUpdateSilently());
  }

  Future<void> _checkUpdateSilently() async {
    final res = await PiXUpdateService.checkForUpdate();
    if (!mounted || res.update == null) return;
    await showPiXUpdateDialog(context, res.update!);
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final cs = Theme.of(context).colorScheme;
    final screens = [
      HomeScreen(appState: appState),
      EventsScreen(appState: appState),
      GalleryScreen(appState: appState),
      CreatorsScreen(appState: appState),
      ProfileScreen(appState: appState),
    ];

    return Scaffold(
      backgroundColor: cs.surface,
      extendBody: true,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: IndexedStack(
            index: appState.currentTab,
            children: screens,
          ),
        ),
      ),
      bottomNavigationBar: GlassSlidingNavBar(
        currentIndex: appState.currentTab,
        onTap: appState.setTab,
      ),
    );
  }
}
