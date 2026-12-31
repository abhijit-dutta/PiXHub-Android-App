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
      backgroundColor: PiXColors.heroScrim,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: PiXColors.accentLime,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text('PiXelance', style: PiXType.monoSm(PiXColors.onAccentLime)),
            ),
            const SizedBox(height: 12),
            Text('PiXHub', style: PiXType.displayLgMobile(Colors.white)),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: PiXColors.accentLime),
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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: IndexedStack(
            index: appState.currentTab,
            children: screens,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainer,
          border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.2))),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: NavigationBar(
              selectedIndex: appState.currentTab,
              onDestinationSelected: appState.setTab,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: 'Events',
                ),
                NavigationDestination(
                  icon: Icon(Icons.photo_library_outlined),
                  selectedIcon: Icon(Icons.photo_library),
                  label: 'Gallery',
                ),
                NavigationDestination(
                  icon: Icon(Icons.group_outlined),
                  selectedIcon: Icon(Icons.group),
                  label: 'Directory',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
