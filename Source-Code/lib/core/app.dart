import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/calculator/calculator_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/guide/guide_screen.dart';
import '../features/history/history_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/splash/splash_screen.dart';
import 'app_theme.dart';

class NotifyloopApp extends StatefulWidget {
  const NotifyloopApp({super.key});

  @override
  State<NotifyloopApp> createState() => _NotifyloopAppState();
}

class _NotifyloopAppState extends State<NotifyloopApp> {
  static const _onboardingCompleteKey = 'notifyloop_onboarding_complete';

  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  bool _splashFinished = false;
  bool _onboardingLoaded = false;
  bool _onboardingComplete = false;

  @override
  void initState() {
    super.initState();
    _loadOnboardingState();
  }

  Future<void> _loadOnboardingState() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _onboardingComplete =
          preferences.getBool(_onboardingCompleteKey) ?? false;
      _onboardingLoaded = true;
    });
  }

  void _finishSplash() {
    if (!mounted || _splashFinished) return;
    setState(() => _splashFinished = true);
  }

  Future<void> _finishOnboarding() async {
    if (_onboardingComplete) return;
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_onboardingCompleteKey, true);
    if (!saved) {
      throw StateError('Could not save Notifyloop onboarding completion.');
    }
    if (!mounted) return;
    setState(() => _onboardingComplete = true);
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(onCalculate: () => setState(() => _selectedIndex = 1)),
      const CalculatorScreen(),
      const HistoryScreen(),
      const GuideScreen(),
    ];

    final Widget home;
    if (!_splashFinished || !_onboardingLoaded) {
      home = SplashScreen(
        key: const ValueKey('splash'),
        onComplete: _finishSplash,
      );
    } else if (!_onboardingComplete) {
      home = OnboardingScreen(
        key: const ValueKey('onboarding'),
        onComplete: _finishOnboarding,
      );
    } else {
      home = Scaffold(
        key: const ValueKey('app-shell'),
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              selectedIcon: Icon(Icons.calculate),
              label: 'Calculate',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Guide',
            ),
          ],
        ),
      );
    }

    return MaterialApp(
      title: 'Notifyloop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: home,
      ),
    );
  }
}
